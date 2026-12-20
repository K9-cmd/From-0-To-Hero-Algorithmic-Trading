# Rolling Linear Regression R² - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling coefficient of determination (R²) of the selected applied price. It measures how well a linear regression model explains the variation in price over a configurable lookback period using the Ordinary Least Squares (OLS) method.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling coefficient of determination. Default: 20. Minimum: 3.

The rolling coefficient of determination is calculated using the following formula:

$$
R^2 = 1-\frac{SS_{res}}{SS_{tot}}
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Current rolling coefficient of determination.}\\
SS_{res} &- \text{Residual sum of squares.}\\
SS_{tot} &- \text{Total sum of squares.}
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

The total sum of squares is calculated using the following formula:

$$
SS_{tot} = \sum_{i=1}^{N}(y_i-\bar{y})^2
$$

Where:

$$
\begin{aligned}
SS_{tot} &- \text{Total sum of squares.}\\
N &- \text{Selected lookback period.}\\
y_i &- \text{Observed applied price.}\\
\bar{y} &- \text{Mean applied price over the selected period.}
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
5. Calculate the residual sum of squares using the differences between observed and predicted prices.
6. Calculate the total sum of squares using the differences between observed prices and their mean.
7. Divide the residual sum of squares by the total sum of squares and subtract the result from `1`.
8. Store the resulting values in `R2Buffer[]`.

Usage notes:

- An R² value close to `1` indicates that the linear regression explains a large proportion of price variation over the selected period.
- An R² value close to `0` indicates that the linear regression explains very little of the price variation.
- R² is restricted to the range of `0` to `1` for ordinary least squares regression with an intercept.
- A higher R² does not necessarily indicate an upward trend, as it measures how well the regression fits the data rather than its direction.
- The indicator is displayed in a separate window.
- The selected lookback period must be at least `3`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The indicator measures the goodness of fit of the linear regression model and does not independently measure trend direction or guarantee future price behaviour.
- An R² value is left empty when the calculation window has zero total price variation.
- The indicator recalculates the rolling coefficient of determination for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) coefficient of determination
- Calculation type: Rolling Window