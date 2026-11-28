# Know Sure Thing (KST) - Overview and Documentation

Custom MQL5-coded momentum indicator that calculates the Know Sure Thing (KST) oscillator using four smoothed Rate of Change series.

The indicator consists of two lines in total:
- KST: Weighted combination of four smoothed Rate of Change series.
- Signal Line: Simple Moving Average of the KST output.

The indicator contains 10 configurable inputs:
- KST Signal Period: Number of observations used to calculate the signal line
- Applied Price: Price source used in the ROC calculations (Open, High, Low, Close, Median, Typical and Weighted)

- ROC Period 1: Lookback period for the first Rate of Change calculation
- ROC Period 2: Lookback period for the second Rate of Change calculation
- ROC Period 3: Lookback period for the third Rate of Change calculation
- ROC Period 4: Lookback period for the fourth Rate of Change calculation

- SMA Period 1: Smoothing period for the first ROC series
- SMA Period 2: Smoothing period for the second ROC series
- SMA Period 3: Smoothing period for the third ROC series
- SMA Period 4: Smoothing period for the fourth ROC series

The following mathematical formulas were used for the Know Sure Thing indicator:

$$
ROC_n(t)=\frac{P_t-P_{t-n}}{P_{t-n}}\times100
$$

$$
RCMA_n(t)=SMA(ROC_n(t),S_n)
$$

$$
KST_t=RCMA_1(t)+2RCMA_2(t)+3RCMA_3(t)+4RCMA_4(t)
$$

$$
Signal_t=SMA(KST_t,S_{signal})
$$

$$
Where:
- \(P_t\) = Current applied price
- \(P_{t-n}\) = Applied price N periods ago
- \(n\) = Corresponding ROC lookback period
- \(S_n\) = Corresponding ROC smoothing period
- \(RCMA_n(t)\) = Smoothed Rate of Change series
- \(KST_t\) = Know Sure Thing oscillator value
- \(S_{signal}\) = Signal line period
- \(Signal_t\) = KST signal line value
$$

The whole calculation process:

For every valid observation, the indicator:
- Retrieves the selected applied price
- Calculates four Rate of Change series using their respective lookback periods
- Smooths each ROC series using its corresponding Simple Moving Average period
- Combines the four smoothed ROC values using weights of 1, 2, 3 and 4
- Calculates the signal line using a Simple Moving Average of the KST output
- Assigns the results to the corresponding indicator buffers

Usage notes:
- The four ROC periods determine the individual momentum lookback periods
- The four SMA periods control the smoothing applied to each ROC series
- The default ROC periods are 10, 15, 20 and 30
- The default smoothing periods are 10, 10, 10 and 15
- The default signal period is 9
- Positive KST values indicate positive weighted momentum
- Negative KST values indicate negative weighted momentum
- A KST line crossing above its signal line may indicate strengthening upward momentum
- A KST line crossing below its signal line may indicate strengthening downward momentum
- The indicator uses the selected applied price, with closing price as the default

Important:
There are functions included from an MQH file named "MQL5Checks.mqh". Make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling and the indicator will not be able to retrieve the selected applied price or deinitialization reason text.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for this indicator.

Misc Information:
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Indicator type: Momentum
- Calculation method: Weighted combination of four smoothed Rate of Change series
- Calculation type: Lookback-based momentum oscillator