//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Know Sure Thing momentum oscilator"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double KSTBuffer[];
double KSTSignalBuffer[];

// Calculation Buffers
double ROCBufferOne[];
double ROCBufferTwo[];
double ROCBufferThree[];
double ROCBufferFour[];

double ROCSmoothedBufferOne[];
double ROCSmoothedBufferTwo[];
double ROCSmoothedBufferThree[];
double ROCSmoothedBufferFour[];

#property indicator_separate_window
#property indicator_buffers 10
#property indicator_plots   2

#property indicator_label1  "Know Sure Thing"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Know Sure Thing: Signal Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "KST Settings"
input int                   KSTSignalPeriod = 9;            // KST Signal Period
input ENUM_APPLIED_PRICE    Applied         = PRICE_CLOSE;  // Applied Price

input group                 "KST ROC Settings"
input int                   ROCPeriodOne    = 10;           // ROC Period 1
input int                   ROCPeriodTwo    = 15;           // ROC Period 2
input int                   ROCPeriodThree  = 20;           // ROC Period 3
input int                   ROCPeriodFour   = 30;           // ROC Period 4 (KST Period, Default: 30)

input group                 "KST Smoothing Settings"
input int                   SMAPeriodOne    = 10;           // SMA Period 1
input int                   SMAPeriodTwo    = 10;           // SMA Period 2
input int                   SMAPeriodThree  = 10;           // SMA Period 3
input int                   SMAPeriodFour   = 15;           // SMA Period 4

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(KSTSignalPeriod <= 0){
        Print("KST Settings are invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(ROCPeriodOne <= 0 || ROCPeriodTwo <= 0 || ROCPeriodThree <= 0 || ROCPeriodFour <= 0){
        Print("KST ROC Settings are invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(SMAPeriodOne <= 0 || SMAPeriodTwo <= 0 || SMAPeriodThree <= 0 || SMAPeriodFour <= 0){
        Print("KST Smoothing Settings are invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, KSTBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, KSTSignalBuffer, INDICATOR_DATA);

    SetIndexBuffer(2, ROCBufferOne, INDICATOR_CALCULATIONS);
    SetIndexBuffer(3, ROCBufferTwo, INDICATOR_CALCULATIONS);
    SetIndexBuffer(4, ROCBufferThree, INDICATOR_CALCULATIONS);
    SetIndexBuffer(5, ROCBufferFour, INDICATOR_CALCULATIONS);

    SetIndexBuffer(6, ROCSmoothedBufferOne, INDICATOR_CALCULATIONS);
    SetIndexBuffer(7, ROCSmoothedBufferTwo, INDICATOR_CALCULATIONS);
    SetIndexBuffer(8, ROCSmoothedBufferThree, INDICATOR_CALCULATIONS);
    SetIndexBuffer(9, ROCSmoothedBufferFour, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(KSTBuffer, true);
    ArraySetAsSeries(KSTSignalBuffer, true);

    ArraySetAsSeries(ROCBufferOne, true);
    ArraySetAsSeries(ROCBufferTwo, true);
    ArraySetAsSeries(ROCBufferThree, true);
    ArraySetAsSeries(ROCBufferFour, true);

    ArraySetAsSeries(ROCSmoothedBufferOne, true);
    ArraySetAsSeries(ROCSmoothedBufferTwo, true);
    ArraySetAsSeries(ROCSmoothedBufferThree, true);
    ArraySetAsSeries(ROCSmoothedBufferFour, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// ROC Calculation
void CalculateROC(
    double          &ROCBuffer[],
    const int       ROCPeriod,
    const int       rates_total,
    const double    &open[],
    const double    &high[],
    const double    &low[],
    const double    &close[]
){
    ArrayInitialize(ROCBuffer, EMPTY_VALUE);

    for(int i = rates_total - ROCPeriod - 1; i >= 0; i--){
        double CurrentPrice  = GetAppliedPrice(Applied, open, high, low, close, i);
        double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, i + ROCPeriod);

        if(PreviousPrice != 0.0){
            ROCBuffer[i] = ((CurrentPrice - PreviousPrice) / PreviousPrice) * 100.0;
        }
        else{
            ROCBuffer[i] = EMPTY_VALUE;
        }
    }
}

// SMA Calculation
void CalculateSMA(
    const double &SourceBuffer[],
    double       &SMABuffer[],
    const int    SMAPeriod,
    const int    rates_total
){
    ArrayInitialize(SMABuffer, EMPTY_VALUE);

    for(int i = rates_total - SMAPeriod; i >= 0; i--){
        double Sum   = 0.0;
        bool   Valid = true;

        for(int j = 0; j < SMAPeriod; j++){
            if(SourceBuffer[i+j] == EMPTY_VALUE){
                Valid = false;
                break;
            }

            Sum += SourceBuffer[i + j];
        }

        if(Valid){
            SMABuffer[i] = Sum / SMAPeriod;
        }
        else{
            SMABuffer[i] = EMPTY_VALUE;
        }
    }
}

// KST Calculation
void CalculateKST(
    const double &ROCOne[],
    const double &ROCTwo[],
    const double &ROCThree[],
    const double &ROCFour[],
    double       &OutputKSTValues[],
    const int    rates_total
){
    for(int i = rates_total - 1; i >= 0; i--){
        if(ROCOne[i] == EMPTY_VALUE || ROCTwo[i] == EMPTY_VALUE || ROCThree[i] == EMPTY_VALUE || ROCFour[i] == EMPTY_VALUE){
            OutputKSTValues[i] = EMPTY_VALUE;
            continue;
        }

        OutputKSTValues[i] = ROCOne[i] + (2.0 * ROCTwo[i]) + (3.0 * ROCThree[i]) + (4.0 * ROCFour[i]);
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

    int MaxLookback = ROCPeriodOne + SMAPeriodOne;

    if(ROCPeriodTwo + SMAPeriodTwo > MaxLookback){
        MaxLookback = ROCPeriodTwo + SMAPeriodTwo;
    }

    if(ROCPeriodThree + SMAPeriodThree > MaxLookback){
        MaxLookback = ROCPeriodThree + SMAPeriodThree;
    }

    if(ROCPeriodFour + SMAPeriodFour > MaxLookback){
        MaxLookback = ROCPeriodFour + SMAPeriodFour;
    }

    int RequiredBars = MaxLookback + KSTSignalPeriod - 1;

    if(rates_total < RequiredBars){
        Print("Not enough data");
        return 0;
    }

    CalculateROC(ROCBufferOne, ROCPeriodOne, rates_total, open, high, low, close);
    CalculateROC(ROCBufferTwo, ROCPeriodTwo, rates_total, open, high, low, close);
    CalculateROC(ROCBufferThree, ROCPeriodThree, rates_total, open, high, low, close);
    CalculateROC(ROCBufferFour, ROCPeriodFour, rates_total, open, high, low, close);

    // Smoothing
    CalculateSMA(ROCBufferOne, ROCSmoothedBufferOne, SMAPeriodOne, rates_total);
    CalculateSMA(ROCBufferTwo, ROCSmoothedBufferTwo, SMAPeriodTwo, rates_total);
    CalculateSMA(ROCBufferThree, ROCSmoothedBufferThree, SMAPeriodThree, rates_total);
    CalculateSMA(ROCBufferFour, ROCSmoothedBufferFour, SMAPeriodFour, rates_total);

    // KST + Signal
    CalculateKST(ROCSmoothedBufferOne, ROCSmoothedBufferTwo, ROCSmoothedBufferThree, ROCSmoothedBufferFour, KSTBuffer, rates_total);

    CalculateSMA(KSTBuffer, KSTSignalBuffer, KSTSignalPeriod, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}