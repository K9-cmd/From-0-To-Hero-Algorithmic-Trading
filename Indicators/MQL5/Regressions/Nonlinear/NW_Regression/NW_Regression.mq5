//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Nadarya-Watson Non-Linear Regression"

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

struct NWResults{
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
string PanelPrefix = "NWResultsPanel_";

string PanelLabels[] = {
    "Current Slope",
    "Current Value",
    "R-Squared",
    "Residual",
    "Standard Error",
    "Forecast"
};

// Enums
enum ENUM_KERNEL_TYPE{
    KERNEL_GAUSSIAN,
    KERNEL_EPANECHNIKOV,
    KERNEL_UNIFORM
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

input group                 "NW Regression Settings"
input ENUM_KERNEL_TYPE      KernelType   = KERNEL_GAUSSIAN; // Kernel Selection
input double                Bandwidth    = 0.30;        // Bandwidth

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

    if(Bandwidth <= 0.0){
        Print("Invalid Bandwidth settings");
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
// Weight
double CalculateKernelWeight(
    const double U,
    const ENUM_KERNEL_TYPE Type
){
    double Weight = 0.0;

    switch(Type){
        case KERNEL_GAUSSIAN:
            Weight = MathExp(-0.5 * U * U);
            break;

        case KERNEL_EPANECHNIKOV:
            if(MathAbs(U) < 1.0){
                Weight = 0.75 * (1.0 - U * U);
            }
            break;

        case KERNEL_UNIFORM:
            if(MathAbs(U) < 1.0){
                Weight = 0.5;
            }
            break;

        default:
            return 0.0;
    }

    return Weight;
}

double CalculateNWValue(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    Shift,
    const int    Period,
    const double IBandwidth,
    const ENUM_KERNEL_TYPE Type
){
    if(Period < 2 || IBandwidth <= 0.0){
        return EMPTY_VALUE;
    }

    if(Shift < 0 || Shift + Period > ArraySize(close)){
        return EMPTY_VALUE;
    }

    double WeightedSum = 0.0;
    double WeightSum   = 0.0;

    double H = IBandwidth * Period;

    for(int i = 0; i < Period; i++){
        double U = (double)i / H;

        double Weight = CalculateKernelWeight(U, Type);

        if(Weight <= 0.0){
            continue;
        }

        double Price = GetAppliedPrice(Applied, open, high, low, close, Shift + i);

        WeightedSum += Weight * Price;
        WeightSum   += Weight;
    }

    if(WeightSum <= 1e-12){
        return EMPTY_VALUE;
    }

    return WeightedSum / WeightSum;
}

// LR
NWResults CalculateNWRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    Shift
){
    NWResults Result;

    Result.R2            = 0.0;
    Result.Residual      = 0.0;
    Result.StandardError = 0.0;
    Result.Forecast      = 0.0;
    Result.CurrentValue  = 0.0;
    Result.CurrentSlope  = 0.0;

    if(NPeriod < 3 || ForecastP < 1 || Bandwidth <= 0.0){
        return Result;
    }

    if(Shift < 0 || Shift + (2 * NPeriod - 1) > ArraySize(close)){
        return Result;
    }

    double FittedValues[];
    double Residuals[];

    ArrayResize(FittedValues, NPeriod);
    ArrayResize(Residuals, NPeriod);

    double Mean = 0.0;

    for(int i = 0; i < NPeriod; i++){
        int CurrentShift = Shift + i;

        double FittedValue = CalculateNWValue(open, high, low, close, CurrentShift, NPeriod, Bandwidth, KernelType);

        if(FittedValue == EMPTY_VALUE){
            return Result;
        }

        FittedValues[i] = FittedValue;
        Residuals[i]    = GetAppliedPrice(Applied, open, high, low, close, CurrentShift) - FittedValue;

        Mean += GetAppliedPrice(Applied, open, high, low, close, CurrentShift);
    }

    Mean /= NPeriod;

    double SumSquaredResiduals = 0.0;
    double SumSquaredTotal     = 0.0;

    for(int i = 0; i < NPeriod; i++){
        SumSquaredResiduals += Residuals[i] * Residuals[i];

        double Value = GetAppliedPrice(Applied, open, high, low, close, Shift + i);
        double Diff = Value - Mean;

        SumSquaredTotal += Diff * Diff;
    }

    // R2
    if(SumSquaredTotal > 1e-12){
        Result.R2 = 1.0 - (SumSquaredResiduals / SumSquaredTotal);
    }
    else{
        Result.R2 = 0.0;
    }

    // Residuals
    Result.Residual = MathSqrt(SumSquaredResiduals / NPeriod);

    // SE
    Result.StandardError = MathSqrt(SumSquaredResiduals / (NPeriod - 1));

    Result.CurrentValue = FittedValues[0];
    Result.CurrentSlope = FittedValues[0] - FittedValues[1];

    // Forecast
    Result.Forecast = Result.CurrentValue + Result.CurrentSlope * ForecastP;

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

    for(int i = 0; i <= rates_total - (2 * NPeriod - 1); i++){
        NWResults Result = CalculateNWRegression(open, high, low, close, i);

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
    NWResults Result = CalculateNWRegression(open, high, low, close, 0);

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

    for(int i = 0; i <= rates_total - (2 * NPeriod - 1); i++){
        NWResults Result = CalculateNWRegression(open, high, low, close, i);

        double STDV = Result.Residual;

        double RegressionValue = Result.CurrentValue;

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

    NWResults Result = CalculateNWRegression(open, high, low, close, 0);

    string Values[];
    ArrayResize(Values, 6);

    Values[0] = DoubleToString(Result.CurrentSlope, 6);
    Values[1] = DoubleToString(Result.CurrentValue, _Digits);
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
    if(rates_total < (2 * NPeriod - 1)){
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