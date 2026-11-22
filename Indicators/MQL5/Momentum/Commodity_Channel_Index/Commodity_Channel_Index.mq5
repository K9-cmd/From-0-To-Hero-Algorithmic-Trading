//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays commodity channel index"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

double CCIBuffer[];


#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots   1

#property indicator_label1  "Commodity Channel Index"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "CCI Settings"
input int                   NPeriod  =       20;             // N Period

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod <= 0){
        Print("Invalid N Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, CCIBuffer, INDICATOR_DATA);

    ArraySetAsSeries(CCIBuffer, true);
    
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    
    IndicatorSetString(INDICATOR_SHORTNAME, "iCCI");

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

    if(rates_total < NPeriod){
        Print("Not enough data");
        return 0;
    }

    for(int i = 0; i <= rates_total - NPeriod; i++){
        double TypicalPrice = (high[i] + low[i] + close[i]) / 3.0;

        double TypicalPriceSum = 0.0;
        for(int j = 0; j < NPeriod; j++){
            TypicalPriceSum += (high[i+j] + low[i+j] + close[i+j]) / 3.0;
        }

        double TypicalPriceSumAverage = TypicalPriceSum / NPeriod;

        double MeanDeviationSum = 0.0;
        for(int j = 0; j < NPeriod; j++){
            MeanDeviationSum += MathAbs(((high[i+j] + low[i+j] + close[i+j]) / 3.0) - TypicalPriceSumAverage);
        }

        double MeanDeviation = MeanDeviationSum / NPeriod;

        if(MeanDeviation != 0.0){
            CCIBuffer[i] = (TypicalPrice - TypicalPriceSumAverage) / (0.015 * MeanDeviation);
        }
        else{
            CCIBuffer[i] = EMPTY_VALUE;
        }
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