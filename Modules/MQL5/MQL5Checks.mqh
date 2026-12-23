//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Some functions to ensure cleaner code and resuable logic

#property   copyright   "Copyright 2026, Kaloyan L."
#property   description "Library to debug and run checks across native MQL5 components"

#ifndef MQL5_CHECKS_MQH
#define MQL5_CHECKS_MQH

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Switches automation
double GetAppliedPrice(ENUM_APPLIED_PRICE Applied_Price, const double &open[], const double &high[], const double &low[], const double &close[], int i){
    
    if(i < 0 || i >= ArraySize(open) || i >= ArraySize(high) || i >= ArraySize(low) || i >= ArraySize(close)){
        return EMPTY_VALUE;
    }

    double Result = EMPTY_VALUE;
    
    switch(Applied_Price){
        case PRICE_OPEN:
            Result = open[i];
            break;

        case PRICE_HIGH:
            Result = high[i];
            break;

        case PRICE_LOW:
            Result = low[i];
            break;

        case PRICE_CLOSE:
            Result = close[i];
            break;

        case PRICE_MEDIAN:
            Result = (high[i] + low[i]) / 2.0;
            break;

        case PRICE_TYPICAL:
            Result = (high[i] + low[i] + close[i]) / 3.0;
            break;

        case PRICE_WEIGHTED:
            Result = (high[i] + low[i] + (2.0 * close[i])) / 4.0;
            break;

        default:
            Result = close[i];
            break;
    }

    if(!MathIsValidNumber(Result) || Result == EMPTY_VALUE){
        return EMPTY_VALUE;
    }

    return Result;
}

// DeInit() Function exit reasons
string GetDeinitReasonText(const int reason){
    
    string ProgramName = MQLInfoString(MQL_PROGRAM_NAME);
    string Result = "";

    switch(reason)
    {
        case REASON_ACCOUNT:
            Result = "Account was changed";
            break;

        case REASON_CHARTCHANGE:
            Result = "Symbol or timeframe was changed";
            break;

        case REASON_CHARTCLOSE:
            Result = "Chart was closed";
            break;

        case REASON_PARAMETERS:
            Result = "Input-parameter was changed";
            break;

        case REASON_RECOMPILE:
            Result = "Program " + ProgramName + " was recompiled";
            break;

        case REASON_REMOVE:
            Result = "Program " + ProgramName + " was removed from chart";
            break;

        case REASON_TEMPLATE:
            Result = "New template was applied to chart";
            break;

        default:
            Result = "Unexpected reason";
            break;
    }

    return Result;
}

// Prev-Calculated
int GetCalculationStart(
    const int rates_total,
    const int prev_calculated,
    const int min_bars
){
    if(min_bars <= 0 || rates_total < min_bars){
        return -1;
    }

    int Start = rates_total - min_bars;

    if(prev_calculated > 0 && prev_calculated <= rates_total){
        Start = rates_total - prev_calculated;

        if(Start > rates_total - min_bars){
            Start = rates_total - min_bars;
        }
    }

    return Start;
}

// Setting Series
void SetArraysAsSeries(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const datetime &time[]
){
    if(!ArrayGetAsSeries(open)){
        SetArrayAsSeries(open, high, low, close, time);
    }

    if(!ArrayGetAsSeries(high)){
        SetArrayAsSeries(open, high, low, close, time);
    }

    if(!ArrayGetAsSeries(low)){
        SetArrayAsSeries(open, high, low, close, time);
    }

    if(!ArrayGetAsSeries(close)){
        SetArrayAsSeries(open, high, low, close, time);
    }

    if(!ArrayGetAsSeries(time)){
        SetArrayAsSeries(open, high, low, close, time);
    }
}


#endif // MQL5_CHECKS_MQH