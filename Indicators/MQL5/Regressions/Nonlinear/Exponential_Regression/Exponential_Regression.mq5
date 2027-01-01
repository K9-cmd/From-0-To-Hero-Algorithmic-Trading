//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Exponential Non-Linear regressions"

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

struct ExponentialRegression{
    double R2;
    double Residual;
    double StandardError;
    double Forecast;
    double CurrentValue;
    double CurrentSlope;
    double Beta0;
    double Beta1;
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
// Solve QR
bool CalculateExponentialQR(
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


// LR
ExponentialRegression CalculateExponentialRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    ExponentialRegression Result;

    Result.R2           = EMPTY_VALUE;
    Result.Residual     = EMPTY_VALUE;
    Result.StandardError = EMPTY_VALUE;
    Result.Forecast     = EMPTY_VALUE;
    Result.CurrentValue = EMPTY_VALUE;
    Result.CurrentSlope = EMPTY_VALUE;

    const int Rows = NPeriod;
    const int Cols = 2;

    double Matrix[];
    double LogPrices[];

    ArrayResize(Matrix, Rows * Cols);
    ArrayResize(LogPrices, Rows);

    for(int i = 0; i < Rows; i++){
        double Price = GetAppliedPrice(Applied, open, high, low, close, start + i);

        if(Price <= 0.0 || !MathIsValidNumber(Price)){
            return Result;
        }

        double X = (double)(Rows - 1 - i) / (Rows - 1);

        Matrix[i * Cols] = 1.0;
        Matrix[i * Cols + 1] = X;

        LogPrices[i] = MathLog(Price);
    }

    double Coefficients[];

    if(!CalculateExponentialQR(Matrix, LogPrices, Rows, Cols, Coefficients)){
        return Result;
    }

    Result.Beta0 = Coefficients[0];
    Result.Beta1 = Coefficients[1];

    double MeanLogPrice = 0.0;

    for(int i = 0; i < Rows; i++){
        MeanLogPrice += LogPrices[i];
    }

    MeanLogPrice /= Rows;

    double SSE = 0.0;
    double SST = 0.0;

    for(int i = 0; i < Rows; i++){
        double X = (double)(Rows - 1 - i) / (Rows - 1);

        double PredictedLogPrice = Coefficients[0] + Coefficients[1] * X;

        double Residual = LogPrices[i] - PredictedLogPrice;

        SSE += Residual * Residual;

        double Deviation = LogPrices[i] - MeanLogPrice;

        SST += Deviation * Deviation;
    }

    // R2
    if(SST > 0.0){
        Result.R2 = 1.0 - (SSE / SST);
    }
    else{
        Result.R2 = 0.0;
    }

    // Residual
    Result.Residual = MathSqrt(SSE / Rows);

    // SE
    Result.StandardError = MathSqrt(SSE / (Rows - Cols));

    double CurrentX = 1.0;

    double CurrentLogPrice = Coefficients[0] + Coefficients[1] * CurrentX;

    Result.CurrentValue = MathExp(CurrentLogPrice);

    // Slope per candle
    Result.CurrentSlope = Result.CurrentValue * Coefficients[1] / (Rows - 1);

    // Forecast
    double ForecastX = 1.0 + (double)ForecastP / (Rows - 1);

    double ForecastLogPrice = Coefficients[0] + Coefficients[1] * ForecastX;

    if(!MathIsValidNumber(ForecastLogPrice)){
        return Result;
    }

    Result.Forecast = MathExp(ForecastLogPrice);
    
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
        ExponentialRegression Result = CalculateExponentialRegression(open, high, low, close, i);

        if(Result.Forecast == EMPTY_VALUE){
            continue;
        }

        for(int j = 0; j < NPeriod; j++){
            double X = (double)(NPeriod - 1 - j) / (NPeriod - 1);

            double LogPrice = Result.Beta0 + Result.Beta1 * X;

            int BufferIndex = i + j;

            RegressionBuffer[BufferIndex] = MathExp(LogPrice);
        }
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
    ExponentialRegression Result = CalculateExponentialRegression(open, high, low, close, 0);
    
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
        ExponentialRegression Result = CalculateExponentialRegression(open, high, low, close, i);

        if(Result.Forecast == EMPTY_VALUE){
            continue;
        }

        double RegressionValue = Result.CurrentValue;

        double ChannelDistance = ChannelMult * Result.StandardError;

        double Multiplier = MathExp(ChannelDistance);

        UpperChannelBuffer[i] = RegressionValue * Multiplier;
        LowerChannelBuffer[i] = RegressionValue / Multiplier;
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

    ExponentialRegression Result = CalculateExponentialRegression(open, high, low, close, 0);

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