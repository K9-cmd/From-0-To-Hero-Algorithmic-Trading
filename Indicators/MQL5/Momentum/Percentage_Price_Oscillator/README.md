# Percentage Price Oscillator (PPO) - Overview and Documentation

Custom MQL5-coded momentum indicator that calculates the percentage difference between a fast and a slow Exponential Moving Average (EMA).

The indicator consists of three lines in total:
- PPO: Percentage difference between the fast EMA and slow EMA.
- Signal Line: Exponential Moving Average of the PPO line.
- Histogram: Difference between the PPO line and its signal line.

The indicator contains 4 configurable inputs:
- Signal Period: Number of observations used to calculate the signal line
- Applied Price: Price source used in the EMA calculations (Open, High, Low, Close, Median, Typical and Weighted)
- Slow EMA: Period used for the slower Exponential Moving Average
- Fast EMA: Period used for the faster Exponential Moving Average

The following mathematical formulas were used for the Percentage Price Oscillator indicator:

$$
PPO_t=\frac{EMA_{Fast,t}-EMA_{Slow,t}}{EMA_{Slow,t}}\times100
$$

$$
Signal_t=EMA(PPO_t,N)
$$

$$
Histogram_t=PPO_t-Signal_t
$$

Where:
- $$P_t$$ = Current applied price
- $$EMA_{Fast,t}$$ = Fast Exponential Moving Average
- $$EMA_{Slow,t}$$ = Slow Exponential Moving Average
- $$N$$ = Signal smoothing period
- $$PPO_t$$ = Percentage Price Oscillator value
- $$Signal_t$$ = PPO signal line value
- $$Histogram_t$$ = Difference between the PPO and signal line

The whole calculation process:

For every valid observation, the indicator:
- Retrieves the selected applied price
- Calculates the fast Exponential Moving Average
- Calculates the slow Exponential Moving Average
- Validates that the slow EMA is not equal to zero
- Calculates the percentage difference between the fast and slow EMA values
- Calculates the signal line using an Exponential Moving Average of the PPO series
- Calculates the histogram by subtracting the signal line from the PPO value
- Assigns the results to the corresponding indicator buffers

Usage notes:
- A smaller Fast EMA period responds more quickly to recent price movements
- A larger Slow EMA period measures momentum over a longer period
- The Fast EMA period must be smaller than the Slow EMA period
- Positive PPO values indicate that the fast EMA is above the slow EMA
- Negative PPO values indicate that the fast EMA is below the slow EMA
- A PPO value of zero indicates that both EMA values are equal
- A positive histogram indicates that the PPO line is above its signal line
- A negative histogram indicates that the PPO line is below its signal line
- Crossovers between the PPO and signal line may indicate changes in momentum
- The indicator uses the selected applied price, with closing price as the default

Important:
There are functions included from an MQH file named "MQL5Checks.mqh". Make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling and the indicator will not be able to retrieve the selected applied price or deinitialization reason text.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for this indicator.

Misc Information:
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Indicator type: Momentum
- Calculation method: Percentage difference between two Exponential Moving Averages
- Calculation type: EMA-based percentage oscillator