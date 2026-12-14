# Regression Standard Error - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling standard error of a linear regression model using the selected applied price. It measures the typical distance between observed prices and their predicted values over a configurable lookback period using the Ordinary Least Squares (OLS) method.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the regression standard error. Default: 20. Minimum: 3.

The regression standard error is calculated using the following formula:

$$
SE = \sqrt{\frac{SS_{res}}{N-2}}
$$

Where:

$$
\begin{aligned}
SE &- \text{Current rolling regression standard error.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Degrees of freedom.}
\end{aligned}
$$

The residual sum of squares is calculated using the following formula:

$$
SS_{res} = \sum_{i=1}^{N}(y_i-\hat{y}_i)^2
$$

Where:

$$
\begin{aligned}
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the regression line.}
\end{aligned}
$$

The predicted price is calculated using the following linear regression equation:

$$
\hat{y}_i = \beta_0+\beta_1x_i
$$

Where:

$$
\begin{aligned}
\hat{y}_i &- \text{Predicted price.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
x_i &- \text{Observation index.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Calculate the required summations to determine the OLS regression slope and intercept.
4. Calculate the predicted price for each observation using the regression equation.
5. Calculate the residual for each observation by subtracting its predicted price from its observed price.
6. Square each residual and sum the squared values to obtain the residual sum of squares.
7. Divide the residual sum of squares by the degrees of freedom (`NPeriod - 2`) and calculate the square root.
8. Store the resulting values in `SEBuffer[]`.

Usage notes:

- A lower standard error indicates that observed prices are generally closer to the regression line.
- A higher standard error indicates greater dispersion of observed prices around the regression line.
- The standard error is expressed in the same units as the selected applied price.
- The indicator is displayed in a separate window.
- The selected lookback period must be at least `3`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The indicator measures the typical residual dispersion around the regression line and does not independently measure trend direction or guarantee future price behaviour.
- A standard error value is left empty when the regression denominator is zero.
- The indicator recalculates the rolling regression standard error for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) regression standard error
- Calculation type: Rolling Window