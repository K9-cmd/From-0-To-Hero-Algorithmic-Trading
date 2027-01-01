//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Copyrights
// Discord: theb1tt33rtruth

#property   copyright   "Copyright 2026, Kaloyan L" 
#property   link        "https://github.com/K9-cmd"

#property   description "Simple indicator that displays complete Feasible Generalised Linear Regression"

#property   version     "1.00"
#property   strict

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Global Variables

#include "MQL5Checks.mqh"

// Indicator Buffers
double RegressionBuffer[];

// Channels
double UpperChannelBuffer[];
double LowerChannelBuffer[];

struct LinearRegression{
    double Slope;
    double Intercept;
    double R2;
    double Residual;
    double StandardError;
    double Forecast;
    double AR1;
};

#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Linear Regression: Fitted Line"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Upper Regression Channel"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

#property indicator_label3  "Lower Regression Channel"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

// Objects
string ObjectFName = "Linear Regression Forecast";
string PanelPrefix = "LinearRegressionPanel_";

string PanelLabels[] = {
    "Slope",
    "Intercept",
    "R-Squared",
    "Residual",
    "Standard Error",
    "Forecast",
    "AR(1) Rho"
};

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// Inputs

input group                 "General Settings"
input bool                  ShowPanel    = true;        // Show Statistics Panel
input ENUM_APPLIED_PRICE    Applied      = PRICE_CLOSE; // Applied Price
input int                   NPeriod      = 20;          // N Period

input group                 "Forecast Settings"
input int                   ForecastP    = 1;           // Forecast Period

input group                 "Channels Settings"
input bool                  ShowChannels = true;        // Show Channels
input double                ChannelMult  = 2.0;         // STDV

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnInit() Function

int OnInit(void){
    if(NPeriod < 3){
        Print("N Period must be at least 3");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(ForecastP <= 0){
        Print("Forecast Period is invalid");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(ChannelMult <= 0.0){
        Print("Invalid STDV settings");
        return INIT_PARAMETERS_INCORRECT;
    }
    
    SetIndexBuffer(0, RegressionBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, UpperChannelBuffer, INDICATOR_DATA);
    SetIndexBuffer(2, LowerChannelBuffer, INDICATOR_DATA);
    
    ArraySetAsSeries(RegressionBuffer, true);
    ArraySetAsSeries(UpperChannelBuffer, true);
    ArraySetAsSeries(LowerChannelBuffer, true);
    
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
    PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    CreateStatisticsPanel();

    return INIT_SUCCEEDED;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// LR
LinearRegression CalculateLinearRegression(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    LinearRegression Result;

    Result.Slope         = 0.0;
    Result.Intercept     = 0.0;
    Result.R2            = 0.0;
    Result.Residual      = 0.0;
    Result.StandardError = 0.0;
    Result.Forecast      = 0.0;
    Result.AR1           = 0.0;

    double SumX  = 0.0;
    double SumY  = 0.0;
    double SumXY = 0.0;
    double SumX2 = 0.0;
    double SumY2 = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double X = NPeriod - 1 - j;
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);

        SumX += X;
        SumY += Y;

        SumXY += X * Y;
        SumX2 += X * X;
        SumY2 += Y * Y;
    }

    double Denominator = NPeriod * SumX2 - SumX * SumX;

    if(Denominator == 0.0){
        return Result;
    }

    Result.Slope     = (NPeriod * SumXY - SumX * SumY) / Denominator;
    Result.Intercept = (SumY - Result.Slope * SumX) / NPeriod;

    // Residuals
    double SumSquaredResiduals = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double X = NPeriod - 1 - j;
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);

        double PredictedY = Result.Intercept + Result.Slope * X;
        double Residual   = Y - PredictedY;

        SumSquaredResiduals += Residual * Residual;

        if(j == 0){
            Result.Residual = Residual;
        }
    }

    // R2
    double SST = SumY2 - (SumY * SumY) / NPeriod;

    if(SST > 0.0){
        Result.R2 = 1.0 - (SumSquaredResiduals / SST);
    }

    // SE
    Result.StandardError = MathSqrt(SumSquaredResiduals / (NPeriod - 2));

    // Forecast
    double ForecastX = NPeriod - 1 + ForecastP;

    Result.Forecast = Result.Intercept + Result.Slope * ForecastX;

    return Result;
}

// Reg line
void CalculateRegressionLine(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    rates_total
){
    ArrayInitialize(RegressionBuffer, EMPTY_VALUE);

    for(int i = 0; i <= rates_total - NPeriod; i++){
        LinearRegression Result = CalculateFGLS(open, high, low, close, i);

        double X = NPeriod - 1;

        RegressionBuffer[i] = Result.Intercept + Result.Slope * X;
    }
}

// AR1
double CalculateAR1(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    double SumResiduals = 0.0;
    double SumLaggedResiduals = 0.0;

    LinearRegression Result = CalculateLinearRegression(open, high, low, close, start);

    for(int j = 1; j < NPeriod; j++){
        double X = NPeriod - 1 - j;
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);

        double PredictedY = Result.Intercept + Result.Slope * X;
        double Residual   = Y - PredictedY;

        double PreviousX  = X + 1;
        double PreviousY  = GetAppliedPrice(Applied, open, high, low, close, start + j - 1);

        double PreviousPY = Result.Intercept + Result.Slope * PreviousX;
        double PreviousR  = PreviousY - PreviousPY;

        SumResiduals       += Residual * PreviousR;
        SumLaggedResiduals += Residual * Residual;
    }

    if(SumLaggedResiduals <= 0.0){
        return 0.0;
    }

    return SumResiduals / SumLaggedResiduals;
}

// FGLS
LinearRegression CalculateFGLS(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    start
){
    LinearRegression Result;

    Result.Slope         = 0.0;
    Result.Intercept     = 0.0;
    Result.R2            = 0.0;
    Result.Residual      = 0.0;
    Result.StandardError = 0.0;
    Result.Forecast      = 0.0;
    Result.AR1           = 0.0;

    // AR(1)
    double Rho = CalculateAR1(open, high, low, close, start);

    // Range checks
    if(Rho >= 0.99)
        Rho = 0.99;

    if(Rho <= -0.99)
        Rho = -0.99;

    Result.AR1 = Rho;

    // Prais-Winsten (there is probably other ways but i just used this one, dont question this comment); <-- semicolon to assert dominance
    double SumZ2  = 0.0;
    double SumZX  = 0.0;
    double SumX2  = 0.0;
    double SumZY  = 0.0;
    double SumXY  = 0.0;

    double FirstFactor = MathSqrt(1.0 - Rho * Rho);

    for(int j = NPeriod - 1; j >= 0; j--){
        double X = NPeriod - 1 - j;
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);

        double Z;
        double TransformedX;
        double TransformedY;

        if(j == NPeriod - 1){
            Z = FirstFactor;
            TransformedX = FirstFactor * X;
            TransformedY = FirstFactor * Y;
        }
        else{
            double PreviousX = X - 1;
            double PreviousY = GetAppliedPrice(Applied, open, high, low, close, start + j + 1);

            Z = 1.0 - Rho;
            TransformedX = X - Rho * PreviousX;
            TransformedY = Y - Rho * PreviousY;
        }

        SumZ2 += Z * Z;
        SumZX += Z * TransformedX;
        SumX2 += TransformedX * TransformedX;
        SumZY += Z * TransformedY;
        SumXY += TransformedX * TransformedY;
    }

    // FGLS coef
    double Denominator = SumZ2 * SumX2 - SumZX * SumZX;

    if(Denominator <= 0.0)
        return Result;

    Result.Intercept = (SumZY * SumX2 - SumXY * SumZX) / Denominator;
    Result.Slope     = (SumZ2 * SumXY - SumZX * SumZY) / Denominator;

    // OriginalP Stats
    double MeanY = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);
        MeanY += Y;
    }

    MeanY /= NPeriod;

    double SumSquaredResiduals = 0.0;
    double SumSquaredTotal     = 0.0;

    for(int j = 0; j < NPeriod; j++){
        double X = NPeriod - 1 - j;
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);

        double PredictedY = Result.Intercept + Result.Slope * X;
        double Residual   = Y - PredictedY;

        SumSquaredResiduals += Residual * Residual;
        SumSquaredTotal     += (Y - MeanY) * (Y - MeanY);

        if(j == 0)
            Result.Residual = Residual;
    }

    if(SumSquaredTotal > 0.0)
        Result.R2 = 1.0 - SumSquaredResiduals / SumSquaredTotal;

    // Residual SE
    double OldestX = 0.0;
    double OldestY = GetAppliedPrice(Applied, open, high, low, close, start + NPeriod - 1);

    double PreviousResidual = OldestY - (Result.Intercept + Result.Slope * OldestX);

    double SumTransformedResiduals = FirstFactor * PreviousResidual;
    SumTransformedResiduals *= SumTransformedResiduals;

    for(int j = NPeriod - 2; j >= 0; j--){
        double X = NPeriod - 1 - j;
        double Y = GetAppliedPrice(Applied, open, high, low, close, start + j);

        double PredictedY = Result.Intercept + Result.Slope * X;
        double CurrentResidual = Y - PredictedY;

        double TransformedResidual = CurrentResidual - Rho * PreviousResidual;

        SumTransformedResiduals += TransformedResidual * TransformedResidual;

        PreviousResidual = CurrentResidual;
    }

    Result.StandardError = MathSqrt(SumTransformedResiduals / (NPeriod - 2));

    // Forecast
    Result.Forecast = Result.Intercept + Result.Slope * (NPeriod - 1 + ForecastP);

    return Result;
}

// Drawing Forecast Line
void DrawForecast(
    const datetime &time[],
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[]
){
    LinearRegression Result = CalculateFGLS(open, high, low, close, 0);

    double CurrentValue = Result.Intercept + Result.Slope * (NPeriod - 1);

    datetime ForecastTime = time[0] + PeriodSeconds(_Period) * ForecastP;

    if(ObjectFind(0, ObjectFName) < 0){
        ObjectCreate(0, ObjectFName, OBJ_TREND, 0, time[0], CurrentValue, ForecastTime, Result.Forecast);
    }
    else{
        ObjectMove(0, ObjectFName, 0, time[0], CurrentValue);
        ObjectMove(0, ObjectFName, 1, ForecastTime, Result.Forecast);
    }

    ObjectSetInteger(0, ObjectFName, OBJPROP_COLOR, clrDodgerBlue);
    ObjectSetInteger(0, ObjectFName, OBJPROP_STYLE, STYLE_DASH);
    ObjectSetInteger(0, ObjectFName, OBJPROP_WIDTH, 2);
    ObjectSetInteger(0, ObjectFName, OBJPROP_RAY_RIGHT, false);
    ObjectSetInteger(0, ObjectFName, OBJPROP_SELECTABLE, false);
}

// Channels
void CalculateChannels(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[],
    const int    rates_total
){
    ArrayInitialize(UpperChannelBuffer, EMPTY_VALUE);
    ArrayInitialize(LowerChannelBuffer, EMPTY_VALUE);

    if(!ShowChannels){
        return;
    }

    for(int i = 0; i <= rates_total - NPeriod; i++){
        LinearRegression Result = CalculateFGLS(open, high, low, close, i);

        double SumSquaredResiduals = 0.0;

        for(int j = 0; j < NPeriod; j++){
            double X = NPeriod - 1 - j;
            double Y = GetAppliedPrice(Applied, open, high, low, close, i + j);

            double PredictedY = Result.Intercept + Result.Slope * X;
            double Residual   = Y - PredictedY;

            SumSquaredResiduals += Residual * Residual;
        }

        double STDV = MathSqrt(SumSquaredResiduals / NPeriod);

        double RegressionValue = Result.Intercept + Result.Slope * (NPeriod - 1);

        UpperChannelBuffer[i] = RegressionValue + (STDV * ChannelMult);
        LowerChannelBuffer[i] = RegressionValue - (STDV * ChannelMult);
    }
}

// Statistics Panel
void CreateStatisticsPanel(){
    if(!ShowPanel){
        return;
    }

    for(int i = 0; i < ArraySize(PanelLabels); i++){
        string LabelName = PanelPrefix + PanelLabels[i];

        if(ObjectFind(0, LabelName) >= 0){
            continue;
        }

        ObjectCreate(0, LabelName, OBJ_LABEL, 0, 0, 0);

        ObjectSetInteger(0, LabelName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
        ObjectSetInteger(0, LabelName, OBJPROP_XDISTANCE, 15);
        ObjectSetInteger(0, LabelName, OBJPROP_YDISTANCE, 25 + i * 20);

        ObjectSetInteger(0, LabelName, OBJPROP_COLOR, clrWhite);
        ObjectSetInteger(0, LabelName, OBJPROP_FONTSIZE, 10);
        
        ObjectSetString(0, LabelName, OBJPROP_FONT, "Arial");
        ObjectSetString(0, LabelName, OBJPROP_TEXT, PanelLabels[i] + ": --");

        ObjectSetInteger(0, LabelName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, LabelName, OBJPROP_HIDDEN, true);
    }
}

// Update
void UpdateStatisticsPanel(
    const double &open[],
    const double &high[],
    const double &low[],
    const double &close[]
){
    if(!ShowPanel){
        return;
    }

    LinearRegression Result = CalculateFGLS(open, high, low, close, 0);

    string Values[];
    ArrayResize(Values, 7);

    Values[0] = DoubleToString(Result.Slope, 6);
    Values[1] = DoubleToString(Result.Intercept, _Digits);
    Values[2] = DoubleToString(Result.R2 * 100.0, 2) + "%";
    Values[3] = DoubleToString(Result.Residual, _Digits);
    Values[4] = DoubleToString(Result.StandardError, _Digits);
    Values[5] = DoubleToString(Result.Forecast, _Digits);
    Values[6] = DoubleToString(Result.AR1, 6);

    for(int i = 0; i < ArraySize(PanelLabels); i++){
        string LabelName = PanelPrefix + PanelLabels[i];

        ObjectSetString(0, LabelName, OBJPROP_TEXT, PanelLabels[i] + ": " + Values[i]);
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
    if(rates_total < NPeriod){
        Print("Not enough data");
        return 0;
    }

    SetArraysAsSeries(open, high, low, close, time);

    CalculateRegressionLine(open, high, low, close, rates_total);
    
    DrawForecast(time, open, high, low, close);

    CalculateChannels(open, high, low, close, rates_total);

    UpdateStatisticsPanel(open, high, low, close);

    return rates_total;
}

//+-----------------------------------------------------------+
//+-----------------------------------------------------------+
// OnDeinit() Function

void OnDeinit(const int reason){
    ObjectDelete(0, ObjectFName);

    for(int i = 0; i < ArraySize(PanelLabels); i++){
        ObjectDelete(0, PanelPrefix + PanelLabels[i]);
    }
    
    string Deinitreason = GetDeinitReasonText(reason);
    Print(Deinitreason);
}