//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays relative vigor index"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

double RVIBuffer[];
double RVISignalBuffer[];

#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "Relative Vigor Index"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Relative Vigor Index: Signal Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "RVI Settings"
input int                   NPeriod  =       10;             // N Period

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod <= 0){
        Print("Invalid N Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, RVIBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, RVISignalBuffer, INDICATOR_DATA);

    ArraySetAsSeries(RVIBuffer, true);
    ArraySetAsSeries(RVISignalBuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    IndicatorSetString(INDICATOR_SHORTNAME, "iRVI");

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

    if(rates_total < NPeriod + 6){
        Print("Not enough data");
        return 0;
    }

    ArrayInitialize(RVISignalBuffer, EMPTY_VALUE);

    for(int i = 0; i < rates_total - NPeriod - 2; i++){
        double NSSum = 0.0;
        double DSSum = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double NumeratorSmoothed = ((close[i+j]-open[i+j]) + 2*(close[i+j+1]-open[i+j+1]) + 2*(close[i+j+2]-open[i+j+2]) + (close[i+j+3]-open[i+j+3])) / 6.0;
            double DenominatorSmoothed = ((high[i+j]-low[i+j]) + 2*(high[i+j+1]-low[i+j+1]) + 2*(high[i+j+2]-low[i+j+2]) + (high[i+j+3]-low[i+j+3])) / 6.0;

            NSSum += NumeratorSmoothed;
            DSSum += DenominatorSmoothed;
        }

        if(DSSum != 0.0){
            RVIBuffer[i] = NSSum / DSSum;
        }
        else{
            RVIBuffer[i] = EMPTY_VALUE;
        }
    }

    for(int i = 0; i < rates_total - NPeriod - 5; i++){
        if(RVIBuffer[i] == EMPTY_VALUE || RVIBuffer[i+1] == EMPTY_VALUE || RVIBuffer[i+2] == EMPTY_VALUE || RVIBuffer[i+3] == EMPTY_VALUE){
            RVISignalBuffer[i] = EMPTY_VALUE;
        }
        else{
            RVISignalBuffer[i] = (RVIBuffer[i] + 2*RVIBuffer[i+1] + 2*RVIBuffer[i+2] + RVIBuffer[i+3]) / 6.0;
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