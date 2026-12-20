# Rolling Linear Regression Slope - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling linear regression slope of the selected applied price. It measures the direction and rate of price movement over a configurable lookback period by fitting a linear regression line using the Ordinary Least Squares (OLS) method.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling linear regression slope. Default: 20. Minimum: 3.

The rolling linear regression slope is calculated using the following formula:

$$
\beta_1 = \frac{N\sum_{i=1}^{N}(x_i-\bar{x})(y_i-\bar{y})}{N\sum_{i=1}^{N}(x_i-\bar{x})^2}
$$

Where:

$$
\begin{aligned}
\beta_1 &- \text{Current rolling regression slope.}\\
N &- \text{Selected lookback period.}\\
x_i &- \text{Observation index.}\\
y_i &- \text{Applied price at observation }i.\\
\bar{x} &- \text{Mean observation index.}\\
\bar{y} &- \text{Mean applied price over the selected period.}
\end{aligned}
$$

The mean observation index is calculated using the following formula:

$$
\bar{x} = \frac{1}{N}\sum_{i=1}^{N}x_i
$$

Where:

$$
\begin{aligned}
\bar{x} &- \text{Mean observation index.}\\
N &- \text{Selected lookback period.}\\
x_i &- \text{Individual observation index.}
\end{aligned}
$$

The mean applied price is calculated using the following formula:

$$
\bar{y} = \frac{1}{N}\sum_{i=1}^{N}y_i
$$

Where:

$$
\begin{aligned}
\bar{y} &- \text{Mean applied price.}\\
N &- \text{Selected lookback period.}\\
y_i &- \text{Individual applied price observation.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Calculate the mean observation index and mean applied price.
4. Calculate the covariance between the observation indices and applied prices.
5. Calculate the variance of the observation indices.
6. Divide the covariance by the variance to obtain the regression slope.
7. Store the resulting values in `SlopeBuffer[]`.

Usage notes:

- A positive slope indicates an upward linear price trend over the selected period.
- A negative slope indicates a downward linear price trend over the selected period.
- A slope close to `0` indicates relatively little linear price movement.
- The slope is expressed in price units per observation and is not a percentage-based measurement.
- The indicator is displayed in a separate window.
- The indicator uses a horizontal zero reference conceptually to distinguish positive and negative slopes.
- The selected lookback period must be at least `3`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The slope measures the rate of linear price movement but does not measure trend strength independently of the instrument's price scale.
- The indicator recalculates the rolling regression slope for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) linear regression slope
- Calculation type: Rolling Window