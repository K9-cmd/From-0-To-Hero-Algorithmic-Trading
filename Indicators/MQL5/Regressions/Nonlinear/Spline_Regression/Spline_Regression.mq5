//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Spline (Cubic B-Spline) Non-Linear regressions"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double RegressionBuffer[];

// Channels
double UpperChannelBuffer[];
double LowerChannelBuffer[];

struct SplineRegression{
    double R2;
    double Residual;
    double StandardError;
    double Forecast;
    double CurrentValue;
    double CurrentSlope;
};

#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Non-Linear Regression: Fitted Line"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Upper Regression Channel"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

#property indicator_label3  "Lower Regression Channel"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

// Objects
string ObjectFName = "Non-Linear Regression Forecast";
string PanelPrefix = "Non-LinearRegressionPanel_";

string PanelLabels[] = {
    "R-Squared",
    "Residual",
    "Standard Error",
    "Forecast",
    "Current Value",
    "Current Slope"
};

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "General Settings"
input bool                  ShowPanel    = true;        // Show Statistics Panel
input ENUM_APPLIED_PRICE    Applied      = PRICE_CLOSE; // Applied Price
input int                   NPeriod      = 20;          // N Period

input group                 "Forecast Settings"
input int                   ForecastP    = 1;           // Forecast Period

input group                 "Channels Settings"
input bool                  ShowChannels = true;        // Show Channels
input double                ChannelMult  = 2.0;         // STDV

input group                 "Spline Settings"
input int                   KnotCount    = 4;           // Internal Knots

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod < 3){
        Print("N Period must be at least 3");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(ForecastP <= 0){
        Print("Forecast Period is invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(ChannelMult <= 0.0){
        Print("Invalid STDV settings");
        return INIT_PARAMETERS_INCORRECT;
    }
    
    if(KnotCount < 1 || KnotCount >= NPeriod - 4){
        Print("Invalid Knot Count settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, RegressionBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, UpperChannelBuffer, INDICATOR_DATA);
    SetIndexBuffer(2, LowerChannelBuffer, INDICATOR_DATA);
    
    ArraySetAsSeries(RegressionBuffer, true);
    ArraySetAsSeries(UpperChannelBuffer, true);
    ArraySetAsSeries(LowerChannelBuffer, true);
    
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    CreateStatisticsPanel();

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Matrix
bool CalculateSplineMatrix(
    double &Matrix[],
    double &KnotVector[]
){
    const int Degree = 3;
    const int BCount = KnotCount + Degree + 1;
    const int KnotVS = BCount + Degree + 1;

    if(NPeriod < BCount || KnotCount < 1){
        return false;
    }

    ArrayResize(Matrix, NPeriod * BCount);
    ArrayResize(KnotVector, KnotVS);

    for(int i = 0; i < KnotVS; i++){
        if(i < Degree + 1){
            KnotVector[i] = 0.0;
        }
        else if(i >= KnotVS - Degree - 1){
            KnotVector[i] = 1.0;
        }
        else{
            KnotVector[i] = (double)(i - Degree) / (KnotCount + 1);
        }
    }

    double Basis[];
    double NextBasis[];

    ArrayResize(Basis, KnotVS);
    ArrayResize(NextBasis, KnotVS);

    for(int Row = 0; Row < NPeriod; Row++){
        ArrayInitialize(Basis, 0.0);

        double X = (double)(NPeriod - 1 - Row) / (NPeriod - 1);

        if(X >= 1.0){
            Basis[BCount - 1] = 1.0;
        }
        else{
            for(int j = 0; j < KnotVS - 1; j++){
                if(X >= KnotVector[j] && X < KnotVector[j + 1]){
                    Basis[j] = 1.0;
                }
            }

            for(int d = 1; d <= Degree; d++){
                ArrayInitialize(NextBasis, 0.0);

                for(int j = 0; j < KnotVS - d - 1; j++){
                    double Left = 0.0;
                    double Right = 0.0;

                    double Denominator1 = KnotVector[j + d] - KnotVector[j];
                    double Denominator2 = KnotVector[j + d + 1] - KnotVector[j + 1];

                    if(Denominator1 > 0.0){
                        Left = ((X - KnotVector[j]) / Denominator1) * Basis[j];
                    }

                    if(Denominator2 > 0.0){
                        Right = ((KnotVector[j + d + 1] - X) / Denominator2) * Basis[j + 1];
                    }

                    NextBasis[j] = Left + Right;
                }

                ArrayCopy(Basis, NextBasis);
            }
        }

        for(int Col = 0; Col < BCount; Col++){
            Matrix[Row * BCount + Col] = Basis[Col];
        }
    }

    return true;
}

// Solve Matrix
bool CalculateSplineQR(
    double      &Matrix[],
    double      &Prices[],
    const int   Rows,
    const int   Cols,
    double      &Coefficients[]
){
    if(Rows < Cols || Cols < 1){
        return false;
    }

    if(ArraySize(Matrix) != Rows * Cols || ArraySize(Prices) < Rows){
        return false;
    }

    double WorkMatrix[];
    double RHS[];
    double V[];

    ArrayResize(WorkMatrix, Rows * Cols);
    ArrayResize(RHS, Rows);
    ArrayResize(V, Rows);

    ArrayCopy(WorkMatrix, Matrix);

    for(int i = 0; i < Rows; i++){
        RHS[i] = Prices[i];
    }

    for(int k = 0; k < Cols; k++){
        double Norm = 0.0;

        for(int i = k; i < Rows; i++){
            double Value = WorkMatrix[i * Cols + k];
            Norm += Value * Value;
        }

        Norm = MathSqrt(Norm);

        if(Norm < 1e-12){
            return false;
        }

        double Alpha = WorkMatrix[k * Cols + k];

        if(Alpha >= 0.0){
            Alpha = -Norm;
        }
        else{
            Alpha = Norm;
        }

        ArrayInitialize(V, 0.0);

        for(int i = k; i < Rows; i++){
            V[i] = WorkMatrix[i * Cols + k];
        }

        V[k] -= Alpha;

        // Beta
        double VNorm = 0.0;

        for(int i = k; i < Rows; i++){
            VNorm += V[i] * V[i];
        }

        if(VNorm < 1e-24){
            return false;
        }

        double Beta = 2.0 / VNorm;

        for(int j = k; j < Cols; j++){
            double DotProduct = 0.0;

            for(int i = k; i < Rows; i++){
                DotProduct += V[i] * WorkMatrix[i * Cols + j];
            }

            DotProduct *= Beta;

            for(int i = k; i < Rows; i++){
                WorkMatrix[i * Cols + j] -= DotProduct * V[i];
            }
        }

        double DotProduct = 0.0;

        for(int i = k; i < Rows; i++){
            DotProduct += V[i] * RHS[i];
        }

        DotProduct *= Beta;

        for(int i = k; i < Rows; i++){
            RHS[i] -= DotProduct * V[i];
        }

        WorkMatrix[k * Cols + k] = Alpha;

        for(int i = k + 1; i < Rows; i++){
            WorkMatrix[i * Cols + k] = 0.0;
        }
    }

    ArrayResize(Coefficients, Cols);
    ArrayInitialize(Coefficients, 0.0);

    for(int i = Cols - 1; i >= 0; i++){
        double Sum = RHS[i];

        for(int j = i + 1; j < Cols; j++){
            Sum -= WorkMatrix[i * Cols + j] * Coefficients[j];
        }

        double Diagonal = WorkMatrix[i * Cols + i];

        if(MathAbs(Diagonal) < 1e-12){
            return false;
        }

        Coefficients[i] = Sum / Diagonal;

        if(!MathIsValidNumber(Coefficients[i])){
            return false;
        }
    }

    return true;
}

// Check
bool EvaluateSpline(
    const double X,
    const int    Degree,
    double       &KnotVector[],
    double       &Coefficients[],
    double       &Value,
    double       &Derivative
){
    const int BCount = ArraySize(Coefficients);
    const int KnotC  = ArraySize(KnotVector);

    if(BCount < Degree + 1 || KnotC != BCount + Degree + 1){
        return false;
    }

    if(X < 0.0 || X > 1.0){
        return false;
    }

    double Basis[];
    double PreviousBasis[];

    ArrayResize(Basis, KnotC);
    ArrayResize(PreviousBasis, KnotC);

    ArrayInitialize(Basis, 0.0);

    if(X >= 1.0){
        Basis[BCount - 1] = 1.0;
    }
    else{
        for(int i = 0; i < KnotC - 1; i++){
            if(X >= KnotVector[i] && X < KnotVector[i + 1]){
                Basis[i] = 1.0;
            }
        }
    }

    for(int d = 1; d <= Degree; d++){
        ArrayCopy(PreviousBasis, Basis);
        ArrayInitialize(Basis, 0.0);

        for(int i = 0; i < KnotC - d - 1; i++){
            double Left  = 0.0;
            double Right = 0.0;

            double Denominator1 = KnotVector[i + d] - KnotVector[i];
            double Denominator2 = KnotVector[i + d + 1] - KnotVector[i + 1];

            if(Denominator1 > 0.0){
                Left = ((X - KnotVector[i]) / Denominator1) * PreviousBasis[i];
            }

            if(Denominator2 > 0.0){
                Right = ((KnotVector[i + d + 1] - X) / Denominator2) * PreviousBasis[i + 1];
            }

            Basis[i] = Left + Right;
        }
    }

    Value = 0.0;

    for(int i = 0; i < BCount; i++){
        Value += Coefficients[i] * Basis[i];
    }

    Derivative = 0.0;

    if(Degree > 0){
        ArrayInitialize(Basis, 0.0);
    }

    if(X >= 1.0){
        Basis[BCount - 1] = 1.0;
    }
    else{
        for(int i = 0; i < KnotC - 1; i++){
            if(X >= KnotVector[i] && X < KnotVector[i + 1]){
                Basis[i] = 1.0;
            }
        }
    }

    for(int d = 1; d < Degree; d++){
        ArrayCopy(PreviousBasis, Basis);
        ArrayInitialize(Basis, 0.0);

        for(int i = 0; i < KnotC - d - 1; i++){
            double Left = 0.0;
            double Right = 0.0;

            double Denominator1 = KnotVector[i + d] - KnotVector[i];
            double Denominator2 = KnotVector[i + d + 1] - KnotVector[i + 1];

            if(Denominator1 > 0.0){
                Left = ((X - KnotVector[i]) / Denominator1) * PreviousBasis[i];
            }

            if(Denominator2 > 0.0){
                Right = ((KnotVector[i + d + 1] - X) / Denominator2) * PreviousBasis[i + 1];
            }

            Basis[i] = Left + Right;
        }
    }

    // Derivative of Cubic Basis (this code is a mess ;/ )
    for(int i = 0; i < BCount; i++){
        double Left = 0.0;
        double Right = 0.0;

        double Denominator1 = KnotVector[i + Degree] - KnotVector[i];
        double Denominator2 = KnotVector[i + Degree + 1] - KnotVector[i + 1];

        if(Denominator1 > 0.0){
            Left = Degree * Basis[i] / Denominator1;
        }

        if(Denominator2 > 0.0){
            Right = Degree * Basis[i + 1] / Denominator2;
        }

        Derivative += Coefficients[i] * (Left - Right);
    }

    return MathIsValidNumber(Value) && MathIsValidNumber(Derivative);
}

// LR
SplineRegression CalculateSplineRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    SplineRegression Result;

    Result.R2           = EMPTY_VALUE;
    Result.Residual     = EMPTY_VALUE;
    Result.StandardError = EMPTY_VALUE;
    Result.Forecast     = EMPTY_VALUE;
    Result.CurrentValue = EMPTY_VALUE;
    Result.CurrentSlope = EMPTY_VALUE;

    const int Degree = 3;
    const int BasisCount = KnotCount + Degree + 1;
    const int DOF = NPeriod - BasisCount;

    if(DOF <= 0){
        return Result;
    }

    double Prices[];
    ArrayResize(Prices, NPeriod);

    for(int i = 0; i < NPeriod; i++){
        Prices[i] = GetAppliedPrice(Applied, open, high, low, close, start + i);

        if(!MathIsValidNumber(Prices[i]) || Prices[i] == EMPTY_VALUE){
            return Result;
        }
    }

    double Matrix[];
    double KnotVector[];

    if(!CalculateSplineMatrix(Matrix, KnotVector)){
        return Result;
    }

    double Coefficients[];

    if(!CalculateSplineQR(Matrix, Prices, NPeriod, BasisCount, Coefficients)){
        return Result;
    }

    double MeanPrice = 0.0;

    for(int i = 0; i < NPeriod; i++){
        MeanPrice += Prices[i];
    }

    MeanPrice /= NPeriod;

    double SSE = 0.0;
    double SST = 0.0;

    for(int i = 0; i < NPeriod; i++){
        double X = (double)(NPeriod - 1 - i) / (NPeriod - 1);

        double FittedValue = 0.0;
        double Derivative = 0.0;

        if(!EvaluateSpline(X, Degree, KnotVector, Coefficients, FittedValue, Derivative)){
            return Result;
        }

        double Residual = Prices[i] - FittedValue;

        SSE += Residual * Residual;

        double Difference = Prices[i] - MeanPrice;

        SST += Difference * Difference;
    }

    Result.Residual      = MathSqrt(SSE / DOF);
    Result.StandardError = MathSqrt(SSE / DOF);

    // R2
    if(SST > 0.0){
        Result.R2 = 1.0 - (SSE / SST);
    }
    else{
        Result.R2 = 0.0;
    }

    double CurrentX = 1.0;

    if(!EvaluateSpline(CurrentX, Degree, KnotVector, Coefficients, Result.CurrentValue, Result.CurrentSlope)){
        return Result;
    }

    Result.CurrentSlope /= (NPeriod - 1);

    Result.Forecast = Result.CurrentValue + (Result.CurrentSlope * ForecastP);

    if(!MathIsValidNumber(Result.Forecast)){
        return Result;
    }
    
    return Result;
}

// Reg line
void CalculateRegressionLine(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    rates_total
){
    ArrayInitialize(RegressionBuffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - NPeriod; i++){
        SplineRegression Result = CalculateSplineRegression(open, high, low, close, i);

        if(Result.Forecast == EMPTY_VALUE){
            continue;
        }

        RegressionBuffer[i] = Result.CurrentValue;
    }
}

// Drawing Forecast Line
void DrawForecast(
    const datetime &time[],
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[]
){
    SplineRegression Result = CalculateSplineRegression(open, high, low, close, 0);
    
    if(Result.Forecast == EMPTY_VALUE){
        ObjectDelete(0, ObjectFName);
        return;
    }

    double CurrentValue = Result.CurrentValue;

    datetime ForecastTime = time[0] + PeriodSeconds(_Period) * ForecastP;

    if(ObjectFind(0, ObjectFName) < 0){
        ObjectCreate(0, ObjectFName, OBJ_TREND, 0, time[0], CurrentValue, ForecastTime, Result.Forecast);
    }
    else{
        ObjectMove(0, ObjectFName, 0, time[0], CurrentValue);
        ObjectMove(0, ObjectFName, 1, ForecastTime, Result.Forecast);
    }

    ObjectSetInteger(0, ObjectFName, OBJPROP_COLOR, clrDodgerBlue);
    ObjectSetInteger(0, ObjectFName, OBJPROP_STYLE, STYLE_DASH);
    ObjectSetInteger(0, ObjectFName, OBJPROP_WIDTH, 2);
    ObjectSetInteger(0, ObjectFName, OBJPROP_RAY_RIGHT, false);
    ObjectSetInteger(0, ObjectFName, OBJPROP_SELECTABLE, false);
}

// Channels
void CalculateChannels(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    rates_total
){
    ArrayInitialize(UpperChannelBuffer, EMPTY_VALUE);
    ArrayInitialize(LowerChannelBuffer, EMPTY_VALUE);

    if(!ShowChannels){
        return;
    }

    for(int i = 0; i <= rates_total - NPeriod; i++){
        SplineRegression Result = CalculateSplineRegression(open, high, low, close, i);

        if(Result.Forecast == EMPTY_VALUE){
            continue;
        }

        double RegressionValue = Result.CurrentValue;

        double STDV = Result.Residual;

        UpperChannelBuffer[i] = RegressionValue + (STDV * ChannelMult);
        LowerChannelBuffer[i] = RegressionValue - (STDV * ChannelMult);
    }
}

// Statistics Panel
void CreateStatisticsPanel(){
    if(!ShowPanel){
        return;
    }

    for(int i = 0; i < ArraySize(PanelLabels); i++){
        string LabelName = PanelPrefix + PanelLabels[i];

        if(ObjectFind(0, LabelName) >= 0){
            continue;
        }

        ObjectCreate(0, LabelName, OBJ_LABEL, 0, 0, 0);

        ObjectSetInteger(0, LabelName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
        ObjectSetInteger(0, LabelName, OBJPROP_XDISTANCE, 15);
        ObjectSetInteger(0, LabelName, OBJPROP_YDISTANCE, 25 + i * 20);

        ObjectSetInteger(0, LabelName, OBJPROP_COLOR, clrWhite);
        ObjectSetInteger(0, LabelName, OBJPROP_FONTSIZE, 10);
        
        ObjectSetString(0, LabelName, OBJPROP_FONT, "Arial");
        ObjectSetString(0, LabelName, OBJPROP_TEXT, PanelLabels[i] + ": --");

        ObjectSetInteger(0, LabelName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, LabelName, OBJPROP_HIDDEN, true);
    }
}

// Update
void UpdateStatisticsPanel(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[]
){
    if(!ShowPanel){
        return;
    }

    SplineRegression Result = CalculateSplineRegression(open, high, low, close, 0);

    string Values[];
    ArrayResize(Values, 6);

    if(Result.Forecast == EMPTY_VALUE){
        for(int i = 0; i < ArraySize(PanelLabels); i++){
            string LabelName = PanelPrefix + PanelLabels[i];
            ObjectSetString(0, LabelName, OBJPROP_TEXT, PanelLabels[i] + ": --");
        }

        return;
    }

    Values[0] = DoubleToString(Result.R2 * 100.0, 2) + "%";
    Values[1] = DoubleToString(Result.Residual, _Digits);
    Values[2] = DoubleToString(Result.StandardError, _Digits);
    Values[3] = DoubleToString(Result.Forecast, _Digits);
    Values[4] = DoubleToString(Result.CurrentValue, _Digits);
    Values[5] = DoubleToString(Result.CurrentSlope, _Digits);

    for(int i = 0; i < ArraySize(PanelLabels); i++){
        string LabelName = PanelPrefix + PanelLabels[i];

        ObjectSetString(0, LabelName, OBJPROP_TEXT, PanelLabels[i] + ": " + Values[i]);
    }
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnCalculate() Function

int  OnCalculate(
   const int        rates_total,       
   const int        prev_calculated,   
   const datetime&  time[],            
   const double&    open[],            
   const double&    high[],            
   const double&    low[],             
   const double&    close[],           
   const long&      tick_volume[],     
   const long&      volume[],          
   const int&       spread[]           
){
    if(rates_total < NPeriod){
        return 0;
    }

    SetArraysAsSeries(open, high, low, close, time);

    CalculateRegressionLine(open, high, low, close, rates_total);
    
    DrawForecast(time, open, high, low, close);

    CalculateChannels(open, high, low, close, rates_total);

    UpdateStatisticsPanel(open, high, low, close);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    ObjectDelete(0, ObjectFName);

    for(int i = 0; i < ArraySize(PanelLabels); i++){
        ObjectDelete(0, PanelPrefix + PanelLabels[i]);
    }
    
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}