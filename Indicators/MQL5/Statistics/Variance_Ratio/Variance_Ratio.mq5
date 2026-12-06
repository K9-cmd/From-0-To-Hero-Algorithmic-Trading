//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays Variance Ratio"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double VRBuffer[];

// Calculation Buffers
double ReturnsBuffer[];
double MultiPeriodReturnsBuffer[];

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   1

#property indicator_label1  "Variance Ratio"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "General Settings"
input ENUM_APPLIED_PRICE    Applied      = PRICE_CLOSE; // Applied Price
input int                   NPeriod      = 20;          // N Period Window

input group                 "Variance Ratio Settings"
input int                   Q            = 2;           // Horizon (q)

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod <= 0){
        Print("Invalid N Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(Q <= 0){
        Print("Invalid Horizon settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(Q >= NPeriod){
        Print("Horizon must be smaller than N");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, VRBuffer, INDICATOR_DATA);

    ArraySetAsSeries(VRBuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    SetIndexBuffer(1, ReturnsBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(2, MultiPeriodReturnsBuffer, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(ReturnsBuffer, true);
    ArraySetAsSeries(MultiPeriodReturnsBuffer, true);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Returns
void CalculateReturns(
    const double &Open[],
    const double &High[],
    const double &Low[],
    const double &Close[],
    const int    RatesTotal
){
    ArrayInitialize(ReturnsBuffer, EMPTY_VALUE);

    for(int i = 0; i < RatesTotal - 1; i++){
        double CurrentPrice  = GetAppliedPrice(Applied, Open, High, Low, Close, i);
        double PreviousPrice = GetAppliedPrice(Applied, Open, High, Low, Close, i + 1);

        if(PreviousPrice == 0.0){
            continue;
        }

        ReturnsBuffer[i]  = ((CurrentPrice - PreviousPrice) / PreviousPrice) * 100.0;
    }
}

// Multi-Period Returns
void CalculateMPR(
    const double &Returns[],
    double       &OutputBuffer[],
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - Q - 1; i++){
        double CumulativeReturn = 1.0;
        bool   ValidWindow      = true;

        for(int j = 0; j < Q; j++){
            if(Returns[i + j] == EMPTY_VALUE){
                ValidWindow = false;
                break;
            }

            CumulativeReturn *= 1.0 + Returns[i + j] / 100.0;
        }

        if(!ValidWindow){
            continue;
        }

        OutputBuffer[i] = (CumulativeReturn - 1.0) * 100.0;
    }
}

// Variance Ratio
void CalculateVR(
    const double &Returns[],
    const double &MPReturns[],
    double       &OutputBuffer[],
    const int    Period,
    const int    Horizon,
    const int    rates_total
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - Period - 1; i++){
        double ReturnSum    = 0.0;
        double MPReturnsSum = 0.0;

        bool ValidWindow = true;

        int MultiPeriodCount = Period - Horizon + 1;

        for(int j = 0; j < Period; j++){
            if(Returns[i + j] == EMPTY_VALUE){
                ValidWindow = false;
                break;
            }

            ReturnSum += Returns[i + j];
        }

        if(!ValidWindow){
            continue;
        }

        for(int j = 0; j < MultiPeriodCount; j++){
            if(MPReturns[i+j] == EMPTY_VALUE){
                ValidWindow = false;
                break;
            }

            MPReturnsSum += MPReturns[i + j];
        }

        if(!ValidWindow){
            continue;
        }

        double ReturnMean      = ReturnSum / Period;
        double MultiPeriodMean = MPReturnsSum / MultiPeriodCount;

        double ReturnVariance = 0.0;
        double MPVariance     = 0.0;

        for(int j = 0; j < Period; j++){
            double Deviation = Returns[i+j] - ReturnMean;
            ReturnVariance += Deviation * Deviation;
        }

        ReturnVariance /= Period;

        for(int j = 0; j < MultiPeriodCount; j++){
            double Deviation = MPReturns[i + j] - MultiPeriodMean;
            MPVariance += Deviation * Deviation;
        }

        MPVariance /= MultiPeriodCount;

        if(ReturnVariance <= 0.0){
            continue;
        }

        OutputBuffer[i] = MPVariance / (Horizon * ReturnVariance);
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
    CalculateMPR(ReturnsBuffer, MultiPeriodReturnsBuffer, rates_total);
    CalculateVR(ReturnsBuffer, MultiPeriodReturnsBuffer, VRBuffer, NPeriod, Q, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}
