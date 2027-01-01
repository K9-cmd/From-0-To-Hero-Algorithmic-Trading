//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete LOESS and LOWESS Non-Linear regressions"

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

struct LOWESSLOESSRegression{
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
string PanelPrefix = "NonLOWESSLOESSRegressionPanel_";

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

input group                 "LOWESS/LOESS Settings"
input double                Span         = 0.30;        // Span
input int                   RobustIter   = 2;           // Robust Iterations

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
    
    if(RobustIter < 0 || RobustIter > 10){
        Print("Invalid Robust Iterations settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(Span < 0.05 || Span > 1.0){
        Print("Invalid Span settings. Span Minimum: 0.05. Span Maximum: 1.0");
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
// Tricube Weight
double CalculateTricubeWeight(const double U){
    if(MathAbs(U) >= 1.0){
        return 0.0;
    }

    double Weight = 1.0 - MathPow(MathAbs(U), 3);

    return MathPow(Weight, 3);
}

// Robust Weight
double CalculateRobustWeight(
    const double Residual,
    const double MedianResidual
){
    if(MedianResidual <= 1e-12){
        return 1.0;
    }

    double U = MathAbs(Residual) / (6.0 * MedianResidual);

    if(U >= 1.0){
        return 0.0;
    }

    double Weight = 1.0 - U * U;

    return Weight * Weight;
}

// Median
double CalculateMedian(
    const double &Values[],
    const int    Count
){
    if(Count <= 0){
        return EMPTY_VALUE;
    }

    double SortedValues[];
    ArrayResize(SortedValues, Count);

    for(int i = 0; i < Count; i++){
        SortedValues[i] = Values[i];
    }

    ArraySort(SortedValues);

    if(Count % 2 == 0){
        return (SortedValues[Count / 2 - 1] + SortedValues[Count / 2]) / 2.0;
    }

    return SortedValues[Count / 2];
}

// LLR
bool CalculateLocalLinearRegression(
    const double &Prices[],
    const double &RobustWeights[],
    const int    &Period,
    const int    TargetIndex,
    const int    Neighbours,
    double       &FittedValue,
    double       &Slope
){
    double X0 = 1.0 - (2.0 * TargetIndex / (Period - 1));

    int HalfWindow = Neighbours / 2;
    int StartIndex = MathMax(0, TargetIndex - HalfWindow);
    int EndIndex   = MathMin(Period - 1, StartIndex + Neighbours - 1);

    StartIndex = MathMax(0, EndIndex - Neighbours + 1);

    double Bandwidth = MathMax(MathAbs((1.0 - (2.0 * StartIndex / (Period - 1))) - X0), MathAbs((1.0 - (2.0 * EndIndex / (Period - 1))) - X0));

    if(Bandwidth <= 0.0){
        return false;
    }

    Bandwidth *= 1.000001;

    double S0 = 0.0;
    double S1 = 0.0;
    double S2 = 0.0;

    double T0 = 0.0;
    double T1 = 0.0;

    for(int i = StartIndex; i <= EndIndex; i++){
        double Xi = 1.0 - (2.0 * i / (Period - 1));
        double Z  = Xi - X0;

        double U = MathAbs(Z) / Bandwidth;
        double DistanceWeight = CalculateTricubeWeight(U);

        double Weight = DistanceWeight * RobustWeights[i];

        if(Weight <= 0.0){
            continue;
        }

        S0 += Weight;
        S1 += Weight * Z;
        S2 += Weight * Z * Z;

        T0 += Weight * Prices[i];
        T1 += Weight * Z * Prices[i];
    }

    double Denominator = S0 * S2 - S1 * S1;

    if(S0 <= 0.0 || MathAbs(Denominator) < 1e-12){
        return false;
    }

    FittedValue = (T0 * S2 - T1 * S1) / Denominator;
    Slope       = (S0 * T1 - S1 * T0) / Denominator;

    return true;
}

// LR
LOWESSLOESSRegression CalculateLOESSLOWESSRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    LOWESSLOESSRegression Result;

    Result.R2       = EMPTY_VALUE;
    Result.Residual = EMPTY_VALUE;
    Result.StandardError = EMPTY_VALUE;
    Result.Forecast = EMPTY_VALUE;
    Result.CurrentValue = EMPTY_VALUE;
    Result.CurrentSlope = EMPTY_VALUE;

    double Prices[];
    double FittedValues[];
    double Residuals[];
    double AbsoluteResiduals[];
    double RobustWeights[];

    ArrayResize(Prices, NPeriod);
    ArrayResize(FittedValues, NPeriod);
    ArrayResize(Residuals, NPeriod);
    ArrayResize(AbsoluteResiduals, NPeriod);
    ArrayResize(RobustWeights, NPeriod);

    for(int i = 0; i < NPeriod; i++){
        Prices[i] = GetAppliedPrice(Applied, open, high, low, close, start + i);

        if(!MathIsValidNumber(Prices[i]) || Prices[i] == EMPTY_VALUE){
            return Result;
        }

        RobustWeights[i] = 1.0;
    }

    int Neighbours = (int)MathCeil(Span * NPeriod);

    Neighbours = MathMax(2, Neighbours);
    Neighbours = MathMin(NPeriod, Neighbours);

    // IRLS
    for(int Iter = 0; Iter < RobustIter; Iter++){
        for(int i = 0; i < NPeriod; i++){
            double FittedValue = 0.0;
            double Slope = 0.0;

            if(!CalculateLocalLinearRegression(Prices, RobustWeights, NPeriod, i, Neighbours, FittedValue, Slope)){
                return Result;
            }

            FittedValues[i] = FittedValue;
            Residuals[i]    = Prices[i] - FittedValue;
            AbsoluteResiduals[i] = MathAbs(Residuals[i]);
        }

        double MedianResidual = CalculateMedian(AbsoluteResiduals, NPeriod);

        if(MedianResidual == EMPTY_VALUE){
            return Result;
        }

        for(int i = 0; i < NPeriod; i++){
            RobustWeights[i] = CalculateRobustWeight(Residuals[i], MedianResidual);
        }
    }

    for(int i = 0; i < NPeriod; i++){
        double FittedValue = 0.0;
        double Slope = 0.0;

        if(!CalculateLocalLinearRegression(Prices, RobustWeights, NPeriod, i, Neighbours, FittedValue, Slope)){
            return Result;
        }

        FittedValues[i] = FittedValue;

        Residuals[i] = Prices[i] - FittedValue;

        AbsoluteResiduals[i] = MathAbs(Residuals[i]);

        if(i == 0){
            Result.CurrentValue = FittedValue;
            Result.CurrentSlope = Slope;
        }
    }

    double MeanPrice = 0.0;

    for(int i = 0; i < NPeriod; i++){
        MeanPrice += Prices[i];
    }

    MeanPrice /= NPeriod;

    double ResidualSumSquared = 0.0;
    double TotalSumSquared    = 0.0;

    for(int i = 0; i < NPeriod; i++){
        double Residual = Prices[i] - FittedValues[i];
        double Deviation = Prices[i] - MeanPrice;

        ResidualSumSquared += Residual * Residual;
        TotalSumSquared += Deviation * Deviation;
    }

    // R2
    if(TotalSumSquared > 1e-12){
        Result.R2 = 1.0 - (ResidualSumSquared / TotalSumSquared);
    }
    else{
        Result.R2 = 0.0;
    }

    // Residual
    Result.Residual = MathSqrt(ResidualSumSquared / NPeriod);

    // SE
    if(NPeriod > 2){
        Result.StandardError = MathSqrt(ResidualSumSquared / (NPeriod - 2));
    }
    else{
        return Result;
    }

    // Forecast
    double ForecastX = 2.0 * ForecastP / (NPeriod - 1);

    Result.Forecast = Result.CurrentValue + Result.CurrentSlope * ForecastX;
    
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
        LOWESSLOESSRegression Result = CalculateLOESSLOWESSRegression(open, high, low, close, i);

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
    LOWESSLOESSRegression Result = CalculateLOESSLOWESSRegression(open, high, low, close, 0);
    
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
        LOWESSLOESSRegression Result = CalculateLOESSLOWESSRegression(open, high, low, close, i);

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

    LOWESSLOESSRegression Result = CalculateLOESSLOWESSRegression(open, high, low, close, 0);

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