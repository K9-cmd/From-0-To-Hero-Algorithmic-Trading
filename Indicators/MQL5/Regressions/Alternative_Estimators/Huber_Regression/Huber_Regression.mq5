//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Huber Linear Regression"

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

struct LinearRegression{
    double Slope;
    double Intercept;
    double R2;
    double Residual;
    double StandardError;
    double Forecast;
};

#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Linear Regression: Fitted Line"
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
string ObjectFName = "Linear Regression Forecast";
string PanelPrefix = "LinearRegressionPanel_";

string PanelLabels[] = {
    "Slope",
    "Intercept",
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

input group                 "Huber Settings"
input double                Delta        = 1.345;       // Delta (Huber Threshold)
input double                MaxI         = 20;          // Max IRLS Iterations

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

    if(Delta < 0.001 || Delta > 10.0){
        Print("Delta settings are invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(MaxI < 1 || MaxI > 1000){
        Print("Max IRLS settings are invalid");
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
// LR
LinearRegression CalculateHuberRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    LinearRegression Result;

    Result.Slope         = 0.0;
    Result.Intercept     = 0.0;
    Result.R2            = 0.0;
    Result.Residual      = 0.0;
    Result.StandardError = 0.0;
    Result.Forecast      = 0.0;

    double SumX = 0.0;
    double SumY = 0.0;

    double XValues[];
    double YValues[];

    ArrayResize(XValues, NPeriod);
    ArrayResize(YValues, NPeriod);

    for(int j = 0; j < NPeriod; j++){
        XValues[j] = NPeriod - 1 - j;
        YValues[j] = GetAppliedPrice(Applied, open, high, low, close, start + j);

        SumX += XValues[j];
        SumY += YValues[j];
    }

    double MeanX = SumX / NPeriod;
    double MeanY = SumY / NPeriod;

    double Sxx = 0.0;
    double Sxy = 0.0;

    for(int j = 0; j < NPeriod; j++){
        Sxx += MathPow(XValues[j] - MeanX, 2);
        Sxy += (XValues[j] - MeanX) * (YValues[j] - MeanY);
    }

    if(Sxx <= 0.0){
        return Result;
    }

    Result.Slope = Sxy / Sxx;
    Result.Intercept = MeanY - Result.Slope * MeanX;

    double Weights[];
    double Residuals[];

    ArrayResize(Weights, NPeriod);
    ArrayResize(Residuals, NPeriod);

    // IRLS
    for(int Iteration = 0; Iteration < MaxI; Iteration++){

        // Residuals
        for(int j = 0; j < NPeriod; j++){
            double PredictedY = Result.Intercept + Result.Slope * XValues[j];
            Residuals[j] = YValues[j] - PredictedY;
        }

        // Residuals Scale
        double AbsoluteResiduals[];
        ArrayResize(AbsoluteResiduals, NPeriod);

        for(int j = 0; j < NPeriod; j++){
            AbsoluteResiduals[j] = MathAbs(Residuals[j]);
        }

        double Scale = 1.4826 * CalculateMedian(AbsoluteResiduals);

        if(Scale <= 0.000000000001){
            break;
        }

        // Weights
        double SumWeight = 0.0;
        double WeightedX = 0.0;
        double WeightedY = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double U = MathAbs(Residuals[j]) / Scale;

            Weights[j] = 1.0;

            if(U > Delta){
                Weights[j] = Delta / U;
            }

            SumWeight += Weights[j];
            WeightedX += Weights[j] * XValues[j];
            WeightedY += Weights[j] * YValues[j];
        }

        if(SumWeight <= 0.0){
            break;
        }

        double WeightedMeanX = WeightedX / SumWeight;
        double WeightedMeanY = WeightedY / SumWeight;

        double WeightedSxx = 0.0;
        double WeightedSxy = 0.0;

        for(int j = 0; j < NPeriod; j++){
            WeightedSxx += Weights[j] * MathPow(XValues[j] - WeightedMeanX, 2);

            WeightedSxy += Weights[j] *
                           (XValues[j] - WeightedMeanX) *
                           (YValues[j] - WeightedMeanY);
        }

        if(WeightedSxx <= 0.0){
            break;
        }

        double NewSlope = WeightedSxy / WeightedSxx;
        double NewIntercept = WeightedMeanY - NewSlope * WeightedMeanX;

        double SlopeChange = MathAbs(NewSlope - Result.Slope);
        double InterceptChange = MathAbs(NewIntercept - Result.Intercept);

        Result.Slope = NewSlope;
        Result.Intercept = NewIntercept;

        if(SlopeChange < 0.000000000001 && InterceptChange < 0.000000000001){
            break;
        }
    }

    // Residuals
    double SumSquaredResiduals = 0.0;
    double SST = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double PredictedY = Result.Intercept + Result.Slope * XValues[j];
        double Residual = YValues[j] - PredictedY;

        SumSquaredResiduals += Residual * Residual;

        if(j == 0){
            Result.Residual = Residual;
        }

        SST += MathPow(YValues[j] - MeanY, 2);
    }

    // R2
    if(SST > 0.0){
        Result.R2 = 1.0 - (SumSquaredResiduals / SST);
    }

    // SE
    Result.StandardError = MathSqrt(SumSquaredResiduals / (NPeriod - 2));

    // Forecast
    double ForecastX = NPeriod - 1 + ForecastP;

    Result.Forecast = Result.Intercept + Result.Slope * ForecastX;

    return Result;
}

// Median
double CalculateMedian(
    double &Values[]
){
    int Size = ArraySize(Values);

    if(Size <= 0){
        return 0.0;
    }

    ArraySort(Values);

    if(Size % 2 == 0){
        return (Values[Size / 2 - 1] + Values[Size / 2]) / 2.0;
    }

    return Values[Size / 2];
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
        LinearRegression Result = CalculateHuberRegression(open, high, low, close, i);

        double X = NPeriod - 1;

        RegressionBuffer[i] = Result.Intercept + Result.Slope * X;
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
    LinearRegression Result = CalculateHuberRegression(open, high, low, close, 0);

    double CurrentValue = Result.Intercept + Result.Slope * (NPeriod - 1);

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
        LinearRegression Result = CalculateHuberRegression(open, high, low, close, i);

        double SumSquaredResiduals = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double X = NPeriod - 1 - j;
            double Y = GetAppliedPrice(Applied, open, high, low, close, i + j);

            double PredictedY = Result.Intercept + Result.Slope * X;
            double Residual   = Y - PredictedY;

            SumSquaredResiduals += Residual * Residual;
        }

        double STDV = MathSqrt(SumSquaredResiduals / NPeriod);

        double RegressionValue = Result.Intercept + Result.Slope * (NPeriod - 1);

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

    LinearRegression Result = CalculateHuberRegression(open, high, low, close, 0);

    string Values[];
    ArrayResize(Values, 6);

    Values[0] = DoubleToString(Result.Slope, 6);
    Values[1] = DoubleToString(Result.Intercept, _Digits);
    Values[2] = DoubleToString(Result.R2 * 100.0, 2) + "%";
    Values[3] = DoubleToString(Result.Residual, _Digits);
    Values[4] = DoubleToString(Result.StandardError, _Digits);
    Values[5] = DoubleToString(Result.Forecast, _Digits);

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
        Print("Not enough data");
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