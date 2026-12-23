//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Kauffman's Efficiency ratio"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double ERBuffer[];

// Calculation Buffers
double NetChangeBuffer[];
double TotalMovementBuffer[];

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   1

#property indicator_label1  "Kauffman's Efficiency Ratio"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "Efficiency Ratio Settings"
input ENUM_APPLIED_PRICE    Applied     = PRICE_CLOSE; // Applied Price
input int                   ERPeriod    = 20;          // ER Period


//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(ERPeriod <= 0){
        Print("ER Period is invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, ERBuffer, INDICATOR_DATA);

    SetIndexBuffer(1, NetChangeBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(2, TotalMovementBuffer, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(ERBuffer, true);

    ArraySetAsSeries(NetChangeBuffer, true);
    ArraySetAsSeries(TotalMovementBuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// NetChange
void CalculateNetChange(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    if(rates_total <= ERPeriod){
        return;
    }

    for(int i = rates_total - ERPeriod - 1; i >= 0; i--){
        double CurrentPrice  = GetAppliedPrice(Applied, open, high, low, close, i);
        double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, i + ERPeriod);

        OutputBuffer[i] = MathAbs(CurrentPrice - PreviousPrice);
    }
}

// Total Movement
void CalculateTotalMovement(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    if(rates_total <= ERPeriod){
        return;
    }

    for(int i = rates_total - ERPeriod - 1; i >= 0; i--){
        double Sum = 0.0;

        for(int j = i; j < i + ERPeriod; j++){
            double CurrentPrice  = GetAppliedPrice(Applied, open, high, low, close, j);
            double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, j + 1);

            Sum += MathAbs(CurrentPrice - PreviousPrice);
        }

        OutputBuffer[i] = Sum;
    }
}

// ER
void CalculateER(
    const double &NCBuffer[],
    const double &TMBuffer[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    if(rates_total <= ERPeriod){
        return;
    }

    for(int i = rates_total - ERPeriod - 1; i >= 0; i--){
        if(NCBuffer[i] == EMPTY_VALUE || TMBuffer[i] == EMPTY_VALUE || TMBuffer[i] <= 0.0){
            continue;
        }

        if(!MathIsValidNumber(NCBuffer[i]) || !MathIsValidNumber(TMBuffer[i])){
            continue;
        }

        double ER = NCBuffer[i] / TMBuffer[i];

        if(!MathIsValidNumber(ER)){
            continue;
        }

        OutputBuffer[i] = MathMax(0.0, MathMin(1.0, ER));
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
    if(rates_total <= ERPeriod){
        Print("Not enough data");
        return 0;
    }

    SetArraysAsSeries(open, high, low, close, time);

    CalculateNetChange(open, high, low, close, NetChangeBuffer, rates_total);
    CalculateTotalMovement(open, high, low, close, TotalMovementBuffer, rates_total);
    CalculateER(NetChangeBuffer, TotalMovementBuffer, ERBuffer, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}