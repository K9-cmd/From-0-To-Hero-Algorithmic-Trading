# LOWESS / LOESS Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling LOWESS/LOESS regression model using the selected applied price. Unlike traditional Ordinary Least Squares (OLS) and global polynomial regression, LOWESS/LOESS fits locally weighted regression models across the selected lookback period. This allows the model to capture nonlinear relationships, changing curvature, and complex price structures while adapting to local price behaviour.

The indicator uses locally weighted polynomial regression with tricube distance weights and optional robust reweighting. The local regression estimates are combined to construct a smooth nonlinear regression curve.

The indicator calculates the coefficient of determination (R-Squared), residual, standard error, and forecast. It also includes optional upper and lower regression channels calculated using the root mean squared regression residual.

The indicator has 8 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the LOWESS/LOESS regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.
- Span: Determines the proportion of observations included in each local regression neighbourhood. Default: 0.30. Minimum: 0.05. Maximum: 1.0.
- RobustIter: Determines the number of robust reweighting iterations used to reduce the influence of outliers. Default: 2. Minimum: 0. Maximum: 10.

## LOWESS / LOESS Regression Model

LOWESS and LOESS are locally weighted regression techniques that estimate a nonlinear relationship by fitting a separate polynomial regression model around each observation.

Unlike global polynomial regression, which calculates one set of coefficients for the entire lookback period, LOWESS/LOESS calculates local regression estimates using neighbouring observations.

The general local polynomial regression equation is:

$$
\hat{y}(x_0)=\beta_0+\beta_1(x-x_0)+\beta_2(x-x_0)^2+\cdots+\beta_d(x-x_0)^d
$$

Where:

$$
\begin{aligned}
\hat{y}(x_0) &- \text{Estimated price at the target observation.}\\
\beta_0,\beta_1,\ldots,\beta_d &- \text{Locally estimated regression coefficients.}\\
x &- \text{Observation coordinate.}\\
x_0 &- \text{Target observation coordinate.}\\
d &- \text{Local polynomial degree.}
\end{aligned}
$$

The distinction between LOWESS and LOESS is primarily the degree of the local polynomial:

- LOWESS uses local linear regression (degree 1).
- LOESS commonly uses local quadratic regression (degree 2).

Both techniques produce nonlinear regression curves because the local coefficients are recalculated for each target observation.

## Normalized Observation Coordinates

The observation coordinates are normalized to the interval [-1, 1] using:

$$
x_i=1-\frac{2i}{N-1}
$$

Where:

$$
\begin{aligned}
x_i &- \text{Normalized observation coordinate.}\\
i &- \text{Observation index within the lookback period.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The newest observation receives a coordinate of +1, while the oldest observation receives a coordinate of -1.

Normalization provides a consistent coordinate system for calculating local distances and regression weights.

## Local Regression Neighbourhood

The number of observations included in each local regression is determined by the Span parameter:

$$
k=\lceil Span\times N\rceil
$$

Where:

$$
\begin{aligned}
k &- \text{Number of neighbouring observations.}\\
Span &- \text{Selected neighbourhood proportion.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The neighbourhood size is constrained to remain between 2 and N observations.

A smaller Span produces narrower local neighbourhoods, allowing the regression curve to react more quickly to local price changes.

A larger Span includes more observations in each local regression, producing a smoother curve with less sensitivity to individual price fluctuations.

## Tricube Distance Weighting

LOWESS/LOESS uses a tricube weighting function to assign greater importance to observations closer to the target observation.

The tricube weighting function is:

$$
w(u)=
\begin{cases}
(1-|u|^3)^3 & |u|<1\\
0 & |u|\geq1
\end{cases}
$$

Where:

$$
u=\frac{|x_i-x_0|}{h}
$$

And:

$$
\begin{aligned}
w(u) &- \text{Distance weight.}\\
x_i &- \text{Neighbour observation coordinate.}\\
x_0 &- \text{Target observation coordinate.}\\
h &- \text{Local neighbourhood bandwidth.}\\
u &- \text{Normalized distance.}
\end{aligned}
$$

The bandwidth is determined by the maximum distance between the target observation and the selected neighbourhood boundaries.

Observations closer to the target receive greater weights, while observations at or beyond the bandwidth receive zero distance weight.

## Robust Reweighting

In addition to distance weighting, the indicator supports robust reweighting to reduce the influence of outliers.

The robust weighting function uses a bisquare weight:

$$
w_r(e_i)=
\begin{cases}
(1-u_i^2)^2 & |u_i|<1\\
0 & |u_i|\geq1
\end{cases}
$$

Where:

$$
u_i=\frac{|e_i|}{6M}
$$

And:

$$
M=\operatorname{Median}(|e_1|,\ldots,|e_N|)
$$

Where:

$$
\begin{aligned}
w_r(e_i) &- \text{Robust residual weight.}\\
e_i &- \text{Regression residual.}\\
M &- \text{Median absolute residual.}\\
u_i &- \text{Normalized residual magnitude.}
\end{aligned}
$$

When the median absolute residual is sufficiently close to zero, the robust weighting function returns a weight of 1.0.

The final local regression weight combines the tricube distance weight and robust residual weight:

$$
w_i=w(u_i)\times w_r(e_i)
$$

Where:

$$
\begin{aligned}
w_i &- \text{Combined local regression weight.}\\
w(u_i) &- \text{Tricube distance weight.}\\
w_r(e_i) &- \text{Robust residual weight.}
\end{aligned}
$$

The robust reweighting process is repeated according to the RobustIter input.

During each iteration:

1. Calculate the local regression estimates for all observations.
2. Calculate the residuals between observed and fitted prices.
3. Calculate the median absolute residual.
4. Calculate updated robust weights for each observation.
5. Repeat the local regression calculations using the updated weights.

Increasing RobustIter can reduce the influence of unusually large residuals, making the fitted curve less sensitive to outlying observations.

Setting RobustIter to 0 disables robust reweighting and uses only tricube distance weighting.

## Weighted Local Linear Regression

The current LOWESS implementation uses a local linear regression model.

For each target observation, the local regression is expressed as:

$$
\hat{y}(x_0)=\beta_0+\beta_1(x-x_0)
$$

The local regression coefficients are calculated by minimizing the weighted least squares objective:

$$
\min_{\beta_0,\beta_1}
\sum_{i=1}^{N}w_i
\left[y_i-\beta_0-\beta_1(x_i-x_0)\right]^2
$$

Where:

$$
\begin{aligned}
y_i &- \text{Observed applied price.}\\
x_i &- \text{Normalized observation coordinate.}\\
x_0 &- \text{Target observation coordinate.}\\
w_i &- \text{Combined local regression weight.}\\
\beta_0 &- \text{Local intercept at the target coordinate.}\\
\beta_1 &- \text{Local slope.}
\end{aligned}
$$

The weighted sums are defined as:

$$
S_0=\sum_i w_i
$$

$$
S_1=\sum_i w_i(x_i-x_0)
$$

$$
S_2=\sum_i w_i(x_i-x_0)^2
$$

$$
T_0=\sum_i w_i y_i
$$

$$
T_1=\sum_i w_i(x_i-x_0)y_i
$$

The local regression coefficients are obtained using:

$$
\beta_0=
\frac{T_0S_2-T_1S_1}{S_0S_2-S_1^2}
$$

$$
\beta_1=
\frac{S_0T_1-S_1T_0}{S_0S_2-S_1^2}
$$

The fitted value at the target observation is:

$$
\hat{y}(x_0)=\beta_0
$$

The local slope is:

$$
Slope(x_0)=\beta_1
$$

The implementation validates the weighted regression denominator before calculating the coefficients to prevent invalid local regression results.

## Regression Statistics

The coefficient of determination (R-Squared) is calculated using:

$$
R^2=1-\frac{SS_{res}}{SS_{tot}}
$$

Where:

$$
SS_{res}=\sum_{i=1}^{N}(y_i-\hat{y}_i)^2
$$

$$
SS_{tot}=\sum_{i=1}^{N}(y_i-\bar{y})^2
$$

And:

$$
\bar{y}=\frac{1}{N}\sum_{i=1}^{N}y_i
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Coefficient of determination.}\\
SS_{res} &- \text{Residual sum of squares.}\\
SS_{tot} &- \text{Total sum of squares.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Locally fitted price.}\\
\bar{y} &- \text{Mean observed applied price.}
\end{aligned}
$$

The regression residual is expressed as the root mean squared residual:

$$
Residual=\sqrt{\frac{SS_{res}}{N}}
$$

The standard error is calculated using:

$$
SE=\sqrt{\frac{SS_{res}}{N-2}}
$$

Where:

$$
\begin{aligned}
SE &- \text{Estimated regression standard error.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Approximate residual degrees of freedom.}
\end{aligned}
$$

The N-2 adjustment is an approximation based on a local linear model. LOWESS does not have the same fixed global degrees of freedom as ordinary linear regression because its effective model complexity depends on the neighbourhood and weighting structure.

The R-Squared value is also a descriptive measure of the in-sample fit. A higher value does not necessarily indicate better forecasting performance.

## Regression Channels

The residual standard deviation used for the regression channels is:

$$
STDV=\sqrt{\frac{SS_{res}}{N}}
$$

The upper and lower regression channels are calculated using:

$$
UpperChannel=\hat{y}_{current}+(STDV\times M)
$$

$$
LowerChannel=\hat{y}_{current}-(STDV\times M)
$$

Where:

$$
\begin{aligned}
UpperChannel &- \text{Upper LOWESS regression channel.}\\
LowerChannel &- \text{Lower LOWESS regression channel.}\\
\hat{y}_{current} &- \text{Latest fitted LOWESS regression value.}\\
STDV &- \text{Root mean squared regression residual.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

Increasing ChannelMult widens the channels, while decreasing it narrows them.

The channels represent the dispersion of observed prices around the fitted local regression curve.

## Forecast

The forecast is calculated using the latest local regression value and its local slope.

The normalized coordinate increment per candle is:

$$
\Delta x=\frac{2}{N-1}
$$

The forecast coordinate displacement is:

$$
ForecastX=\frac{2\times ForecastP}{N-1}
$$

The forecast is calculated using:

$$
Forecast=\hat{y}_{current}+
Slope_{current}\times ForecastX
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected regression value.}\\
\hat{y}_{current} &- \text{Latest fitted regression value.}\\
Slope_{current} &- \text{Latest local regression slope.}\\
ForecastP &- \text{Number of periods ahead.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The forecast uses linear extrapolation of the latest local regression estimate. It does not perform a new LOWESS fit at a future observation.

Consequently, the forecast represents the projected local slope rather than a complete future nonlinear regression curve.

## Calculation Process

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Validate the retrieved prices.
3. Initialize the robust weights to 1.0.
4. Calculate the neighbourhood size using the Span parameter.
5. Determine the local neighbourhood and bandwidth for each target observation.
6. Calculate tricube distance weights for the neighbouring observations.
7. Combine the distance weights with the current robust weights.
8. Calculate the weighted local linear regression using the weighted sums.
9. Calculate the fitted value and local slope for each observation.
10. Calculate the residuals between observed and fitted prices.
11. Calculate the median absolute residual.
12. Update robust weights using the bisquare weighting function.
13. Repeat the robust reweighting process according to RobustIter.
14. Recalculate the final local regression estimates using the updated weights.
15. Store the fitted values and residuals.
16. Retrieve the latest fitted value and local slope.
17. Calculate the residual sum of squares and total sum of squares.
18. Calculate the coefficient of determination (R-Squared).
19. Calculate the regression residual using the root mean squared residual.
20. Calculate the approximate regression standard error.
21. Calculate the forecast using the latest local slope.
22. Calculate the upper and lower regression channels using the residual dispersion and channel multiplier, when channel display is enabled.
23. Store the fitted regression values and channel values in their respective indicator buffers.
24. Display the forecast as a projected chart object.
25. Display the latest regression statistics in the on-chart statistics panel.
26. Repeat the calculations for each available rolling window.

## Usage Notes

- LOWESS and LOESS are nonlinear regression techniques based on locally weighted polynomial regression.
- LOWESS uses local linear regression, while LOESS commonly uses local quadratic regression.
- The current implementation uses local linear regression.
- Each observation receives its own local regression estimate using a neighbourhood of surrounding observations.
- Unlike global polynomial regression, the local coefficients are not shared across the entire lookback period.
- A smaller Span produces a more reactive curve that can follow local price changes more closely.
- A larger Span produces a smoother curve that is less sensitive to short-term price fluctuations.
- Very small Span values can produce unstable local fits because fewer observations contribute to each estimate.
- RobustIter controls the number of robust reweighting passes.
- Setting RobustIter to 0 disables robust residual weighting.
- Increasing RobustIter reduces the influence of observations with unusually large residuals.
- Robust weighting does not guarantee that all market noise or outliers are removed.
- R-Squared measures the in-sample relationship between observed prices and fitted values. It should not be treated as a standalone measure of predictive accuracy.
- The regression residual measures the average magnitude of the unexplained price variation around the fitted local regression curve.
- The standard error is an approximate measure of residual dispersion because LOWESS has variable effective model complexity.
- The standard error and residual are expressed in the same units as the selected applied price.
- The regression channels measure price dispersion around the fitted local regression curve.
- Increasing ChannelMult widens the upper and lower channels, while decreasing it narrows them.
- Setting ShowChannels to false hides both channels without affecting the regression curve, forecast, or statistics panel.
- The forecast extrapolates the latest local linear regression slope. It does not calculate a future local regression model.
- The forecast can become less reliable over longer horizons, especially when price behaviour changes.
- The forecast does not guarantee future price behaviour.
- The fitted LOWESS regression curve is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted LOWESS regression curve.
- The statistics panel displays R-Squared, residual, standard error, forecast, current value, and current slope.
- The selected lookback period must be at least 3.
- The forecast period must be greater than 0.
- Span must be between 0.05 and 1.0.
- RobustIter must be between 0 and 10.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses locally weighted least squares with tricube distance weighting and optional bisquare robust reweighting.
- The indicator recalculates the rolling LOWESS regression model for each available window.
- The current endpoint regression uses the available observations in its neighbourhood, without requiring observations beyond the newest candle.

## Important

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

## Misc Information

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Locally Weighted Regression
- Regression type: LOWESS / LOESS
- Current local polynomial degree: 1 (LOWESS)
- Weighting method: Tricube distance weighting
- Robust weighting: Bisquare residual weighting
- Robust estimation: Iterative reweighting
- Calculation type: Rolling Window
- Neighbourhood selection: Configurable Span
- Display: Main chart with optional STDV channels, on-chart statistics panel, and forecast projection