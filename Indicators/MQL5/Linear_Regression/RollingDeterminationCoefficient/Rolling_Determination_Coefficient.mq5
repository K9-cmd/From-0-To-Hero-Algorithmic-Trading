//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Determination Coefficient (R2)"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double R2Buffer[];

#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots   1

#property indicator_label1  "Determination Coefficient (R2)"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_minimum 0
#property indicator_maximum 1

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "General Settings"
input ENUM_APPLIED_PRICE    Applied      = PRICE_CLOSE; // Applied Price
input int                   NPeriod      = 20;          // N Period

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod < 3){
        Print("N Period must be atleast 3");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, R2Buffer, INDICATOR_DATA);
    ArraySetAsSeries(R2Buffer, true);
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// R2
void CalculateR2(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    rates_total
){
    ArrayInitialize(R2Buffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - NPeriod; i++){
        double SumX = 0.0;
        double SumY = 0.0;
        double SumXY = 0.0;
        double SumX2 = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double X = NPeriod - 1 - j;
            double Y = GetAppliedPrice(Applied, open, high, low, close, i + j);

            SumX += X;
            SumY += Y;
            SumXY += X * Y;
            SumX2 += X * X;
        }

        double Denominator = NPeriod * SumX2 - SumX * SumX;

        if(Denominator == 0.0){
            continue;
        }

        double Slope = (NPeriod * SumXY - SumX * SumY) / Denominator;
        double Intercept = (SumY - Slope * SumX) / NPeriod;

        double MeanY = SumY / NPeriod;
        double SSRes = 0.0;
        double SSTot = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double X = NPeriod - 1 - j;
            double Y = GetAppliedPrice(Applied, open, high, low, close, i + j);
            double PredictedY = Intercept + Slope * X;

            SSRes += MathPow(Y - PredictedY, 2);
            SSTot += MathPow(Y - MeanY, 2);
        }
        if(SSTot == 0.0){
            continue;
        }

        // TODO: Protect against floating-point rounding, later down the road
        R2Buffer[i] = 1.0 - (SSRes / SSTot);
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

    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    CalculateR2(open, high, low, close, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}