//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays autocorrelation"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double ACCBuffer[];

// Calculation Buffers
double ReturnsBuffer[];

#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   1

#property indicator_label1  "Autocorrelation"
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
input int                   NPeriod      = 20;          // N Period Window

input group                 "Autocorrelation Settings"
input int                   Lag          = 1;           // Lag

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod <= 0){
        Print("Invalid N Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(Lag <= 0){
        Print("Invalid Lag settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(NPeriod <= Lag){
        Print("N Period must be greater than lag");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, ACCBuffer, INDICATOR_DATA);
    ArraySetAsSeries(ACCBuffer, true);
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
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    for(int i = 0; i < rates_total - 1; i++){
        double CurrentPrice  = GetAppliedPrice(Applied, open, high, low, close, i);
        double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, i + 1);

        if(PreviousPrice == 0.0){
            continue;
        }

        OutputBuffer[i] = ((CurrentPrice - PreviousPrice) / PreviousPrice) * 100.0;
    }
}

void CalculateAC(
    const double &Returns[],
    double       &OutputBuffer[],
    const int    Period,
    const int    lag,
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - Period - 1; i++){
        double Sum = 0.0;
        bool   ValidWindow = true;

        // Mean
        for(int j = i; j < i + Period; j++){
            if(Returns[j] == EMPTY_VALUE){
                ValidWindow = false;
                break;
            }

            Sum += Returns[j];
        }

        if(!ValidWindow){
            continue;
        }

        double Mean = Sum / Period;

        double Numerator = 0.0;
        double Denominator = 0.0;

        for(int j = i; j < i + Period - lag; j++){
            double CurrentDeviation = Returns[j] - Mean;
            double LaggedDeviation = Returns[j + lag] - Mean;

            Numerator += CurrentDeviation * LaggedDeviation;
        }

        for(int j = i; j < i + Period; j++){
            double Deviation = Returns[j] - Mean;

            Denominator += Deviation * Deviation;
        }

        if(Denominator <= 0.0){
            continue;
        }

        OutputBuffer[i] = Numerator / Denominator;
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

    ArrayInitialize(ACCBuffer, EMPTY_VALUE);

    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    CalculateReturns(open, high, low, close, ReturnsBuffer, rates_total);
    CalculateAC(ReturnsBuffer, ACCBuffer, NPeriod, Lag, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}