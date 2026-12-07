//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Skewness"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double SkewnessBuffer[];

// Calculation Buffers
double ReturnsBuffer[];

#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   1

#property indicator_label1  "Skewness"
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
    if(NPeriod < 3){
        Print("N Period must be atleast 3");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, SkewnessBuffer, INDICATOR_DATA);
    ArraySetAsSeries(SkewnessBuffer, true);

    SetIndexBuffer(1, ReturnsBuffer, INDICATOR_CALCULATIONS);
    ArraySetAsSeries(ReturnsBuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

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

// Skewness
void CalculateSkewness(
    const int rates_total,
    const int period
){
    ArrayInitialize(SkewnessBuffer, EMPTY_VALUE);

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
        double TM = 0.0;

        for(int j = 0; j < period; j++){
            double Difference = ReturnsBuffer[i + j] - Mean;

            SM += MathPow(Difference, 2);
            TM += MathPow(Difference, 3);
        }

        SM /= period;
        TM /= period;

        if(SM <= 0.0){
            continue;
        }

        SkewnessBuffer[i] = TM / MathPow(SM, 1.5);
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
    CalculateSkewness(rates_total, NPeriod);


    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}
