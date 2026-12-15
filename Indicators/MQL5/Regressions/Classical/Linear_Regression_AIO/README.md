# Linear Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling linear regression model using the selected applied price. It combines the Ordinary Least Squares (OLS) regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, and forecast into a single indicator.

The indicator has 3 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the linear regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.

The linear regression model is calculated using the following equation:

$$
\hat{y}_i = \beta_0 + \beta_1 x_i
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

The regression slope is calculated using the following formula:

$$
\beta_1 =
\frac{N\sum xy-\sum x\sum y}
{N\sum x^2-(\sum x)^2}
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
\beta_1 &- \text{Regression slope.}\\
N &- \text{Selected lookback period.}\\
x &- \text{Observation index.}\\
y &- \text{Observed applied price.}
\end{aligned}
$$

The coefficient of determination (R-Squared) is calculated using the following formula:

$$
R^2 = 1-\frac{SS_{res}}{SS_{tot}}
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Coefficient of determination.}\\
SS_{res} &- \text{Residual sum of squares.}\\
SS_{tot} &- \text{Total sum of squares.}
\end{aligned}
$$

The residual sum of squares is calculated using:

$$
SS_{res} = \sum_{i=1}^{N}(y_i-\hat{y}_i)^2
$$

The total sum of squares is calculated using:

$$
SS_{tot} = \sum_{i=1}^{N}(y_i-\bar{y})^2
$$

Where:

$$
\begin{aligned}
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the regression line.}\\
\bar{y} &- \text{Mean observed applied price.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The regression residual is calculated using:

$$
e_i = y_i-\hat{y}_i
$$

Where:

$$
\begin{aligned}
e_i &- \text{Regression residual.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the regression line.}
\end{aligned}
$$

The regression standard error is calculated using:

$$
SE = \sqrt{\frac{SS_{res}}{N-2}}
$$

Where:

$$
\begin{aligned}
SE &- \text{Regression standard error.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Degrees of freedom.}
\end{aligned}
$$

The forecast is calculated by extending the regression equation beyond the latest observation:

$$
Forecast = \beta_0+\beta_1(N-1+ForecastP)
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected regression value.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
N &- \text{Selected lookback period.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Calculate the required summations to determine the OLS regression slope and intercept.
4. Calculate the predicted price for each observation using the regression equation.
5. Calculate the residual for each observation by subtracting its predicted price from its observed price.
6. Calculate the residual sum of squares and total sum of squares.
7. Calculate the coefficient of determination (R-Squared) using the residual and total sum of squares.
8. Calculate the regression standard error using the residual sum of squares and degrees of freedom.
9. Calculate the forecast by extending the regression equation beyond the latest observation.
10. Store the latest fitted regression values in `RegressionBuffer[]` and display the forecast as a projected chart object.
11. Display the latest regression statistics in the on-chart statistics panel.
12. Repeat the calculations for each available rolling window.

Usage notes:

- A positive slope indicates an upward linear relationship, while a negative slope indicates a downward linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- A higher R-Squared indicates that the regression model explains a greater proportion of the observed price variation.
- R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the regression model's predicted value. A negative residual indicates that it is below.
- A lower standard error indicates that observed prices are generally closer to the regression line.
- The standard error is expressed in the same units as the selected applied price.
- The forecast represents a linear projection of the current regression model and does not guarantee future price behaviour.
- The fitted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The statistics panel displays the latest slope, intercept, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least `3`.
- The forecast period must be greater than `0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Ordinary Least Squares (OLS) linear regression.
- The indicator recalculates the rolling regression model for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Ordinary Least Squares (OLS) linear regression
- Calculation type: Rolling Window
- Display: Main chart with on-chart statistics panel and forecast projection