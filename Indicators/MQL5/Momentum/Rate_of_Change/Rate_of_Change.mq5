//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Rate of Change momentum indicator"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

double ROCBuffer[];

#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots   1

#property indicator_label1  "Rate of Change"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "ROC Settings"
input int                   NPeriod  =       10;             // N Period
input ENUM_APPLIED_PRICE    Applied  =       PRICE_CLOSE;    // Applied price

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod <= 0){
        Print("Invalid N Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, ROCBuffer, INDICATOR_DATA);

    ArraySetAsSeries(ROCBuffer, true);
    
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    IndicatorSetString(INDICATOR_SHORTNAME, "iROC");

    return INIT_SUCCEEDED;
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
    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    if(rates_total <= NPeriod){
        Print("Not enough data");
        return 0;
    }

    for(int i = 0; i < rates_total - NPeriod; i++){
        double CurrentPrice  = GetAppliedPrice(Applied, open, high, low, close, i);
        double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, i + NPeriod);

        if(PreviousPrice == 0.0 || CurrentPrice == 0.0){
            ROCBuffer[i] = EMPTY_VALUE;
            continue;
        }

        ROCBuffer[i] = ((CurrentPrice - PreviousPrice) / PreviousPrice) * 100.0;
    }

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}
