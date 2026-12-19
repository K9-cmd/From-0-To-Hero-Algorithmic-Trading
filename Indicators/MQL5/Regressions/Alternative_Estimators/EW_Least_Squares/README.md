# Exponentially Weighted Linear Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Exponentially Weighted Linear Regression (EWLS) model using the selected applied price. It combines the exponentially weighted regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, and forecast into a single indicator. It also includes optional upper and lower regression channels calculated using the weighted standard deviation of the regression residuals.

The indicator has 6 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the linear regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the weighted residual standard deviation. Default: 2.0.
- LambdaC: Determines the exponential decay factor used to calculate observation weights. Default: 0.94. Minimum: Greater than 0.0. Maximum: Less than 1.0.

The Exponentially Weighted Linear Regression model is calculated using the following equation:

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

The observation weights are calculated using exponential decay:

$$
w_j = \lambda^j
$$

Where:

$$
\begin{aligned}
w_j &- \text{Observation weight.}\\
\lambda &- \text{Exponential decay factor.}\\
j &- \text{Observation age index, where 0 represents the most recent observation.}
\end{aligned}
$$

The observation weights are normalized using the following formula:

$$
w_j^* =
w_j \times
\frac{N(1-\lambda)}{1-\lambda^N}
$$

Where:

$$
\begin{aligned}
w_j^* &- \text{Normalized observation weight.}\\
w_j &- \text{Original exponential observation weight.}\\
N &- \text{Selected lookback period.}\\
\lambda &- \text{Exponential decay factor.}
\end{aligned}
$$

The normalization factor ensures that the sum of the observation weights equals the selected lookback period.

The weighted means of the observation indices and applied prices are calculated using the following formulas:

$$
\bar{x}{w} = \frac{\sum{j=0}^{N-1} w_{j}^{} x_{j}}{\sum_{j=0}^{N-1} w_{j}^{}}
$$

$$
\bar{y}{w} = \frac{\sum{j=0}^{N-1} w_{j}^{} y_{j}}{\sum_{j=0}^{N-1} w_{j}^{}}
$$

Where:

$$
\begin{aligned}
\bar{x}_w &- \text{Weighted mean of observation indices.}\\
\bar{y}_w &- \text{Weighted mean of applied prices.}\\
w_j^* &- \text{Normalized observation weight.}\\
x_j &- \text{Observation index.}\\
y_j &- \text{Observed applied price.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The regression slope is calculated using the following formula:

$$
\beta_{1} = \frac{\sum_{j=0}^{N-1} w_{j}^{}(x_{j}-\bar{x}{w})(y{j}-\bar{y}{w})}{\sum{j=0}^{N-1} w_{j}^{}(x_{j}-\bar{x}_{w})^{2}}
$$

Where:

$$
\begin{aligned}
\beta_1 &- \text{Exponentially weighted regression slope.}\\
w_j^* &- \text{Normalized observation weight.}\\
x_j &- \text{Observation index.}\\
y_j &- \text{Observed applied price.}\\
\bar{x}_w &- \text{Weighted mean of observation indices.}\\
\bar{y}_w &- \text{Weighted mean of applied prices.}
\end{aligned}
$$

The regression intercept is calculated using the following formula:

$$
\beta_0 = \bar{y}_w-\beta_1\bar{x}_w
$$

Where:

$$
\begin{aligned}
\beta_0 &- \text{Regression intercept.}\\
\bar{y}_w &- \text{Weighted mean of applied prices.}\\
\beta_1 &- \text{Regression slope.}\\
\bar{x}_w &- \text{Weighted mean of observation indices.}
\end{aligned}
$$

The coefficient of determination (R-Squared) is calculated using the weighted residual and total sum of squares:

$$
R^2 = 1-\frac{SS_{res,w}}{SS_{tot,w}}
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Weighted coefficient of determination.}\\
SS_{res,w} &- \text{Weighted residual sum of squares.}\\
SS_{tot,w} &- \text{Weighted total sum of squares.}
\end{aligned}
$$

The weighted residual sum of squares is calculated using:

$$
SS_{res,w} =
\sum_{j=0}^{N-1}w_j^*(y_j-\hat{y}_j)^2
$$

The weighted total sum of squares is calculated using:

$$
SS_{tot,w} =
\sum_{j=0}^{N-1}w_j^*(y_j-\bar{y}_w)^2
$$

Where:

$$
\begin{aligned}
y_j &- \text{Observed applied price.}\\
\hat{y}_j &- \text{Predicted price from the regression line.}\\
\bar{y}_w &- \text{Weighted mean of applied prices.}\\
w_j^* &- \text{Normalized observation weight.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The regression residual is calculated using:

$$
e_j = y_j-\hat{y}_j
$$

Where:

$$
\begin{aligned}
e_j &- \text{Regression residual.}\\
y_j &- \text{Observed applied price.}\\
\hat{y}_j &- \text{Predicted price from the regression line.}
\end{aligned}
$$

The weighted regression standard error is calculated using:

$$
SE_w = \sqrt{\frac{SS_{res,w}}{N-2}}
$$

Where:

$$
\begin{aligned}
SE_w &- \text{Weighted regression standard error.}\\
SS_{res,w} &- \text{Weighted residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Degrees of freedom.}
\end{aligned}
$$

The weighted residual standard deviation used for the regression channels is calculated using:

$$
STDV_w = \sqrt{\frac{SS_{res,w}}{\sum_{j=0}^{N-1}w_j^*}}
$$

Where:

$$
\begin{aligned}
STDV_w &- \text{Weighted standard deviation of regression residuals.}\\
SS_{res,w} &- \text{Weighted residual sum of squares.}\\
w_j^* &- \text{Normalized observation weight.}
\end{aligned}
$$

The upper and lower regression channels are calculated using:

$$
UpperChannel = \hat{y} + (STDV_w \times M)
$$

$$
LowerChannel = \hat{y} - (STDV_w \times M)
$$

Where:

$$
\begin{aligned}
UpperChannel &- \text{Upper regression channel.}\\
LowerChannel &- \text{Lower regression channel.}\\
\hat{y} &- \text{Latest fitted regression value.}\\
STDV_w &- \text{Weighted standard deviation of regression residuals.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

The forecast is calculated by extending the weighted regression equation beyond the latest observation:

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
2. Assign an observation index to each price within the selected lookback period, with the most recent observation assigned index 0 for weighting purposes.
3. Calculate the exponential observation weights using the selected Lambda value.
4. Normalize the observation weights so their sum equals the selected lookback period.
5. Calculate the weighted means of the observation indices and applied prices.
6. Calculate the weighted regression slope using the weighted covariance and weighted variance.
7. Calculate the regression intercept using the weighted means and regression slope.
8. Calculate the predicted price for each observation using the weighted regression equation.
9. Calculate the residual for each observation by subtracting its predicted price from its observed price.
10. Calculate the weighted residual sum of squares and weighted total sum of squares.
11. Calculate the weighted coefficient of determination (R-Squared).
12. Calculate the weighted regression standard error using the weighted residual sum of squares and degrees of freedom.
13. Calculate the weighted residual standard deviation separately for the regression channels.
14. Calculate the upper and lower channels using the weighted residual standard deviation and channel multiplier, when channel display is enabled.
15. Calculate the forecast by extending the weighted regression equation beyond the latest observation.
16. Store the fitted regression values and channel values in their respective indicator buffers.
17. Display the forecast as a projected chart object.
18. Display the latest regression statistics in the on-chart statistics panel.
19. Repeat the calculations for each available rolling window.

Usage notes:

- A positive slope indicates an upward linear relationship, while a negative slope indicates a downward linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- A higher R-Squared indicates that the weighted regression model explains a greater proportion of the weighted observed price variation.
- R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the regression model's predicted value. A negative residual indicates that it is below.
- A lower standard error indicates that observed prices are generally closer to the weighted regression line, taking observation weights into account.
- The standard error is expressed in the same units as the selected applied price.
- The regression channels measure the weighted dispersion of observed prices around the fitted regression line using the weighted standard deviation of the residuals.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression line, forecast, or statistics panel.
- A lower Lambda value produces faster exponential decay, increasing the relative importance of the most recent observations.
- A higher Lambda value produces slower exponential decay, distributing importance more evenly across the selected lookback period.
- Lambda must be greater than `0.0` and less than `1.0`.
- The forecast represents a linear projection of the current weighted regression model and does not guarantee future price behaviour.
- The fitted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted regression line.
- The statistics panel displays the latest slope, intercept, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least `3`.
- The forecast period must be greater than `0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Exponentially Weighted Least Squares (EWLS) linear regression.
- The indicator uses normalized exponential observation weights.
- The indicator recalculates the weighted regression model for each available rolling window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Exponentially Weighted Least Squares (EWLS) linear regression
- Calculation type: Rolling Window with Exponential Observation Weighting
- Display: Main chart with optional weighted STDV channels, on-chart statistics panel, and forecast projection