//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt3rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Hurst Exponent in a separate window"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

double HurstExponentBuffer[];

// Store returns
double ReturnsBuffer[];

// Regression Buffers
double LogScale[];
double LogRS[];

#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots   1

#property indicator_label1  "Hurst Exponent"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_minimum 0.0
#property indicator_maximum 1.0

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "---> Hurst Exponent Settings"
input int                   NPeriod     = 256;         // N Period (LOWEST 16)
input ENUM_APPLIED_PRICE    Applied     = PRICE_CLOSE; // Applied Price

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod < 16){
        Print("Invalid N Period settings");
        return INIT_PARAMETERS_INCORRECT;
    }

    ArraySetAsSeries(HurstExponentBuffer, true);
    SetIndexBuffer(0, HurstExponentBuffer, INDICATOR_DATA);

    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    IndicatorSetString(INDICATOR_SHORTNAME, "iHurstE");

    ArrayResize(ReturnsBuffer, NPeriod);
    ArraySetAsSeries(ReturnsBuffer, true);

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnCalculate() Function

int OnCalculate(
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

    if(rates_total < NPeriod + 1){
        return 0;
    }

    int limit = rates_total - NPeriod;

    int MinScale = 16;
    int MaxScale = NPeriod;

    for(int i = 0; i < limit; i++){

        ArrayResize(LogScale, 0);
        ArrayResize(LogRS, 0);

        bool ValidWindow = true;

        for(int j = 0; j < NPeriod; j++){

            double CurrentPrice = GetAppliedPrice(Applied, open, high, low, close, i + j);
            double PreviousPrice = GetAppliedPrice(Applied, open, high, low, close, i + j + 1);

            if(CurrentPrice <= 0.0 || PreviousPrice <= 0.0){
                ValidWindow = false;
                break;
            }

            ReturnsBuffer[j] = MathLog(CurrentPrice / PreviousPrice);
        }

        if(!ValidWindow){
            HurstExponentBuffer[i] = EMPTY_VALUE;
            continue;
        }

        for(int n = MinScale; n <= MaxScale; n *= 2){

            double SumRS = 0.0;
            int ValidSubwindows = 0;
            int SubwindowCount = NPeriod / n;

            for(int k = 0; k < SubwindowCount; k++){

                double SumReturns = 0.0;

                for(int j = 0; j < n; j++){
                    SumReturns += ReturnsBuffer[k * n + j];
                }

                double MeanReturn = SumReturns / n;

                double CumulativeSum = 0.0;
                double MaxCumulativeSum = 0.0;
                double MinCumulativeSum = 0.0;
                double SumSquaredDeviations = 0.0;

                for(int j = 0; j < n; j++){

                    double Deviation = ReturnsBuffer[k * n + j] - MeanReturn;

                    CumulativeSum += Deviation;

                    if(CumulativeSum > MaxCumulativeSum){
                        MaxCumulativeSum = CumulativeSum;
                    }

                    if(CumulativeSum < MinCumulativeSum){
                        MinCumulativeSum = CumulativeSum;
                    }

                    SumSquaredDeviations += Deviation * Deviation;
                }

                double Range = MaxCumulativeSum - MinCumulativeSum;
                double STDV = MathSqrt(SumSquaredDeviations / (n - 1));

                if(STDV > 0.0){
                    SumRS += Range / STDV;
                    ValidSubwindows++;
                }
            }

            double AverageRS = 0.0;

            if(ValidSubwindows > 0){
                AverageRS = SumRS / ValidSubwindows;
            }

            if(AverageRS > 0.0){

                int index = ArraySize(LogScale);

                ArrayResize(LogScale, index + 1);
                ArrayResize(LogRS, index + 1);

                LogScale[index] = MathLog(n);
                LogRS[index] = MathLog(AverageRS);
            }
        }

        // Linear regression
        int Count = ArraySize(LogScale);

        if(Count < 3){
            HurstExponentBuffer[i] = EMPTY_VALUE;
            continue;
        }

        double SumX  = 0.0;
        double SumY  = 0.0;
        double SumXY = 0.0;
        double SumX2 = 0.0;

        for(int j = 0; j < Count; j++){

            SumX  += LogScale[j];
            SumY  += LogRS[j];
            SumXY += LogScale[j] * LogRS[j];
            SumX2 += LogScale[j] * LogScale[j];
        }

        double Denominator = Count * SumX2 - SumX * SumX;

        if(Denominator == 0.0){
            HurstExponentBuffer[i] = EMPTY_VALUE;
            continue;
        }

        double HurstExponent = (Count * SumXY - SumX * SumY) / Denominator;
        HurstExponentBuffer[i] = HurstExponent;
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