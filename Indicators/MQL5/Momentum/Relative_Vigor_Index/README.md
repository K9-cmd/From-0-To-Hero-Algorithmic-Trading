# Relative Vigor Index (RVI) - Overview and Documentation

Custom MQL5-coded indicator that calculates the Relative Vigor Index (RVI), a momentum indicator that measures the strength of price movement by comparing the relationship between closing and opening prices against the total candlestick range.

The indicator consists of two lines in total:
- Main: Relative Vigor Index (RVI)
- Signal: 4-period weighted smoothing of the main RVI line

The indicator contains 1 configurable input:
- N Period: Number of observations (candlesticks) used for the RVI calculation.

The following mathematical formulas were used for the Relative Vigor Index indicator:

Numerator and Denominator calculations:

The numerator represents the difference between the closing and opening prices:

$$
N_i=Close_i-Open_i
$$

The denominator represents the total candlestick range:

$$
D_i=High_i-Low_i
$$

Weighted smoothing calculations:

Both the numerator and denominator are smoothed using a 4-candle weighted calculation with weights of 1, 2, 2 and 1.

Smoothed Numerator:

$$
N'_i=\frac{N_i+2N_{i-1}+2N_{i-2}+N_{i-3}}{6}
$$

Smoothed Denominator:

$$
D'_i=\frac{D_i+2D_{i-1}+2D_{i-2}+D_{i-3}}{6}
$$

RVI calculation:

The smoothed numerator and denominator are accumulated over the selected N Period.

Summation of the smoothed numerator:

$$
NSSum=\sum_{j=0}^{N-1}N'_{i-j}
$$

Summation of the smoothed denominator:

$$
DSSum=\sum_{j=0}^{N-1}D'_{i-j}
$$

Relative Vigor Index calculation:

$$
RVI_i=\frac{NSSum}{DSSum}
$$

Signal Line calculation:

The signal line is calculated using a 4-period weighted smoothing of the main RVI line:

$$
Signal_i=\frac{RVI_i+2RVI_{i-1}+2RVI_{i-2}+RVI_{i-3}}{6}
$$

The whole calculation process:

For every rolling window, the indicator:
- Retrieves the required OHLC price data
- Calculates the numerator (Close - Open)
- Calculates the denominator (High - Low)
- Applies 4-candle weighted smoothing to both values
- Accumulates the smoothed numerator and denominator over N Period
- Calculates the main RVI value
- Calculates the weighted signal line using the previous RVI observations
- Assigns the results to their respective indicator buffers

**Usage notes:**
- A larger N Period uses more historical observations and generally produces a smoother RVI line.
- A smaller N Period responds more quickly to recent price movements.
- Positive RVI values indicate that closing prices are generally stronger relative to opening prices.
- Negative RVI values indicate that opening prices are generally stronger relative to closing prices.
- The signal line can be used to identify potential momentum shifts through crossings with the main RVI line.
- RVI values around zero indicate relatively balanced buying and selling pressure.
- At least N Period + 6 observations are required by the current implementation to calculate both the RVI and its signal line.
- If the accumulated denominator equals zero, the indicator assigns EMPTY_VALUE instead of performing an invalid division.

**Important:**

There are functions included from an MQH file named "MQL5Checks.mqh", make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for this indicator.

**Misc Information:**
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Indicator type: Momentum