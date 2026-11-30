//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Z-Score"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double ZScoreBuffer[];

// Calculation Buffers
double MeanBuffer[];
double STDVBuffer[];

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   1

#property indicator_label1  "Z-Score"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "Z-Score Settings"
input ENUM_APPLIED_PRICE    Applied     = PRICE_CLOSE; // Applied Price
input int                   ZPeriod     = 20;          // Z-Score Period


//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(ZPeriod <= 0){
        Print("Invalid Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, ZScoreBuffer, INDICATOR_DATA);

    SetIndexBuffer(1, MeanBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(2, STDVBuffer, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(ZScoreBuffer, true);

    ArraySetAsSeries(MeanBuffer, true);
    ArraySetAsSeries(STDVBuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    IndicatorSetInteger(INDICATOR_LEVELS, 3);

    IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 0.0);
    IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, 2.0);
    IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, -2.0);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Mean
void CalculateMean(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    if(rates_total < ZPeriod){
        return;
    }

    for(int i = rates_total - ZPeriod; i >= 0; i--){
        double Sum = 0.0;

        for(int j = i; j < i + ZPeriod; j++){
            Sum += GetAppliedPrice(Applied, open, high, low, close, j);
        }

        OutputBuffer[i] = Sum / ZPeriod;
    }
}

// STDV
void CalculateSTDV(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const double &MeanSourceBuffer[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    if(rates_total < ZPeriod){
        return;
    }

    for(int i = rates_total - ZPeriod; i >= 0; i--){
        if(MeanSourceBuffer[i] == EMPTY_VALUE){
            continue;
        }

        double SumSquaredDiff = 0.0;

        for(int j = i; j < i + ZPeriod; j++){
            double Price = GetAppliedPrice(Applied, open, high, low, close, j);
            double Diff  = Price - MeanSourceBuffer[i];

            SumSquaredDiff += Diff * Diff;
        }

        OutputBuffer[i] = MathSqrt(SumSquaredDiff / ZPeriod);
    }
}

// Z-Score
void CalculateZScore(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const double &MeanSourceBuffer[],
    const double &STDVSourceBuffer[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    for(int i = rates_total - ZPeriod; i >= 0; i--){
        if(MeanSourceBuffer[i] == EMPTY_VALUE || STDVSourceBuffer[i] == EMPTY_VALUE || STDVSourceBuffer[i] == 0.0){
            continue;
        }

        double Price = GetAppliedPrice(Applied, open, high, low, close, i);

        OutputBuffer[i] = (Price - MeanSourceBuffer[i]) / STDVSourceBuffer[i];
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
    if(rates_total < ZPeriod){
        Print("Not enough data");
        return 0;
    }

    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    CalculateMean(open, high, low, close, MeanBuffer, rates_total);
    CalculateSTDV(open, high, low, close, MeanBuffer, STDVBuffer, rates_total);
    CalculateZScore(open, high, low, close, MeanBuffer, STDVBuffer, ZScoreBuffer, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}
