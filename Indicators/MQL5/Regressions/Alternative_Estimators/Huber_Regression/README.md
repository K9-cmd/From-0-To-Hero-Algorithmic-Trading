# Huber Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Huber Regression model using the selected applied price. It combines the regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, and forecast into a single indicator. Unlike Ordinary Least Squares (OLS), Huber Regression reduces the weight of observations with large residuals, making the fit less sensitive to price spikes. It also includes optional upper and lower regression channels calculated using the standard deviation of the regression residuals.

The indicator has 7 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.
- Delta: Huber threshold, expressed in multiples of the residual scale. Default: 1.345. Minimum: 0.001. Maximum: 10.0.
- MaxI: Maximum number of IRLS (Iteratively Reweighted Least Squares) iterations. Default: 20. Minimum: 1. Maximum: 1000.

The Huber Regression model is calculated using the following equation:

$$
\hat{y}_i = \beta_0 + \beta_1 x_i
$$

Where:

$$
\begin{aligned}
\hat{y}_i &- \text{Predicted price.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regression slope.}\\
x_i &- \text{Observation index (0 is the oldest candle, N-1 is the newest).}
\end{aligned}
$$

The initial estimate is the Ordinary Least Squares (OLS) solution:

$$
\beta_1 = \frac{\sum_{i=1}^{N}(x_i-\bar{x})(y_i-\bar{y})}{\sum_{i=1}^{N}(x_i-\bar{x})^2}, \qquad \beta_0 = \bar{y}-\beta_1\bar{x}
$$

At each iteration, the residual scale is estimated from the median of the absolute residuals:

$$
s = 1.4826 \times \operatorname{median}(|e_i|)
$$

Each observation then receives a Huber weight:

$$
u_i = \frac{|e_i|}{s}, \qquad w_i = \begin{cases} 1 & u_i \le \delta \\ \dfrac{\delta}{u_i} & u_i > \delta \end{cases}
$$

Where:

$$
\begin{aligned}
s &- \text{Robust residual scale.}\\
e_i &- \text{Residual from the current fit.}\\
w_i &- \text{Weight of the observation.}\\
\delta &- \text{Huber threshold (Delta).}
\end{aligned}
$$

The regression is refitted using weighted least squares:

$$
\bar{x}_w = \frac{\sum w_i x_i}{\sum w_i}, \qquad \bar{y}_w = \frac{\sum w_i y_i}{\sum w_i}
$$

$$
\beta_1 = \frac{\sum w_i(x_i-\bar{x}_w)(y_i-\bar{y}_w)}{\sum w_i(x_i-\bar{x}_w)^2}, \qquad \beta_0 = \bar{y}_w-\beta_1\bar{x}_w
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
\hat{y}_i &- \text{Predicted price from the Huber Regression model.}\\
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
\hat{y}_i &- \text{Predicted price from the Huber Regression model.}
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

The residual standard deviation used for the regression channels is calculated using:

$$
STDV = \sqrt{\frac{SS_{res}}{N}}
$$

Where:

$$
\begin{aligned}
STDV &- \text{Standard deviation of the regression residuals.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The upper and lower regression channels are calculated using:

$$
UpperChannel = \hat{y} + (STDV \times M)
$$

$$
LowerChannel = \hat{y} - (STDV \times M)
$$

Where:

$$
\begin{aligned}
UpperChannel &- \text{Upper regression channel.}\\
LowerChannel &- \text{Lower regression channel.}\\
\hat{y} &- \text{Latest fitted regression value.}\\
STDV &- \text{Standard deviation of the regression residuals.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

The forecast is calculated by extending the Huber Regression equation beyond the latest observation:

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
3. Calculate the initial slope and intercept using OLS.
4. Calculate the residuals from the current fit.
5. Estimate the residual scale from the median absolute residual.
6. Assign a Huber weight to each observation.
7. Refit the slope and intercept using weighted least squares.
8. Repeat the reweighting until the changes fall below `1e-12`, the scale or weighted sums become too small, or `MaxI` is reached.
9. Calculate the predicted price for each observation using the fitted regression equation.
10. Calculate the residual for each observation by subtracting its predicted price from its observed price.
11. Calculate the residual sum of squares and total sum of squares.
12. Calculate the coefficient of determination (R-Squared) using the residual and total sum of squares.
13. Calculate the regression standard error using the residual sum of squares and degrees of freedom.
14. Calculate the residual standard deviation separately for the regression channels.
15. Calculate the upper and lower channels using the residual standard deviation and channel multiplier, when channel display is enabled.
16. Calculate the forecast by extending the regression equation beyond the latest observation.
17. Store the fitted regression values and channel values in their respective indicator buffers.
18. Display the forecast as a projected chart object.
19. Display the latest regression statistics in the on-chart statistics panel.
20. Repeat the calculations for each available rolling window.

Usage notes:

- A positive slope indicates an upward linear relationship, while a negative slope indicates a downward linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- A smaller Delta down-weights more observations, while a larger Delta moves the fit closer to OLS.
- Down-weighted observations still influence the fit; they are not removed.
- A higher R-Squared indicates that the regression model explains a greater proportion of the observed price variation.
- R-Squared is calculated without weights, so it cannot exceed the OLS value and can be negative.
- The residual, standard error, and channels are calculated from unweighted residuals.
- R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the regression model's predicted value. A negative residual indicates that it is below.
- A lower standard error indicates that observed prices are generally closer to the fitted regression line.
- The standard error is expressed in the same units as the selected applied price. It uses the same residual-based formula as OLS and should be treated as a descriptive fit statistic.
- The regression channels measure the dispersion of observed prices around the fitted regression line using the standard deviation of the residuals.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression line, forecast, or statistics panel.
- The forecast represents a linear projection of the current Huber Regression model and does not guarantee future price behaviour.
- The fitted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted regression line.
- The statistics panel displays the latest slope, intercept, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least `3`.
- The forecast period must be greater than `0`.
- The channel multiplier must be greater than `0.0`.
- Delta must be between `0.001` and `10.0`.
- MaxI must be between `1` and `1000`.
- Higher lookback periods and iteration limits increase the calculation time.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator recalculates the rolling regression model for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Huber Regression (IRLS)
- Calculation type: Rolling Window
- Display: Main chart with optional STDV channels, on-chart statistics panel, and forecast projection