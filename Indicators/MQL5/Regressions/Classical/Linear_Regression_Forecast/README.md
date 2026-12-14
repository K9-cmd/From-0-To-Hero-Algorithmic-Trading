# Linear Regression Forecast - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling forecast of a linear regression model using the selected applied price. The forecast represents the estimated price at a specified future observation index, calculated using the Ordinary Least Squares (OLS) method.

The indicator has 3 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling regression forecast. Default: 20. Minimum: 3.
- ForecastP: Defines the number of observations ahead at which the regression line is evaluated. Default: 1. Minimum: 1.

The linear regression forecast is calculated using the following formula:

$$
\hat{y}_{forecast} = \beta_0+\beta_1(N-1+ForecastP)
$$

Where:

$$
\begin{aligned}
\hat{y}_{forecast} &- \text{Estimated price at the forecast observation index.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
N &- \text{Selected lookback period.}\\
ForecastP &- \text{Number of observations ahead.}
\end{aligned}
$$

The regression slope is calculated using the following formula:

$$
\beta_1 = \frac{N\sum xy-\sum x\sum y}{N\sum x^2-(\sum x)^2}
$$

Where:

$$
\begin{aligned}
\beta_1 &- \text{Regression slope.}\\
N &- \text{Selected lookback period.}\\
x &- \text{Observation index.}\\
y &- \text{Observed applied price.}
\end{aligned}
$$

The regression intercept is calculated using the following formula:

$$
\beta_0 = \frac{\sum y-\beta_1\sum x}{N}
$$

Where:

$$
\begin{aligned}
\beta_0 &- \text{Regression intercept.}\\
\sum y &- \text{Sum of observed applied prices.}\\
\beta_1 &- \text{Regression slope.}\\
\sum x &- \text{Sum of observation indices.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Calculate the required summations of X, Y, XY, and X².
4. Calculate the OLS regression slope using the summations.
5. Calculate the regression intercept using the slope and the summations.
6. Determine the future observation index using the selected forecast period.
7. Evaluate the regression equation at the future observation index.
8. Store the resulting forecast in `ForecastBuffer[]`.

Usage notes:

- The forecast represents the estimated price at a future observation index based on the fitted regression line.
- The forecast is calculated independently for each rolling lookback window.
- A positive slope produces an upward projection, while a negative slope produces a downward projection.
- Increasing `ForecastP` evaluates the regression line further into the future.
- The forecast is a mathematical projection of the fitted linear relationship, not a guarantee of future market prices.
- The indicator is displayed in a separate window.
- The selected lookback period must be at least `3`.
- The forecast period must be at least `1`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The indicator recalculates the regression forecast for each available window.
- The calculation includes a denominator check to prevent division by zero.
- Each forecast value is stored at the current rolling window's buffer index; it is not physically plotted at a future chart position.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) linear regression forecast
- Calculation type: Rolling Window