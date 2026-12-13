# Linear Regression Intercept - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling intercept of a linear regression model using the selected applied price. The intercept represents the estimated price when the observation index is equal to zero, calculated using the Ordinary Least Squares (OLS) method.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling regression intercept. Default: 20. Minimum: 3.

The linear regression intercept is calculated using the following formula:

$$
\beta_0 = \bar{y}-\beta_1\bar{x}
$$

Where:

$$
\begin{aligned}
\beta_0 &- \text{Regression intercept.}\\
\bar{y} &- \text{Mean applied price over the selected period.}\\
\beta_1 &- \text{Regression slope.}\\
\bar{x} &- \text{Mean observation index.}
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

The regression intercept can also be expressed as:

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
5. Calculate the regression intercept using the slope and the mean values of X and Y.
6. Store the resulting intercept in `InterceptBuffer[]`.

Usage notes:

- The regression intercept represents the estimated value of the dependent variable when the observation index is zero.
- The intercept is calculated independently for each rolling lookback window.
- A changing intercept reflects changes in the estimated regression line's position.
- The intercept does not independently measure trend direction or goodness of fit.
- The indicator is displayed in a separate window.
- The selected lookback period must be at least `3`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The indicator recalculates the regression intercept for each available window.
- The calculation includes a denominator check to prevent division by zero.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) regression intercept
- Calculation type: Rolling Window