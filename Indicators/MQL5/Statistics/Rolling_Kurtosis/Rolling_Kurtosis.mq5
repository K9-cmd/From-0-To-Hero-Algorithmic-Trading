//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Kurtosis"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double KurtosisBuffer[];

// Calculation Buffers
double ReturnsBuffer[];

#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   1

#property indicator_label1  "Kurtosis"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_level1  0.0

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
    if(NPeriod < 4){
        Print("N Period must be at least 4");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, KurtosisBuffer, INDICATOR_DATA);
    ArraySetAsSeries(KurtosisBuffer, true);
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    SetIndexBuffer(1, ReturnsBuffer, INDICATOR_CALCULATIONS);
    ArraySetAsSeries(ReturnsBuffer, true);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Returns
void CalculateReturns(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    rates_total
){
    ArrayInitialize(ReturnsBuffer, EMPTY_VALUE);

    for(int i = 0; i < rates_total - 1; i++){
        double CurrentPrice  = GetAppliedPrice(Applied, open, high, low, close, i);
        double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, i + 1);

        if(PreviousPrice == 0.0){
            continue;
        }

        ReturnsBuffer[i] = ((CurrentPrice - PreviousPrice) / PreviousPrice) * 100.0;
    }
}

// Kurtosis
void CalculateKurtosis(
    const int rates_total,
    const int period
){
    ArrayInitialize(KurtosisBuffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - period - 1; i++){
        double SumReturns = 0.0;

        for(int j = 0; j < period; j++){
            double Return = ReturnsBuffer[i + j];

            if(Return == EMPTY_VALUE){
                SumReturns = EMPTY_VALUE;
                break;
            }

            SumReturns += Return;
        }

        if(SumReturns == EMPTY_VALUE){
            continue;
        }

        double Mean = SumReturns / period;

        double SM = 0.0;
        double FM = 0.0;

        for(int j = 0; j < period; j++){
            double Difference = ReturnsBuffer[i + j] - Mean;

            SM += MathPow(Difference, 2);
            FM += MathPow(Difference, 4);
        }

        SM /= period;
        FM /= period;

        if(SM <= 0.0){
            continue;
        }

        KurtosisBuffer[i] = (FM / MathPow(SM, 2)) - 3.0;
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
    if(rates_total < NPeriod + 1){
        Print("Not enough data");
        return 0;
    }

    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    CalculateReturns(open, high, low, close, rates_total);
    CalculateKurtosis(rates_total, NPeriod);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}