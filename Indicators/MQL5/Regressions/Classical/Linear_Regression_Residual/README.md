# Linear Regression Residual - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling residual of a linear regression model using the selected applied price. The residual represents the difference between the actual observed price and the estimated price from the fitted regression line, calculated using the Ordinary Least Squares (OLS) method.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling regression residual. Default: 20. Minimum: 3.

The linear regression residual is calculated using the following formula:

$$
e_i = y_i-\hat{y}_i
$$

Where:

$$
\begin{aligned}
e_i &- \text{Regression residual.}\\
y_i &- \text{Actual applied price of the newest observation.}\\
\hat{y}_i &- \text{Estimated price from the regression line.}
\end{aligned}
$$

The estimated price is calculated using the following formula:

$$
\hat{y}_i = \beta_0+\beta_1x_i
$$

Where:

$$
\begin{aligned}
\hat{y}_i &- \text{Estimated price from the regression line.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
x_i &- \text{Observation index of the newest observation.}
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
6. Estimate the price of the newest observation using the regression equation.
7. Calculate the residual by subtracting the estimated price from the actual applied price.
8. Store the resulting residual in `ResidualBuffer[]`.

Usage notes:

- A positive residual indicates that the actual applied price is above the fitted regression line.
- A negative residual indicates that the actual applied price is below the fitted regression line.
- A residual near zero indicates that the actual applied price is close to the fitted regression line.
- Larger absolute residuals represent greater deviations from the fitted regression line.
- The residual is calculated for the newest observation in each rolling lookback window, not for every observation within the window.
- The residual is calculated independently for each rolling lookback window.
- The indicator is displayed in a separate window.
- The selected lookback period must be at least `3`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The indicator recalculates the regression residual for each available window.
- The calculation includes a denominator check to prevent division by zero.
- A zero level is displayed to distinguish positive and negative residuals.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) regression residual
- Calculation type: Rolling Window