//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Rolling Linear Regression with channels"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

double RollingLRMainLine[];
double RollingLRUpperLine[];
double RollingLRLowerLine[];

#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Rolling LR Middle Line"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Rolling LR Upper Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

#property indicator_label3  "Rolling LR Lower Line"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3   2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "Linear Regression Settings"
input int                   NPeriod  =       10;             // N Period
input double                STDV     =       1.0;            // STDV for channel
input ENUM_APPLIED_PRICE    Applied  =       PRICE_CLOSE;    // Applied price

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod < 3){
        Print("N Period must be at least 3");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(STDV <= 0.0){
        Print("STDV settings are invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    ArraySetAsSeries(RollingLRMainLine, true);
    ArraySetAsSeries(RollingLRUpperLine, true);
    ArraySetAsSeries(RollingLRLowerLine, true);

    SetIndexBuffer(0, RollingLRMainLine,  INDICATOR_DATA);
    SetIndexBuffer(1, RollingLRUpperLine, INDICATOR_DATA);
    SetIndexBuffer(2, RollingLRLowerLine, INDICATOR_DATA);

    IndicatorSetString(INDICATOR_SHORTNAME, "iRLR");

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
        return 0;
    }

    int limit = rates_total - NPeriod + 1;


    for(int i = 0; i < limit; i++){
        
        double SumX     = 0.0;
        double SumY     = 0.0;
        double SumXY    = 0.0;
        double SumX2    = 0.0;
        double RSS      = 0.0;
        
        double price = 0.0;

        for(int j = 0; j < NPeriod; j++){
            price = GetAppliedPrice(Applied, open, high, low, close, i+j);

            SumX    += j;
            SumY    += price;
            SumXY   += j * price;
            SumX2   += j * j;
        }
        
        double RegressionSlope = ((NPeriod * SumXY) - (SumX * SumY)) / ((NPeriod * SumX2) - MathPow(SumX, 2));
        double Intercept       = (SumY - (RegressionSlope * SumX)) / NPeriod;

        for(int j = 0; j < NPeriod; j++){
            price = GetAppliedPrice(Applied, open, high, low, close, i+j);

            double Predicted       = Intercept + (RegressionSlope * j);
            double Residual        = price - Predicted;
            RSS                   += MathPow(Residual, 2);
        }

        double StandardError       = MathSqrt(RSS / (NPeriod - 2));

        double MiddleRL        = Intercept + (RegressionSlope * (NPeriod - 1));
        double UpperRL         = MiddleRL  + (STDV * StandardError);
        double LowerRL         = MiddleRL  - (STDV * StandardError);

        RollingLRMainLine[i]    = MiddleRL;
        RollingLRUpperLine[i]   = UpperRL;
        RollingLRLowerLine[i]   = LowerRL;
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