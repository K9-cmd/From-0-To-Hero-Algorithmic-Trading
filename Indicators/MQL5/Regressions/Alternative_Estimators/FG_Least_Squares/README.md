# Feasible Generalised Least Squares - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Feasible Generalised Least Squares (FGLS) regression model using the selected applied price. It combines the FGLS regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, forecast, and estimated AR(1) autocorrelation coefficient into a single indicator. It also includes optional upper and lower regression channels calculated using the standard deviation of the original regression residuals.

The indicator has 5 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.

The Feasible Generalised Least Squares model is calculated using the following equation:

$$
\hat{y}_t = \beta_0+\beta_1x_t
$$

Where:

$$
\begin{aligned}
\hat{y}_t &- \text{Predicted price.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
x_t &- \text{Observation index.}
\end{aligned}
$$

The indicator first calculates an initial Ordinary Least Squares regression to estimate the residuals:

$$
e_t=y_t-\hat{y}_t
$$

Where:

$$
\begin{aligned}
e_t &- \text{Initial OLS regression residual.}\\
y_t &- \text{Observed applied price.}\\
\hat{y}_t &- \text{Predicted price from the initial OLS regression.}
\end{aligned}
$$

The AR(1) autocorrelation coefficient is estimated using the following formula:

$$
\hat{\rho} =
\frac{\sum_{t=1}^{N-1}e_te_{t-1}}
{\sum_{t=1}^{N-1}e_t^2}
$$

Where:

$$
\begin{aligned}
\hat{\rho} &- \text{Estimated AR(1) autocorrelation coefficient.}\\
e_t &- \text{Current initial OLS residual.}\\
e_{t-1} &- \text{Previous initial OLS residual.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The estimated autocorrelation coefficient is constrained to the following range:

$$
-0.99 \leq \hat{\rho} \leq 0.99
$$

The indicator then applies a Prais-Winsten-style transformation to the original regression observations.

For the first observation, the transformation is:

$$
X_1^*=\sqrt{1-\hat{\rho}^2}X_1
$$

$$
Y_1^*=\sqrt{1-\hat{\rho}^2}Y_1
$$

For subsequent observations, the transformation is:

$$
X_t^*=X_t-\hat{\rho}X_{t-1}
$$

$$
Y_t^*=Y_t-\hat{\rho}Y_{t-1}
$$

Where:

$$
\begin{aligned}
X_t^* &- \text{Transformed independent variable.}\\
Y_t^* &- \text{Transformed dependent variable.}\\
X_t &- \text{Original observation index.}\\
Y_t &- \text{Original observed applied price.}\\
\hat{\rho} &- \text{Estimated AR(1) autocorrelation coefficient.}
\end{aligned}
$$

The transformed observations are then used to calculate the FGLS regression coefficients.

The regression intercept and slope are calculated using the following equations:

$$
\beta_0 =
\frac{
\left(\sum Z^2\right)\left(\sum ZY^*\right)
-
\left(\sum ZX^*\right)\left(\sum X^*Y^*\right)
}{
\left(\sum Z^2\right)\left(\sum X^{*2}\right)
-
\left(\sum ZX^*\right)^2
}
$$

$$
\beta_1 =
\frac{
\left(\sum Z^2\right)\left(\sum X^*Y^*\right)
-
\left(\sum ZX^*\right)\left(\sum ZY^*\right)
}{
\left(\sum Z^2\right)\left(\sum X^{*2}\right)
-
\left(\sum ZX^*\right)^2
}
$$

Where:

$$
\begin{aligned}
Z &- \text{Transformation scaling factor.}\\
X^* &- \text{Transformed independent variable.}\\
Y^* &- \text{Transformed dependent variable.}\\
\beta_0 &- \text{FGLS regression intercept.}\\
\beta_1 &- \text{FGLS regression slope.}
\end{aligned}
$$

The coefficient of determination (R-Squared) is calculated using the original price observations and the final FGLS regression coefficients:

$$
R^2=1-\frac{SS_{res}}{SS_{tot}}
$$

Where:

$$
SS_{res}=\sum_{t=1}^{N}(y_t-\hat{y}_t)^2
$$

$$
SS_{tot}=\sum_{t=1}^{N}(y_t-\bar{y})^2
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Coefficient of determination.}\\
SS_{res} &- \text{Original residual sum of squares.}\\
SS_{tot} &- \text{Original total sum of squares.}\\
y_t &- \text{Observed applied price.}\\
\hat{y}_t &- \text{Predicted price from the FGLS regression.}\\
\bar{y} &- \text{Mean of the observed applied prices.}
\end{aligned}
$$

The regression residual is calculated using:

$$
e_t=y_t-\hat{y}_t
$$

Where:

$$
\begin{aligned}
e_t &- \text{FGLS regression residual.}\\
y_t &- \text{Observed applied price.}\\
\hat{y}_t &- \text{Predicted price from the FGLS regression.}
\end{aligned}
$$

The standard error is calculated using the transformed regression residuals:

$$
SE=\sqrt{\frac{SS_{trans}}{N-2}}
$$

Where:

$$
\begin{aligned}
SE &- \text{FGLS regression standard error.}\\
SS_{trans} &- \text{Sum of squared transformed regression residuals.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Degrees of freedom.}
\end{aligned}
$$

The transformed residuals are calculated using the estimated AR(1) coefficient. The first residual is adjusted using the Prais-Winsten first-observation factor, while subsequent residuals are transformed using:

$$
e_t^*=e_t-\hat{\rho}e_{t-1}
$$

The upper and lower regression channels are calculated using the standard deviation of the original regression residuals:

$$
STDV=\sqrt{\frac{SS_{res}}{N}}
$$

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
STDV &- \text{Standard deviation of the original regression residuals.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

The forecast is calculated by extending the FGLS regression equation beyond the latest observation:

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

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Calculate an initial OLS regression over the selected lookback period.
3. Calculate the initial OLS regression residuals.
4. Estimate the AR(1) autocorrelation coefficient using adjacent residual observations.
5. Constrain the estimated autocorrelation coefficient to the range of -0.99 to 0.99.
6. Apply the Prais-Winsten-style transformation to the regression observations.
7. Calculate the transformed regression sums and final FGLS coefficients.
8. Calculate the predicted prices using the final FGLS regression equation.
9. Calculate the original regression residuals.
10. Calculate the original residual sum of squares and total sum of squares.
11. Calculate the coefficient of determination (R-Squared).
12. Calculate the transformed residuals using the estimated AR(1) coefficient.
13. Calculate the regression standard error using the transformed residual sum of squares and degrees of freedom.
14. Calculate the forecast by extending the FGLS regression equation beyond the latest observation.
15. Calculate the standard deviation of the original residuals for the regression channels.
16. Calculate the upper and lower channels using the residual standard deviation and channel multiplier, when channel display is enabled.
17. Store the fitted regression values and channel values in their respective indicator buffers.
18. Display the forecast as a projected chart object.
19. Display the latest regression statistics in the on-chart statistics panel.
20. Repeat the calculations for each available rolling window.

Usage notes:

- A positive slope indicates an upward linear relationship, while a negative slope indicates a downward linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- A higher R-Squared indicates that the regression model explains a greater proportion of the observed price variation.
- R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the regression model's predicted value. A negative residual indicates that it is below.
- The standard error measures the dispersion of the transformed regression residuals and is expressed in the same units as the selected applied price.
- The AR(1) Rho value represents the estimated first-order autocorrelation coefficient of the initial OLS residuals.
- A positive AR(1) coefficient indicates positive residual autocorrelation, while a negative value indicates negative residual autocorrelation.
- The Prais-Winsten-style transformation uses the estimated AR(1) coefficient to account for first-order residual autocorrelation.
- The initial OLS regression is used to estimate residual autocorrelation before calculating the final FGLS regression.
- The regression channels measure the dispersion of the original regression residuals around the fitted regression line.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression line, forecast, or statistics panel.
- The forecast represents a linear projection of the current FGLS regression model and does not guarantee future price behaviour.
- The fitted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted regression line.
- The statistics panel displays the latest slope, intercept, R-Squared, residual, standard error, forecast, and AR(1) Rho.
- The selected lookback period must be at least `3`.
- The forecast period must be greater than `0`.
- The channel multiplier must be greater than `0.0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Feasible Generalised Least Squares (FGLS) linear regression.
- The indicator estimates an AR(1) residual autocorrelation coefficient using an initial OLS regression.
- The indicator recalculates the regression model for each available rolling window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Feasible Generalised Least Squares (FGLS) linear regression
- Calculation type: Rolling Window with AR(1) Residual Autocorrelation Adjustment
- Display: Main chart with optional regression channels, on-chart statistics panel, and forecast projection