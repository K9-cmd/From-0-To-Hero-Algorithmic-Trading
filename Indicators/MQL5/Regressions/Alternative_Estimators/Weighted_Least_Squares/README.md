# Weighted Linear Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Weighted Least Squares (WLS) linear regression model using the selected applied price. It combines the weighted regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, and forecast into a single indicator. It also includes optional upper and lower regression channels calculated using the weighted standard deviation of the regression residuals.

The indicator has 5 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the weighted linear regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the weighted residual standard deviation. Default: 2.0.

The weighted linear regression model is calculated using the following equation:

$$
\hat{y}_i = \beta_0 + \beta_1 x_i
$$

Where:

$$
\begin{aligned}
\hat{y}_i &- \text{Predicted price.}\\
\beta_0 &- \text{Weighted regression intercept.}\\
\beta_1 &- \text{Weighted regression slope.}\\
x_i &- \text{Observation index.}
\end{aligned}
$$

The observation weights are assigned using linear recency weighting:

$$
w_j = N-j
$$

Where:

$$
\begin{aligned}
w_j &- \text{Observation weight.}\\
N &- \text{Selected lookback period.}\\
j &- \text{Observation position, starting at zero for the newest candle.}
\end{aligned}
$$

The newest observation receives the highest weight, while the oldest observation receives the lowest weight. This gives more recent prices greater influence on the regression model.

The weights are normalized using:

$$
w_j' = w_j \times \frac{2}{N+1}
$$

Where:

$$
\begin{aligned}
w_j' &- \text{Normalized observation weight.}\\
w_j &- \text{Original observation weight.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The normalization ensures that the sum of the weights equals the selected lookback period:

$$
\sum_{j=0}^{N-1}w_j'=N
$$

The weighted means are calculated using the following formulas:

$$
\bar{x}_w = \frac{\sum w_i'x_i}{\sum w_i'}
$$

$$
\bar{y}_w = \frac{\sum w_i'y_i}{\sum w_i'}
$$

Where:

$$
\begin{aligned}
\bar{x}_w &- \text{Weighted mean of the observation indices.}\\
\bar{y}_w &- \text{Weighted mean of the observed applied prices.}\\
w_i' &- \text{Normalized observation weight.}\\
x_i &- \text{Observation index.}\\
y_i &- \text{Observed applied price.}
\end{aligned}
$$

The weighted regression slope is calculated using:

$$
\beta_1 =
\frac{\sum w_i'(x_i-\bar{x}_w)(y_i-\bar{y}_w)}
{\sum w_i'(x_i-\bar{x}_w)^2}
$$

Where:

$$
\begin{aligned}
\beta_1 &- \text{Weighted regression slope.}\\
w_i' &- \text{Normalized observation weight.}\\
\bar{x}_w &- \text{Weighted mean of the observation indices.}\\
\bar{y}_w &- \text{Weighted mean of the observed applied prices.}\\
x_i &- \text{Observation index.}\\
y_i &- \text{Observed applied price.}
\end{aligned}
$$

The weighted regression intercept is calculated using:

$$
\beta_0 = \bar{y}_w-\beta_1\bar{x}_w
$$

Where:

$$
\begin{aligned}
\beta_0 &- \text{Weighted regression intercept.}\\
\bar{y}_w &- \text{Weighted mean of the observed applied prices.}\\
\beta_1 &- \text{Weighted regression slope.}\\
\bar{x}_w &- \text{Weighted mean of the observation indices.}
\end{aligned}
$$

The coefficient of determination (Weighted R-Squared) is calculated using:

$$
R_w^2 = 1-\frac{SS_{res,w}}{SS_{tot,w}}
$$

Where:

$$
\begin{aligned}
R_w^2 &- \text{Weighted coefficient of determination.}\\
SS_{res,w} &- \text{Weighted residual sum of squares.}\\
SS_{tot,w} &- \text{Weighted total sum of squares.}
\end{aligned}
$$

The weighted residual sum of squares is calculated using:

$$
SS_{res,w} = \sum_{i=1}^{N}w_i'(y_i-\hat{y}_i)^2
$$

The weighted total sum of squares is calculated using:

$$
SS_{tot,w} = \sum_{i=1}^{N}w_i'(y_i-\bar{y}_w)^2
$$

Where:

$$
\begin{aligned}
w_i' &- \text{Normalized observation weight.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the weighted regression line.}\\
\bar{y}_w &- \text{Weighted mean of the observed applied prices.}\\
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
\hat{y}_i &- \text{Predicted price from the weighted regression line.}
\end{aligned}
$$

The weighted regression standard error is calculated using:

$$
SE_w = \sqrt{\frac{SS_{res,w}}{N-2}}
$$

Where:

$$
\begin{aligned}
SE_w &- \text{Weighted regression residual scale.}\\
SS_{res,w} &- \text{Weighted residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Degrees of freedom used by the calculation.}
\end{aligned}
$$

The weighted residual standard deviation used for the regression channels is calculated using:

$$
STDV_w = \sqrt{\frac{SS_{res,w}}{N}}
$$

Where:

$$
\begin{aligned}
STDV_w &- \text{Weighted standard deviation of the regression residuals.}\\
SS_{res,w} &- \text{Weighted residual sum of squares.}\\
N &- \text{Selected lookback period.}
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
UpperChannel &- \text{Upper weighted regression channel.}\\
LowerChannel &- \text{Lower weighted regression channel.}\\
\hat{y} &- \text{Latest fitted weighted regression value.}\\
STDV_w &- \text{Weighted residual standard deviation.}\\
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
Forecast &- \text{Projected weighted regression value.}\\
\beta_0 &- \text{Weighted regression intercept.}\\
\beta_1 &- \text{Weighted regression slope.}\\
N &- \text{Selected lookback period.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Assign a linearly decreasing weight to each observation, giving newer candles greater influence.
4. Normalize the observation weights.
5. Calculate the weighted means of the observation indices and applied prices.
6. Calculate the weighted regression slope and intercept.
7. Calculate the predicted price for each observation using the weighted regression equation.
8. Calculate the residual for each observation by subtracting its predicted price from its observed price.
9. Calculate the weighted residual sum of squares and weighted total sum of squares.
10. Calculate the weighted coefficient of determination (R-Squared).
11. Calculate the weighted regression standard error using the weighted residual sum of squares and the selected degrees-of-freedom convention.
12. Calculate the weighted residual standard deviation separately for the regression channels.
13. Calculate the upper and lower channels using the weighted residual standard deviation and channel multiplier, when channel display is enabled.
14. Calculate the forecast by extending the weighted regression equation beyond the latest observation.
15. Store the fitted regression values and channel values in their respective indicator buffers.
16. Display the forecast as a projected chart object.
17. Display the latest weighted regression statistics in the on-chart statistics panel.
18. Repeat the calculations for each available rolling window.

Usage notes:

- A positive slope indicates an upward weighted linear relationship, while a negative slope indicates a downward weighted linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- Newer observations have greater influence on the regression model because they receive higher weights.
- A higher Weighted R-Squared indicates that the model explains a greater proportion of the weighted price variation.
- Weighted R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the weighted regression model's predicted value. A negative residual indicates that it is below.
- The weighted standard error is a descriptive weighted residual scale using the selected degrees-of-freedom convention, rather than a conventional inferential standard error for arbitrary recency weights.
- The weighted residual standard deviation is used to calculate the optional regression channels.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression line, forecast, or statistics panel.
- The forecast represents a linear projection of the current weighted regression model and does not guarantee future price behaviour.
- The fitted weighted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower weighted regression channels are displayed as optional lines around the fitted regression line.
- The statistics panel displays the latest weighted slope, intercept, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least `3`.
- The forecast period must be greater than `0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Weighted Least Squares (WLS) with linear recency weighting.
- The indicator recalculates the weighted regression model for each available rolling window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Weighted Least Squares (WLS)
- Weighting method: Linear recency weighting
- Calculation type: Rolling Window
- Display: Main chart with optional weighted STDV channels, on-chart statistics panel, and forecast projection