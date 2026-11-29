//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Percentage Price Oscillator"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double PPOBuffer[];
double PPOSignalBuffer[];
double PPOHistogramBuffer[];

// Calculation Buffers
double EMAFastBuffer[];
double EMASlowBuffer[];
double AppliedPriceBuffer[];

#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   3

#property indicator_label1  "PPO"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "PPO: Signal Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

#property indicator_label3  "PPO: Histogram"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrGreen
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "PPO Settings"
input int                   SignalPeriod    = 9;            // PPO Signal Period
input ENUM_APPLIED_PRICE    Applied         = PRICE_CLOSE;  // Applied Price

input group                 "EMA Settings"
input int                   EMASlow         = 26;           // Slow EMA Period
input int                   EMAFast         = 12;           // Fast EMA Period

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(SignalPeriod <= 0){
        Print("Signal period is invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(EMASlow <= 0 || EMAFast <= 0 || EMAFast >= EMASlow){
        Print("EMA Settings are invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, PPOBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, PPOSignalBuffer, INDICATOR_DATA);
    SetIndexBuffer(2, PPOHistogramBuffer, INDICATOR_DATA);

    SetIndexBuffer(3, EMAFastBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(4, EMASlowBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(5, AppliedPriceBuffer, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(PPOBuffer, true);
    ArraySetAsSeries(PPOSignalBuffer, true);
    ArraySetAsSeries(PPOHistogramBuffer, true);

    ArraySetAsSeries(EMAFastBuffer, true);
    ArraySetAsSeries(EMASlowBuffer, true);
    ArraySetAsSeries(AppliedPriceBuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Applied Price
void CalculateAppliedPrice(
    double       &PriceBuffer[],
    const int    rates_total,
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[]
){
    for(int i = rates_total - 1; i >= 0; i--){
        PriceBuffer[i] = GetAppliedPrice(Applied, open, high, low, close, i);
    }
}

// EMA Calculation
void CalculateEMA(
    const double &SourceBuffer[],
    double       &EMABuffer[],
    const int    EMAPeriod,
    const int    rates_total
){
    double Alpha = 2.0 / (EMAPeriod + 1.0);

    ArrayInitialize(EMABuffer, EMPTY_VALUE);

    if(rates_total < EMAPeriod){
        return;
    }

    int OldestIndex = rates_total - 1;
    int StartIndex  = -1;

    for(int i = OldestIndex; i >= 0; i--){
        if(SourceBuffer[i] != EMPTY_VALUE){
            StartIndex = i;
            break;
        }
    }

    if(StartIndex < EMAPeriod - 1){
        return;
    }

    // SMA
    double Sum = 0.0;

    for(int i = StartIndex; i > StartIndex - EMAPeriod; i--){
        if(SourceBuffer[i] == EMPTY_VALUE){
            return;
        }

        Sum += SourceBuffer[i];
    }

    int InitialEMAIndex = StartIndex - EMAPeriod + 1;
    EMABuffer[InitialEMAIndex] = Sum / EMAPeriod;

    // EMA
    for(int i = InitialEMAIndex - 1; i >= 0; i--){
        if(SourceBuffer[i] == EMPTY_VALUE){
            EMABuffer[i] = EMPTY_VALUE;
            continue;
        }

        EMABuffer[i] = (SourceBuffer[i] * Alpha) + (EMABuffer[i + 1] * (1.0 - Alpha));
    }
}

// PPO Calculation
void CalculatePPO(
    const double &FastBuffer[],
    const double &SlowBuffer[],
    double       &PPO_Output[],
    const int    rates_total
){
    ArrayInitialize(PPO_Output, EMPTY_VALUE);

    for(int i = rates_total - 1; i >= 0; i--){
        if(SlowBuffer[i] == EMPTY_VALUE || SlowBuffer[i] == 0.0 || FastBuffer[i] == EMPTY_VALUE){
            PPO_Output[i] = EMPTY_VALUE;
            continue;
        }

        PPO_Output[i] = ((FastBuffer[i] - SlowBuffer[i]) / SlowBuffer[i]) * 100.0;
    }
}

void CalculateHistogram(
    const double &PPOSource[],
    const double &SignalSource[],
    double       &HistogramOutput[],
    const int    rates_total
){
    ArrayInitialize(HistogramOutput, EMPTY_VALUE);

    for(int i = rates_total - 1; i >= 0; i--){
        if(PPOSource[i] == EMPTY_VALUE || SignalSource[i] == EMPTY_VALUE){
            HistogramOutput[i] = EMPTY_VALUE;
            continue;
        }

        HistogramOutput[i] = PPOSource[i] - SignalSource[i];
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
    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    CalculateAppliedPrice(AppliedPriceBuffer, rates_total, open, high, low, close);

    CalculateEMA(AppliedPriceBuffer, EMAFastBuffer, EMAFast, rates_total);
    CalculateEMA(AppliedPriceBuffer, EMASlowBuffer, EMASlow, rates_total);

    // PPO + PPO Signal + Histogram
    CalculatePPO(EMAFastBuffer, EMASlowBuffer, PPOBuffer, rates_total);
    CalculateEMA(PPOBuffer, PPOSignalBuffer, SignalPeriod, rates_total);
    CalculateHistogram(PPOBuffer, PPOSignalBuffer, PPOHistogramBuffer, rates_total);
    
    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}