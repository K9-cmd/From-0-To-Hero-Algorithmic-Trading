//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays rolling correlation between 2 forex pairs"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double CorrelationBuffer[];

// Indicator Calculations
double SecondPairPrice[];
MqlRates SecondPairRates[];

double FirstPairReturns[];
double SecondPairReturns[];

#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   1

#property indicator_label1  "Correlation"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_minimum -1.0
#property indicator_maximum 1.0
#property indicator_level1  0.0

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "General Settings"
input ENUM_APPLIED_PRICE    Applied      = PRICE_CLOSE; // Applied Price
input int                   NPeriod      = 20;          // N Period Window

input group                 "Correlation Settings"
input string                SecondSymbol = "GBPUSD";    // Symbol to compare

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Second Symbol
bool GetSecondSymbolData(const int RatesCount){
    ArraySetAsSeries(SecondPairRates, true);

    int CopiedRates = CopyRates(SecondSymbol, _Period, 0, RatesCount, SecondPairRates);

    if(CopiedRates <= 0){
        Print("Failed to copy second symbol rates: ", SecondSymbol);
        return false;
    }

    return true;
}

// Sync price data
bool SynchronizePriceData(
    const datetime &ChartTime[],
    const int      RatesTotal
){
    int SecondRatesTotal = ArraySize(SecondPairRates);

    if(SecondRatesTotal <= 0){
        Print("No second symbol data available");
        return false;
    }

    ArraySetAsSeries(SecondPairPrice, true);
    ArrayInitialize(SecondPairPrice, EMPTY_VALUE);

    int SecondIndex = 0;

    for(int i = 0; i < RatesTotal; i++){
        while(SecondIndex < SecondRatesTotal && SecondPairRates[SecondIndex].time > ChartTime[i]){
            SecondIndex++;
        }

        if(SecondIndex >= SecondRatesTotal){
            break;
        }

        if(SecondPairRates[SecondIndex].time == ChartTime[i]){
            double OpenPrice[1]  = {SecondPairRates[SecondIndex].open};
            double HighPrice[1]  = {SecondPairRates[SecondIndex].high};
            double LowPrice[1]   = {SecondPairRates[SecondIndex].low};
            double ClosePrice[1] = {SecondPairRates[SecondIndex].close};

            SecondPairPrice[i] = GetAppliedPrice(Applied, OpenPrice, HighPrice, LowPrice, ClosePrice, 0);
        }
    }

    return true;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod < 2 ){
        Print("Invalid N Period");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(SecondSymbol == "" || SecondSymbol == _Symbol){
        Print("Invalid second symbol: ", SecondSymbol);
        return INIT_PARAMETERS_INCORRECT;
    }

    SetIndexBuffer(0, CorrelationBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, SecondPairPrice, INDICATOR_CALCULATIONS);

    ArraySetAsSeries(CorrelationBuffer, true); 
    ArraySetAsSeries(SecondPairPrice, true);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    if(!SymbolSelect(SecondSymbol, true)){
        Print("Failed getting second symbol: ", SecondSymbol);
        return INIT_FAILED;
    }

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
    ArrayResize(FirstPairReturns, RatesTotal);
    ArrayResize(SecondPairReturns, RatesTotal);

    ArraySetAsSeries(FirstPairReturns, true);
    ArraySetAsSeries(SecondPairReturns, true);

    ArrayInitialize(FirstPairReturns, EMPTY_VALUE);
    ArrayInitialize(SecondPairReturns, EMPTY_VALUE);

    for(int i = 0; i < RatesTotal - 1; i++){
        double CurrentPrice  = GetAppliedPrice(Applied, Open, High, Low, Close, i);
        double PreviousPrice = GetAppliedPrice(Applied, Open, High, Low, Close, i + 1);

        double CurrentSecondPrice  = SecondPairPrice[i];
        double PreviousSecondPrice = SecondPairPrice[i + 1];

        if(CurrentPrice == EMPTY_VALUE || PreviousPrice == EMPTY_VALUE || CurrentSecondPrice == EMPTY_VALUE || PreviousSecondPrice == EMPTY_VALUE || PreviousPrice == 0.0 || PreviousSecondPrice == 0.0){
            continue;
        }

        FirstPairReturns[i]  = ((CurrentPrice - PreviousPrice) / PreviousPrice) * 100.0;
        SecondPairReturns[i] = ((CurrentSecondPrice - PreviousSecondPrice) / PreviousSecondPrice) * 100.0;
    }
}

// Correlation
void CalculateCorrelation(
    const double &FirstReturns[],
    const double &SecondReturns[],
    double       &OutputBuffer[],
    const int    Period,
    const int    RatesTotal
){
    ArrayInitialize(OutputBuffer, EMPTY_VALUE);

    for(int i = 0; i <= RatesTotal - Period - 1; i++){
        double SumX         = 0.0;
        double SumY         = 0.0;
        double SumXSquared  = 0.0;
        double SumYSquared  = 0.0;
        double SumXY        = 0.0;

        bool ValidWindow = true;

        for(int j = i; j < i + Period; j++){
            double X = FirstReturns[j];
            double Y = SecondReturns[j];

            if(X == EMPTY_VALUE || Y == EMPTY_VALUE){
                ValidWindow = false;
                break;
            }

            SumX        += X;
            SumY        += Y;
            SumXSquared += X * X;
            SumYSquared += Y * Y;
            SumXY       += X * Y;
        }

        if(!ValidWindow){
            continue;
        }

        double Numerator = Period * SumXY - SumX * SumY;

        double VarianceX = Period * SumXSquared - SumX * SumX;
        double VarianceY = Period * SumYSquared - SumY * SumY;

        if(VarianceX <= 0.0 || VarianceY <= 0.0){
            continue;
        }

        double Denominator = MathSqrt(VarianceX * VarianceY);

        double Correlation = Numerator / Denominator;

        OutputBuffer[i] = MathMax(-1.0, MathMin(1.0, Correlation));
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

    ArrayInitialize(CorrelationBuffer, EMPTY_VALUE);

    ArraySetAsSeries(time, true);
    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);

    if(!GetSecondSymbolData(rates_total)){
        return rates_total;
    }

    if(!SynchronizePriceData(time, rates_total)){
        return rates_total;
    }

    CalculateReturns(open, high, low, close, rates_total);
    CalculateCorrelation(FirstPairReturns, SecondPairReturns, CorrelationBuffer, NPeriod, rates_total);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}