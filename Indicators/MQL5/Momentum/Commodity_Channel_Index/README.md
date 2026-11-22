# Commodity Channel Index (CCI) - Overview and Documentation

Custom MQL5-coded indicator that calculates the Commodity Channel Index (CCI), a momentum oscillator that measures the deviation of an asset's typical price from its statistical average over a selected period.

The indicator consists of one line in total:
- Main: Commodity Channel Index (CCI)

The indicator contains 1 configurable input:
- N Period: Number of observations (candlesticks) used for the CCI calculation.

The following mathematical formulas were used for the Commodity Channel Index indicator:

Typical Price calculation:

The Typical Price represents the average of the high, low and closing prices of a candlestick:

$$
TP_i=\frac{High_i+Low_i+Close_i}{3}
$$

Simple Moving Average calculation:

The Simple Moving Average (SMA) represents the average Typical Price over the selected N Period:

$$
SMA_i=\frac{1}{N}\sum_{j=0}^{N-1}TP_{i+j}
$$

Mean Deviation calculation:

The Mean Deviation measures the average absolute difference between each Typical Price and the calculated SMA over the selected N Period:

$$
MD_i=\frac{1}{N}\sum_{j=0}^{N-1}|TP_{i+j}-SMA_i|
$$

Commodity Channel Index calculation:

The CCI measures how far the current Typical Price deviates from its average, normalized by the Mean Deviation and the constant 0.015:

$$
CCI_i=\frac{TP_i-SMA_i}{0.015\times MD_i}
$$

The whole calculation process:

For every rolling window, the indicator:
- Retrieves the required OHLC price data
- Calculates the Typical Price (High + Low + Close) / 3
- Accumulates the Typical Prices over N Period
- Calculates the Simple Moving Average (SMA)
- Calculates the absolute deviation of each Typical Price from the SMA
- Accumulates the absolute deviations over N Period
- Calculates the Mean Deviation (MD)
- Calculates the final CCI value using the Typical Price, SMA and Mean Deviation
- Assigns the result to the indicator buffer

Usage notes:
- A larger N Period uses more historical observations and generally produces a smoother CCI line.
- A smaller N Period responds more quickly to recent price movements.
- Positive CCI values indicate that the Typical Price is above its moving average.
- Negative CCI values indicate that the Typical Price is below its moving average.
- Values above +100 are commonly interpreted as relatively strong upward price momentum.
- Values below -100 are commonly interpreted as relatively strong downward price momentum.
- Crossings above +100 or below -100 can be used to identify potential momentum conditions.
- CCI is an unbounded oscillator, meaning its values are not restricted to a fixed range.
- At least N Period observations are required to calculate the CCI.
- If the Mean Deviation equals zero, the indicator assigns EMPTY_VALUE instead of performing an invalid division.

Important:

There are functions included from an MQH file named "MQL5Checks.mqh", make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for