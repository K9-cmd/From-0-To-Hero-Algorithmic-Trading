//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Polynomial Non-Linear Regression"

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

struct PolynomialRegression{
    double Coefficients[];
    double R2;
    double Residual;
    double StandardError;
    double Forecast;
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
string PanelPrefix = "NonPolynomialRegressionPanel_";

string PanelLabels[] = {
    "Degree",
    "R-Squared",
    "Residual",
    "Standard Error",
    "Forecast"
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

input group                 "Polynomial Settings"
input int                   Degree       = 2;           // Polynomial Degree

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
    
    if(Degree <= 0.0 || Degree > 5 || NPeriod <= Degree + 1){
        Print("Invalid Degree settings");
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
bool BuildPolynomialMatrix(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start,
    double       &Matrix[],
    double       &Prices[]
){
    int Rows = NPeriod;
    int Cols = Degree + 1;

    ArrayResize(Matrix, Rows * Cols);
    ArrayResize(Prices, Rows);

    for(int i = 0; i < Rows; i++){
        double X = 1.0 - (2.0 * i / (NPeriod - 1));

        Prices[i] = GetAppliedPrice(Applied, open, high, low, close, start + i);

        for(int j = 0; j < Cols; j++){
            Matrix[i * Cols + j] = MathPow(X, j);
        }
    }

    for(int i = 0; i < ArraySize(Prices); i++){
        if(Prices[i] == EMPTY_VALUE || !MathIsValidNumber(Prices[i])){
            return false;
        }
    }

    return true;
}

// QR
bool SolvePolynomialQR(
    double &Matrix[],
    double &Prices[],
    double &Coefficients[]
){
    int Rows = NPeriod;
    int Cols = Degree + 1;

    double V[];
    double Norm;
    double Alpha;
    double Beta;
    double DotProduct;
    double VNormSquared;

    ArrayResize(Coefficients, Cols);
    ArrayResize(V, Rows);

    ArrayInitialize(Coefficients, 0.0);
    ArrayInitialize(V, 0.0);

    for(int k = 0; k < Cols; k++){
        Norm = 0.0;

        for(int i = k; i < Rows; i++){
            Norm += MathPow(Matrix[i * Cols + k], 2);
        }

        Norm = MathSqrt(Norm);

        if(Norm < 0.0000000001){
            return false;
        }

        Alpha = Matrix[k * Cols + k];

        if(Alpha >= 0.0){
            Alpha = -Norm;
        }
        else{
            Alpha = Norm;
        }

        ArrayInitialize(V, 0.0);

        for(int i = k; i < Rows; i++){
            V[i] = Matrix[i * Cols + k];
        }

        V[k] -= Alpha;

        VNormSquared = 0.0;

        for(int i = k; i < Rows; i++){
            VNormSquared += MathPow(V[i], 2);
        }

        if(VNormSquared < 0.0000000001){
            return false;
        }

        Beta = 2.0 / VNormSquared;

        for(int j = k; j < Cols; j++){
            DotProduct = 0.0;

            for(int i = k; i < Rows; i++){
                DotProduct += V[i] * Matrix[i * Cols + j];
            }

            DotProduct *= Beta;

            for(int i = k; i < Rows; i++){
                Matrix[i * Cols + j] -= DotProduct * V[i];
            }
        }

        DotProduct = 0.0;

        for(int i = k; i < Rows; i++){
            DotProduct += V[i] * Prices[i];
        }

        DotProduct *= Beta;

        for(int i = k; i < Rows; i++){
            Prices[i] -= DotProduct * V[i];
        }

        Matrix[k * Cols + k] = Alpha;

        for(int i = k + 1; i < Rows; i++){
            Matrix[i * Cols + k] = 0.0;
        }
    }

    for(int i = Cols - 1; i >= 0; i--){
        double Sum = Prices[i];

        for(int j = i + 1; j < Cols; j++){
            Sum -= Matrix[i * Cols + j] * Coefficients[j];
        }

        double Diagonal = Matrix[i * Cols + i];

        if(MathAbs(Diagonal) < 0.0000000001){
            return false;
        }

        Coefficients[i] = Sum / Diagonal;
    }

    return true;
}

// LR
PolynomialRegression CalculatePolyRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    PolynomialRegression Result;

    Result.R2       = 0.0;
    Result.Residual = 0.0;
    Result.StandardError = 0.0;
    Result.Forecast = 0.0;

    double Matrix[];
    double Prices[];

    if(!BuildPolynomialMatrix(open, high, low, close, start, Matrix, Prices)){
        return Result;
    }

    if(!SolvePolynomialQR(Matrix, Prices, Result.Coefficients)){
        return Result;
    }

    double MeanY = 0.0;
    double SumSquaredResiduals = 0.0;
    double SumSquaredTotal = 0.0;

    for(int i = 0; i < NPeriod; i++){
        double X = 1.0 - (2.0 * i / (NPeriod - 1));
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + i);

        MeanY += Y;
    }

    MeanY /= NPeriod;

    for(int i = 0; i < NPeriod; i++){
        double X = 1.0 - (2.0 * i / (NPeriod - 1));
        
        double PredictedY = 0.0;

        for(int j = 0; j < ArraySize(Result.Coefficients); j++){
            PredictedY += Result.Coefficients[j] * MathPow(X, j);
        }

        double Y = GetAppliedPrice(Applied, open, high, low, close, start + i);

        double Residual = Y - PredictedY;

        SumSquaredResiduals += MathPow(Residual, 2);
        SumSquaredTotal     += MathPow(Y - MeanY, 2);
    }

    // Residuals
    Result.Residual = MathSqrt(SumSquaredResiduals / NPeriod);

    if(SumSquaredTotal > 0.0){
        Result.R2 = 1.0 - (SumSquaredResiduals / SumSquaredTotal);
    }
    else{
        Result.R2 = 0.0;
    }

    // SE
    Result.StandardError = MathSqrt(SumSquaredResiduals / (NPeriod - Degree - 1));

    // Forecast
    double ForecastX = 1.0 + (2.0 * ForecastP / (NPeriod - 1));

    Result.Forecast = 0.0;

    for(int j = 0; j < ArraySize(Result.Coefficients); j++){
        Result.Forecast += Result.Coefficients[j] * MathPow(ForecastX, j);
    }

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
        PolynomialRegression Result = CalculatePolyRegression(open, high, low, close, i);

        if(Result.Forecast == EMPTY_VALUE){
            continue;
        }

        double X = 1.0;
        double RegressionValue = 0.0;

        for(int j = 0; j < ArraySize(Result.Coefficients); j++){
            RegressionValue += Result.Coefficients[j] * MathPow(X, j);
        }

        RegressionBuffer[i] = RegressionValue;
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
    PolynomialRegression Result = CalculatePolyRegression(open, high, low, close, 0);
    
    if(Result.Forecast == EMPTY_VALUE){
        ObjectDelete(0, ObjectFName);
        return;
    }

    double CurrentValue = 0.0;

    for(int j = 0; j < ArraySize(Result.Coefficients); j++){
        CurrentValue += Result.Coefficients[j] * MathPow(1.0, j);
    }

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
        PolynomialRegression Result = CalculatePolyRegression(open, high, low, close, i);

        if(Result.Forecast == EMPTY_VALUE){
            continue;
        }

        double RegressionValue = 0.0;

        for(int j = 0; j < ArraySize(Result.Coefficients); j++){
            RegressionValue += Result.Coefficients[j] * MathPow(1.0, j);
        }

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

    PolynomialRegression Result = CalculatePolyRegression(open, high, low, close, 0);

    string Values[];
    ArrayResize(Values, 5);

    Values[0] = IntegerToString(Degree);
    Values[1] = DoubleToString(Result.R2 * 100.0, 2) + "%";
    Values[2] = DoubleToString(Result.Residual, _Digits);
    Values[3] = DoubleToString(Result.StandardError, _Digits);
    Values[4] = DoubleToString(Result.Forecast, _Digits);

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