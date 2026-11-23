# Stochastic Momentum Index (SMI) - Overview and Documentation

Custom MQL5-coded indicator that calculates the Stochastic Momentum Index (SMI), a momentum indicator that measures the distance between the closing price and the midpoint of the highest high and lowest low over a selected period, relative to the corresponding price range.

The indicator consists of two lines in total:
- Main: Stochastic Momentum Index (SMI)
- Signal: Exponential Moving Average (EMA) of the main SMI line

The indicator contains 4 configurable inputs:
- N Period: Number of candlesticks used to calculate the highest high and lowest low.
- N Signal Period: Number of SMI observations used to initialise and calculate the signal EMA.
- First Smoothing: Period used for the first EMA smoothing stage.
- Second Smoothing: Period used for the second EMA smoothing stage.

The following mathematical formulas were used for the Stochastic Momentum Index indicator:

Highest High and Lowest Low calculations:

The highest high represents the maximum high price over the selected N Period:

$$
HH_i=\max(High_i,\ldots,High_{i+N-1})
$$

The lowest low represents the minimum low price over the selected N Period:

$$
LL_i=\min(Low_i,\ldots,Low_{i+N-1})
$$

Midpoint calculation:

The midpoint represents the centre of the highest high and lowest low:

$$
M_i=\frac{HH_i+LL_i}{2}
$$

Distance calculation:

The distance measures the difference between the closing price and the midpoint:

$$
Distance_i=Close_i-M_i
$$

Half Range calculation:

The half range represents half the distance between the highest high and lowest low:

$$
HalfRange_i=\frac{HH_i-LL_i}{2}
$$

Exponential Moving Average calculations:

Both the Distance and Half Range values are smoothed twice using exponential moving averages.

The EMA smoothing factor is calculated as:

$$
\alpha=\frac{2}{P+1}
$$

Where \(P\) represents the selected smoothing period.

First EMA smoothing stage:

$$
DistanceEMA_i=\alpha_1 Distance_i+(1-\alpha_1)DistanceEMA_{i+1}
$$

$$
HalfRangeEMA_i=\alpha_1 HalfRange_i+(1-\alpha_1)HalfRangeEMA_{i+1}
$$

Second EMA smoothing stage:

$$
DistanceDoubleEMA_i=\alpha_2 DistanceEMA_i+(1-\alpha_2)DistanceDoubleEMA_{i+1}
$$

$$
HalfRangeDoubleEMA_i=\alpha_2 HalfRangeEMA_i+(1-\alpha_2)HalfRangeDoubleEMA_{i+1}
$$

Where:
- \(\alpha_1\) is calculated using the First Smoothing period.
- \(\alpha_2\) is calculated using the Second Smoothing period.

The initial EMA values are seeded using simple moving averages of the corresponding observations before the recursive EMA calculations begin.

SMI calculation:

The Stochastic Momentum Index is calculated by dividing the double-smoothed Distance by the double-smoothed Half Range:

$$
SMI_i=100\times\frac{DistanceDoubleEMA_i}{HalfRangeDoubleEMA_i}
$$

Signal Line calculation:

The signal line is calculated using an exponential moving average of the main SMI line.

The smoothing factor is:

$$
\alpha_s=\frac{2}{NSignalP+1}
$$

The signal EMA is calculated as:

$$
Signal_i=\alpha_s SMI_i+(1-\alpha_s)Signal_{i+1}
$$

The initial signal EMA value is seeded using a simple average of the first NSignalP valid SMI observations.

The whole calculation process:

For every rolling window, the indicator:
- Retrieves the required OHLC price data.
- Calculates the highest high and lowest low over N Period.
- Calculates the midpoint of the highest high and lowest low.
- Calculates the Distance (Close - Midpoint).
- Calculates the Half Range.
- Applies the first EMA smoothing stage to both Distance and Half Range.
- Applies the second EMA smoothing stage to both values.
- Calculates the main SMI value using the double-smoothed values.
- Calculates the signal EMA using the main SMI observations.
- Assigns the results to their respective indicator buffers.

Usage notes:
- A larger N Period uses a wider historical price range and generally produces a smoother SMI.
- A smaller N Period makes the indicator more responsive to recent price movements.
- First Smoothing controls the first EMA smoothing stage applied to Distance and Half Range.
- Second Smoothing controls the second EMA smoothing stage.
- Larger smoothing periods generally produce smoother, slower-moving SMI values.
- Smaller smoothing periods generally produce more responsive SMI values.
- SMI values above zero indicate that the closing price is above the midpoint of the selected price range after smoothing.
- SMI values below zero indicate that the closing price is below the midpoint of the selected price range after smoothing.
- Values approaching +100 or -100 indicate that the closing price is relatively close to the upper or lower boundary of the selected price range, respectively.
- The signal line can be used to identify potential momentum shifts through crossings with the main SMI line.
- At least N Period + First Smoothing + Second Smoothing + N Signal Period observations are required by the current implementation before calculation begins.
- If the double-smoothed Half Range equals zero, the indicator assigns EMPTY_VALUE instead of performing an invalid division.
- If the initial signal EMA seed contains an EMPTY_VALUE observation, the signal line remains EMPTY_VALUE rather than using an invalid seed.

Important:

There are functions included from an MQH file named "MQL5Checks.mqh", make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for this indicator.

Misc Information:
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Indicator type: Momentum