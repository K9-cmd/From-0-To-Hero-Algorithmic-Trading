//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Some functions to ensure cleaner code and resuable logic

#property   copyright   "Copyright 2026, Kaloyan L."
#property   description "Library to debug and run checks across native MQL5 components"

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Switches automation
double GetAppliedPrice(ENUM_APPLIED_PRICE Applied_Price, const double &open[], const double &high[], const double &low[], const double &close[], int i){
    switch(Applied_Price){
        case PRICE_OPEN:
            return open[i];

        case PRICE_HIGH:
            return high[i];

        case PRICE_LOW:
            return low[i];

        case PRICE_CLOSE:
            return close[i];

        case PRICE_MEDIAN:
            return (high[i] + low[i]) / 2.0;

        case PRICE_TYPICAL:
            return (high[i] + low[i] + close[i]) / 3.0;

        case PRICE_WEIGHTED:
            return (high[i] + low[i] + (2.0 * close[i])) / 4.0;

        default:
            return close[i];
    }
}

// DeInit() Function exit reasons
string GetDeinitReasonText(const int reason){
   switch(reason)
   {
      case REASON_ACCOUNT:
         return "Account was changed";

      case REASON_CHARTCHANGE:
         return "Symbol or timeframe was changed";

      case REASON_CHARTCLOSE:
         return "Chart was closed";

      case REASON_PARAMETERS:
         return "Input-parameter was changed";

      case REASON_RECOMPILE:
         return "Program " + __FILE__ + " was recompiled";

      case REASON_REMOVE:
         return "Program " + __FILE__ + " was removed from chart";

      case REASON_TEMPLATE:
         return "New template was applied to chart";

      default:
         return "Unexpected reason";
   }
}
