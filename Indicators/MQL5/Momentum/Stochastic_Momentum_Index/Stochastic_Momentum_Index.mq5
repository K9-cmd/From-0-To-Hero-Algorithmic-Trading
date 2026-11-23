//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays stochastic momentum index"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double SMIBuffer[];
double SMISignalBuffer[];

// Indicator Calculation Buffers
double DistanceBuffer[];
double HalfRangeBuffer[];

// Smoothing Stages BUffers
double DistanceEMABuffer[];
double HalfRangeEMABuffer[];

double DistanceDoubleEMABuffer[];
double HalfRangeDoubleEMABuffer[];

#property indicator_separate_window
#property indicator_buffers 8
#property indicator_plots   2

#property indicator_label1  "Stochastic Momentum Index"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Stochastic Momentum Index: Signal Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "SMI Settings"
input int                   NPeriod  =       10;             // N Period
input int                   NSignalP =       3;              // N Period for Signal line

input group                 "Smoothing Settings"
input int                   FirstSM  =       3;              // Fisrt Smoothing (Default: 3)
input int                   SecondSM =       3;              // Second Smoothing (Default: 3)

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function
int OnInit(void){
    if(NPeriod <= 0 || FirstSM <= 0 || SecondSM <= 0 || NSignalP <= 0){
        Print("Invalid SMI settings, recheck values inputed");
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, SMIBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, SMISignalBuffer, INDICATOR_DATA);

    SetIndexBuffer(2, DistanceBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(3, HalfRangeBuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(4, DistanceEMABuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(5, HalfRangeEMABuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(6, DistanceDoubleEMABuffer, INDICATOR_CALCULATIONS);
    SetIndexBuffer(7, HalfRangeDoubleEMABuffer, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(SMIBuffer, true);
    ArraySetAsSeries(SMISignalBuffer, true);

    ArraySetAsSeries(DistanceBuffer, true);
    ArraySetAsSeries(HalfRangeBuffer, true);
    ArraySetAsSeries(DistanceEMABuffer, true);
    ArraySetAsSeries(HalfRangeEMABuffer, true);
    ArraySetAsSeries(DistanceDoubleEMABuffer, true);
    ArraySetAsSeries(HalfRangeDoubleEMABuffer, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    IndicatorSetString(INDICATOR_SHORTNAME, "iSMI");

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

    if(rates_total < NPeriod + NSignalP + FirstSM + SecondSM){
        Print("Not enough data");
        return 0;
    }

    int OldestValidIndex = rates_total - NPeriod;

    double Alpha = 2.0 / (FirstSM + 1.0);  

    for(int i = 0; i <= rates_total - NPeriod; i++){
        double HighestHigh  = high[i];
        double LowestLow    = low[i];

        for(int j = 1; j < NPeriod; j++){
            HighestHigh = MathMax(HighestHigh, high[i+j]);
            LowestLow   = MathMin(LowestLow, low[i+j]);
        }

        double Midpoint  = (HighestHigh + LowestLow) / 2.0;
        double Distance  = close[i] - Midpoint;
        double HalfRange = (HighestHigh - LowestLow) / 2.0;

        DistanceBuffer[i]  = Distance;
        HalfRangeBuffer[i] = HalfRange;
  
    }
    
    double DistanceSum = 0.0;
    for(int j = 0; j < FirstSM; j++){
        DistanceSum += DistanceBuffer[OldestValidIndex - j];
    }

    double InitialDistanceEMA = DistanceSum / FirstSM;
    DistanceEMABuffer[OldestValidIndex - FirstSM + 1] = InitialDistanceEMA;


    double HalfRangeSum = 0.0;
    for(int j = 0; j < FirstSM; j++){
        HalfRangeSum += HalfRangeBuffer[OldestValidIndex - j];
    }

    double InitialHalfRangeEMA = HalfRangeSum / FirstSM;
    HalfRangeEMABuffer[OldestValidIndex - FirstSM + 1] = InitialHalfRangeEMA;

    // Smoothing Stage 1
    for(int i = OldestValidIndex - FirstSM; i >= 0; i--){
        DistanceEMABuffer[i]  = (Alpha * DistanceBuffer[i]) + ((1.0 - Alpha) * DistanceEMABuffer[i + 1]);
    }

    for(int i = OldestValidIndex - FirstSM; i >= 0; i--){
        HalfRangeEMABuffer[i] = (Alpha * HalfRangeBuffer[i]) + ((1.0 - Alpha) * HalfRangeEMABuffer[i + 1]);
    }

    // Smoothing Stage 2
    double AlphaStage2        = 2.0 / (SecondSM + 1.0);
    double DistanceDoubleSum  = 0.0;
    double HalfRangeDoubleSum = 0.0;

    for(int j = 0; j < SecondSM; j++){
        DistanceDoubleSum += DistanceEMABuffer[OldestValidIndex - FirstSM + 1 - j];
    }

    double InitialDistanceDoubleEMA = DistanceDoubleSum / SecondSM;
    DistanceDoubleEMABuffer[OldestValidIndex - FirstSM - SecondSM + 2] = InitialDistanceDoubleEMA;

    for(int i = OldestValidIndex - FirstSM - SecondSM + 1; i >= 0; i--){
        DistanceDoubleEMABuffer[i] = (AlphaStage2 * DistanceEMABuffer[i]) + ((1.0 - AlphaStage2) * DistanceDoubleEMABuffer[i + 1]);
    }

    for(int j = 0; j < SecondSM; j++){
        HalfRangeDoubleSum += HalfRangeEMABuffer[OldestValidIndex - FirstSM + 1 - j];
    }

    double InitialHalfRangeDoubleEMA = HalfRangeDoubleSum / SecondSM;
    HalfRangeDoubleEMABuffer[OldestValidIndex - FirstSM - SecondSM + 2] = InitialHalfRangeDoubleEMA;
    
    
    for(int i = OldestValidIndex - FirstSM - SecondSM + 1; i >= 0; i--){
        HalfRangeDoubleEMABuffer[i] = (AlphaStage2 * HalfRangeEMABuffer[i]) + ((1.0 - AlphaStage2) * HalfRangeDoubleEMABuffer[i + 1]);
    }

    // SMI Main
    for(int i = OldestValidIndex - FirstSM - SecondSM + 2; i >= 0; i--){
        if(HalfRangeDoubleEMABuffer[i] != 0.0){
            SMIBuffer[i] = 100 * (DistanceDoubleEMABuffer[i] / HalfRangeDoubleEMABuffer[i]);
        }
        else{
            SMIBuffer[i] = EMPTY_VALUE;
        }
    }

    // SMI Signal
    double SignalAlpha = 2.0 / (NSignalP + 1.0);
    double SignalSum   = 0.0;
    
    int OldestSMIIndex   = OldestValidIndex - FirstSM - SecondSM + 2;
    int SignalSeedIndex  = OldestSMIIndex - NSignalP + 1;
    
    bool ValidSignalSeed = true;

    for(int j = 0; j < NSignalP; j++){
        if(SMIBuffer[OldestSMIIndex - j] == EMPTY_VALUE){
            ValidSignalSeed = false;
            break;
        }

        SignalSum += SMIBuffer[OldestSMIIndex - j];
    }

    if(ValidSignalSeed){
        SMISignalBuffer[SignalSeedIndex] = SignalSum / NSignalP;
    }
    else{
        SMISignalBuffer[SignalSeedIndex] = EMPTY_VALUE;
    }

    for(int i = SignalSeedIndex - 1; i >= 0; i--){
        if(SMIBuffer[i] != EMPTY_VALUE && SMISignalBuffer[i + 1] != EMPTY_VALUE){
            SMISignalBuffer[i] = (SignalAlpha * SMIBuffer[i]) + ((1.0 - SignalAlpha) * SMISignalBuffer[i + 1]);
        }
        else{
            SMISignalBuffer[i] = EMPTY_VALUE;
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