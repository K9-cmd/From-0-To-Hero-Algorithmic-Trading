# Linear Regression - Least Absolute Deviations (LAD)

Custom MQL5-coded indicator that calculates a complete rolling Least Absolute Deviations (LAD) linear regression model using the selected applied price. It combines the LAD regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, and forecast into a single indicator. It also includes optional upper and lower regression channels calculated using the standard deviation of the regression residuals.

Unlike Ordinary Least Squares (OLS), which minimizes the sum of squared residuals, Least Absolute Deviations minimizes the sum of absolute residuals. This makes LAD regression less sensitive to extreme observations and price outliers.

The indicator approximates the LAD solution using Iteratively Reweighted Least Squares (IRLS), repeatedly updating observation weights based on the absolute regression residuals.

The indicator has 8 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.
- MaxI: Defines the maximum number of IRLS iterations used to approximate the LAD solution. Default: 100.
- Tolerance: Defines the convergence tolerance used to determine whether successive regression coefficients have stabilized. Default: 0.000001.
- Epsilon: Defines the minimum residual magnitude used when calculating IRLS weights to prevent division by zero. Default: 0.00000001.

## Mathematical Model

The LAD regression model uses the same linear equation as OLS:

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

The difference is the objective function used to estimate the regression coefficients.

### LAD Objective Function

LAD regression determines the coefficients by minimizing the sum of absolute residuals:

$$
\min_{\beta_0,\beta_1}
\sum_{i=1}^{N}|y_i-\hat{y}_i|
$$

Substituting the linear regression equation:

$$
\min_{\beta_0,\beta_1}
\sum_{i=1}^{N}|y_i-(\beta_0+\beta_1x_i)|
$$

Where:

$$
\begin{aligned}
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

Unlike OLS, LAD does not square the residuals. Consequently, large residuals have a linear rather than quadratic influence on the regression objective.

### Iteratively Reweighted Least Squares (IRLS)

The indicator approximates the LAD solution using Iteratively Reweighted Least Squares.

The calculation begins with an initial OLS regression estimate. The residuals from this estimate are then used to determine the observation weights.

The residual for each observation is calculated using:

$$
e_i=y_i-\hat{y}_i
$$

The IRLS weight is calculated using:

$$
w_i=\frac{1}{\max(|e_i|,\epsilon)}
$$

Where:

$$
\begin{aligned}
w_i &- \text{Weight assigned to observation }i.\\
e_i &- \text{Regression residual.}\\
\epsilon &- \text{Minimum residual magnitude.}
\end{aligned}
$$

The weights are then used to calculate a weighted least squares regression.

The weighted regression slope is calculated using:

$$
\beta_1=
\frac{
\sum w_i\sum w_ix_iy_i-
\sum w_ix_i\sum w_iy_i
}{
\sum w_i\sum w_ix_i^2-
(\sum w_ix_i)^2
}
$$

The weighted regression intercept is calculated using:

$$
\beta_0=
\frac{\sum w_iy_i-\beta_1\sum w_ix_i}
{\sum w_i}
$$

After calculating the new coefficients, the residuals and weights are updated. This process repeats until the coefficient changes fall below the configured tolerance or the maximum iteration limit is reached.

The convergence condition is:

$$
|\beta_{1,new}-\beta_{1,old}|<Tolerance
$$

and

$$
|\beta_{0,new}-\beta_{0,old}|<Tolerance
$$

Where:

- MaxI determines the maximum number of iterations.
- Tolerance determines the required coefficient stability.
- Epsilon prevents division by zero when calculating observation weights.

IRLS provides an iterative approximation to the LAD objective rather than a direct exact linear-programming solution.

## Regression Statistics

### Coefficient of Determination (R-Squared)

The indicator calculates the conventional squared-error R-Squared:

$$
R^2=1-\frac{SS_{res}}{SS_{tot}}
$$

The residual sum of squares is:

$$
SS_{res}=\sum_{i=1}^{N}(y_i-\hat{y}_i)^2
$$

The total sum of squares is:

$$
SS_{tot}=\sum_{i=1}^{N}(y_i-\bar{y})^2
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Coefficient of determination.}\\
SS_{res} &- \text{Residual sum of squares.}\\
SS_{tot} &- \text{Total sum of squares.}\\
\bar{y} &- \text{Mean observed applied price.}
\end{aligned}
$$

Although the regression coefficients are estimated using the LAD objective, R-Squared is calculated using squared residuals for conventional interpretation and comparability.

### Regression Residual

The regression residual is calculated using:

$$
e_i=y_i-\hat{y}_i
$$

Where:

$$
\begin{aligned}
e_i &- \text{Regression residual.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the LAD regression model.}
\end{aligned}
$$

### Regression Standard Error

The indicator calculates the conventional residual standard error:

$$
SE=\sqrt{\frac{SS_{res}}{N-2}}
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

This statistic uses squared residuals and is not the LAD objective function.

### Residual Standard Deviation

The residual standard deviation used for the regression channels is calculated using:

$$
STDV=\sqrt{\frac{SS_{res}}{N}}
$$

Where:

$$
\begin{aligned}
STDV &- \text{Standard deviation of the regression residuals.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The channel calculation therefore retains the conventional squared-residual dispersion measure, even though the regression coefficients are estimated using LAD.

## Regression Channels

The upper and lower regression channels are calculated using:

$$
UpperChannel=\hat{y}+(STDV\times M)
$$

$$
LowerChannel=\hat{y}-(STDV\times M)
$$

Where:

$$
\begin{aligned}
UpperChannel &- \text{Upper regression channel.}\\
LowerChannel &- \text{Lower regression channel.}\\
\hat{y} &- \text{Latest fitted regression value.}\\
STDV &- \text{Residual standard deviation.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.

## Forecast

The forecast is calculated by extending the LAD regression equation beyond the latest observation:

$$
Forecast=\beta_0+\beta_1(N-1+ForecastP)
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

The forecast represents a linear projection of the current LAD regression model and does not guarantee future price behaviour.

## Calculation Process

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Initialize the regression coefficients using an OLS estimate.
4. Calculate the predicted price for each observation using the regression equation.
5. Calculate the residual for each observation.
6. Calculate the IRLS weights using the absolute residuals and configured Epsilon.
7. Calculate the weighted regression slope and intercept.
8. Compare the updated coefficients against the previous coefficients.
9. Repeat the weighted regression process until convergence or the maximum iteration limit is reached.
10. Calculate the final regression residuals using the resulting coefficients.
11. Calculate the residual sum of squares and total sum of squares.
12. Calculate R-Squared using the conventional squared-error formula.
13. Calculate the regression standard error.
14. Calculate the residual standard deviation separately for the regression channels.
15. Calculate the upper and lower channels using the residual standard deviation and channel multiplier, when channel display is enabled.
16. Calculate the forecast by extending the regression equation.
17. Store the fitted regression values and channel values in their respective indicator buffers.
18. Display the forecast as a projected chart object.
19. Display the latest regression statistics in the on-chart statistics panel.
20. Repeat the calculations for each available rolling window.

## Usage Notes

- A positive slope indicates an upward linear relationship, while a negative slope indicates a downward linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- LAD regression is less sensitive to extreme observations than OLS because it minimizes absolute residuals rather than squared residuals.
- A higher R-Squared indicates that the fitted regression line explains a greater proportion of the observed price variation according to the conventional squared-error measure.
- R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the regression model's predicted value. A negative residual indicates that it is below.
- The regression coefficients are estimated by minimizing the sum of absolute residuals through an IRLS approximation.
- The IRLS algorithm begins with an OLS estimate and iteratively updates observation weights.
- Observations with smaller absolute residuals receive greater weights, while observations with larger absolute residuals receive smaller weights.
- Epsilon prevents excessively large weights when residuals approach zero.
- Increasing MaxI allows more iterations for the regression coefficients to stabilize, but may increase computational cost.
- Decreasing Tolerance makes the convergence condition stricter and may require more iterations.
- Reaching MaxI does not necessarily mean that the algorithm has converged.
- The regression standard error and channel standard deviation are calculated using squared residuals, not the LAD absolute-residual objective.
- The regression channels measure the dispersion of observed prices around the fitted regression line using the conventional residual standard deviation.
- Setting ShowChannels to false hides both channels without affecting the regression line, forecast, or regression statistics.
- The forecast represents a linear projection of the current regression model and does not guarantee future price behaviour.
- The fitted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted regression line.
- The statistics panel displays the latest regression statistics, including slope, intercept, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least 3.
- The forecast period must be greater than 0.
- MaxI, Tolerance, and Epsilon must be positive values.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Least Absolute Deviations (LAD) regression approximated through IRLS.
- The indicator uses a rolling-window calculation.

## Important

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

## Misc Information

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Least Absolute Deviations (LAD) using IRLS approximation
- Calculation type: Rolling Window
- Display: Main chart with optional STDV channels, on-chart statistics panel, and forecast projection