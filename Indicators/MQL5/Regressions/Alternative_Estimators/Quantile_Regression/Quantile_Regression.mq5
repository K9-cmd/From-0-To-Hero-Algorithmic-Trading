//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Quantile Linear Regression"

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

input group                 "Quantile Settings"
input double                Quantile     = 0.5;         // Target Quantile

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

    if(Quantile <= 0.0 || Quantile >= 1.0){
        Print("Quantile settings are invalid (Valid range: between 0 and 1)");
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
LinearRegression CalculateQuantileRegression(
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

    double XValues[];
    double YValues[];

    ArrayResize(XValues, NPeriod);
    ArrayResize(YValues, NPeriod);

    double SumX = 0.0;
    double SumY = 0.0;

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
        double DX = XValues[j] - MeanX;
        double DY = YValues[j] - MeanY;

        Sxx += DX * DX;
        Sxy += DX * DY;
    }

    if(Sxx <= 0.0){
        return Result;
    }

    Result.Slope = Sxy / Sxx;
    Result.Intercept = MeanY - Result.Slope * MeanX;

    double SSE = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double Predicted = Result.Intercept + Result.Slope * XValues[j];
        double Residual = YValues[j] - Predicted;

        SSE += Residual * Residual;
    }

    double Scale = MathSqrt(SSE / NPeriod);
    double Epsilon = MathMax(Scale * 0.000001, 0.000000000001);

    double Weights[];
    ArrayResize(Weights, NPeriod);

    const int MaxIterations = 100;

    double Tolerance = MathMax(Scale * 0.00000001, 0.000000000001);

    for(int Iteration = 0; Iteration < MaxIterations; Iteration++){

        double MaxWeight = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double Predicted = Result.Intercept + Result.Slope * XValues[j];
            double Residual = YValues[j] - Predicted;

            if(Residual >= 0.0){
                Weights[j] = Quantile / MathMax(MathAbs(Residual), Epsilon);
            }
            else{
                Weights[j] = (1.0 - Quantile) / MathMax(MathAbs(Residual), Epsilon);
            }

            MaxWeight = MathMax(MaxWeight, Weights[j]);
        }

        double WeightSum = 0.0;
        double WeightedX = 0.0;
        double WeightedY = 0.0;

        for(int j = 0; j < NPeriod; j++){
            Weights[j] /= MaxWeight;

            WeightSum += Weights[j];
            WeightedX += Weights[j] * XValues[j];
            WeightedY += Weights[j] * YValues[j];
        }

        if(WeightSum <= 0.0){
            break;
        }

        double WeightedMeanX = WeightedX / WeightSum;
        double WeightedMeanY = WeightedY / WeightSum;

        double WeightedSxx = 0.0;
        double WeightedSxy = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double DX = XValues[j] - WeightedMeanX;
            double DY = YValues[j] - WeightedMeanY;

            WeightedSxx += Weights[j] * DX * DX;
            WeightedSxy += Weights[j] * DX * DY;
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

        if(SlopeChange <= Tolerance && InterceptChange <= Tolerance){
            break;
        }
    }

    SSE = 0.0;

    double QuantileLoss = 0.0;
    double SumY2 = 0.0;

    double NullValues[];
    ArrayResize(NullValues, NPeriod);

    for(int j = 0; j < NPeriod; j++){
        double Predicted = Result.Intercept + Result.Slope * XValues[j];
        double Residual = YValues[j] - Predicted;

        SSE += Residual * Residual;
        SumY2 += YValues[j] * YValues[j];

        if(Residual >= 0.0){
            QuantileLoss += Quantile * Residual;
        }
        else{
            QuantileLoss += (Quantile - 1.0) * Residual;
        }

        NullValues[j] = YValues[j];
    }

    ArraySort(NullValues);

    double Position = (NPeriod - 1) * Quantile;
    int LowerIndex = (int)MathFloor(Position);
    int UpperIndex = (int)MathCeil(Position);

    double NullQuantile = NullValues[LowerIndex];

    if(LowerIndex != UpperIndex){
        NullQuantile += (Position - LowerIndex) *
                        (NullValues[UpperIndex] - NullValues[LowerIndex]);
    }

    double NullLoss = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double Residual = YValues[j] - NullQuantile;

        if(Residual >= 0.0){
            NullLoss += Quantile * Residual;
        }
        else{
            NullLoss += (Quantile - 1.0) * Residual;
        }
    }

    if(NullLoss > 0.0){
        Result.R2 = 1.0 - QuantileLoss / NullLoss;
    }

    // Residuals
    Result.Residual = YValues[0] - (Result.Intercept + Result.Slope * XValues[0]);

    // SE
    Result.StandardError = MathSqrt(SSE / (NPeriod - 2));

    // Forecast
    Result.Forecast = Result.Intercept + Result.Slope * (NPeriod - 1 + ForecastP);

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
        LinearRegression Result = CalculateQuantileRegression(open, high, low, close, i);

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
    LinearRegression Result = CalculateQuantileRegression(open, high, low, close, 0);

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
        LinearRegression Result = CalculateQuantileRegression(open, high, low, close, i);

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

    LinearRegression Result = CalculateQuantileRegression(open, high, low, close, 0);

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