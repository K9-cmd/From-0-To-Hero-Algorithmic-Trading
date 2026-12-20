# Lasso Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Lasso Regression model using the selected applied price. It combines the regularised regression slope, intercept, coefficient of determination (R-Squared), residual, standard error, and forecast into a single indicator. Unlike Ordinary Least Squares (OLS), Lasso Regression introduces an L1 regularisation parameter (Lambda) that penalises the absolute magnitude of the regression slope. Through soft-thresholding, Lasso can progressively shrink the slope towards zero and eliminate the regression coefficient entirely. It also includes optional upper and lower regression channels calculated using the standard deviation of the regression residuals.

The indicator has 6 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the Lasso Regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.
- Lambda: Determines the regularisation strength applied to the regression slope. Default: 1.0. Minimum: 0.0. Maximum: 100000.0.

The Lasso Regression model is calculated using the following equation:

$$
\hat{y}_i = \beta_0 + \beta_1 x_i
$$

Where:

$$
\begin{aligned}
\hat{y}_i &- \text{Predicted price.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regularised regression slope.}\\
x_i &- \text{Observation index.}
\end{aligned}
$$

The regression slope is calculated using the Lasso soft-thresholding formula:

$$
\beta_1 =
\frac{
\operatorname{sign}(S_{xy})
\max\left(|S_{xy}|-\frac{\lambda}{2},0\right)
}{S_{xx}}
$$

Where:

$$
\begin{aligned}
\beta_1 &- \text{Regularised regression slope.}\\
S_{xy} &- \text{Sum of cross-products between centred X and Y.}\\
S_{xx} &- \text{Sum of squared deviations of X from its mean.}\\
\lambda &- \text{Regularisation parameter (Lambda).}\\
\operatorname{sign}(S_{xy}) &- \text{Sign of the centred cross-product sum.}
\end{aligned}
$$

The centred cross-product sum is calculated using:

$$
S_{xy} =
\sum_{i=1}^{N}(x_i-\bar{x})(y_i-\bar{y})
$$

The centred sum of squares is calculated using:

$$
S_{xx} =
\sum_{i=1}^{N}(x_i-\bar{x})^2
$$

Where:

$$
\begin{aligned}
x_i &- \text{Observation index.}\\
y_i &- \text{Observed applied price.}\\
\bar{x} &- \text{Mean observation index.}\\
\bar{y} &- \text{Mean observed applied price.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The regression intercept is calculated using the following formula:

$$
\beta_0 = \bar{y}-\beta_1\bar{x}
$$

Where:

$$
\begin{aligned}
\beta_0 &- \text{Regression intercept.}\\
\bar{y} &- \text{Mean observed applied price.}\\
\beta_1 &- \text{Regularised regression slope.}\\
\bar{x} &- \text{Mean observation index.}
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
\hat{y}_i &- \text{Predicted price from the Lasso Regression model.}\\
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
\hat{y}_i &- \text{Predicted price from the Lasso Regression model.}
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

The forecast is calculated by extending the Lasso Regression equation beyond the latest observation:

$$
Forecast = \beta_0+\beta_1(N-1+ForecastP)
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected regression value.}\\
\beta_0 &- \text{Regression intercept.}\\
\beta_1 &- \text{Regularised regression slope.}\\
N &- \text{Selected lookback period.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Assign an observation index to each price within the selected lookback period.
3. Calculate the mean observation index and mean applied price.
4. Calculate the centred sum of squares (Sxx) and centred cross-product sum (Sxy).
5. Calculate the Lasso soft-thresholding value using Lambda divided by two.
6. Apply the soft-thresholding operation to the centred cross-product sum.
7. Calculate the regularised Lasso Regression slope using the adjusted cross-product sum and Sxx.
8. Calculate the regression intercept using the mean applied price and mean observation index.
9. Calculate the predicted price for each observation using the Lasso Regression equation.
10. Calculate the residual for each observation by subtracting its predicted price from its observed price.
11. Calculate the residual sum of squares and total sum of squares.
12. Calculate the coefficient of determination (R-Squared) using the residual and total sum of squares.
13. Calculate the regression standard error using the residual sum of squares and degrees of freedom.
14. Calculate the residual standard deviation separately for the regression channels.
15. Calculate the upper and lower channels using the residual standard deviation and channel multiplier, when channel display is enabled.
16. Calculate the forecast by extending the Lasso Regression equation beyond the latest observation.
17. Store the fitted regression values and channel values in their respective indicator buffers.
18. Display the forecast as a projected chart object.
19. Display the latest regression statistics in the on-chart statistics panel.
20. Repeat the calculations for each available rolling window.

Usage notes:

- A positive slope indicates an upward linear relationship, while a negative slope indicates a downward linear relationship.
- The intercept represents the estimated price when the observation index is equal to zero.
- Lambda controls the strength of the L1 regularisation applied to the regression slope.
- Increasing Lambda progressively shrinks the absolute regression slope towards zero.
- Unlike Ridge Regression, Lasso can eliminate the regression coefficient entirely through soft-thresholding, resulting in an exactly zero slope.
- When the slope becomes zero, the fitted regression line becomes horizontal and predicts the mean applied price across the selected lookback period.
- Setting Lambda to `0.0` removes the regularisation penalty and reproduces the OLS slope calculation.
- The slope becomes zero when the absolute centred cross-product sum (Sxy) is less than or equal to half of Lambda.
- Lambda is scale-dependent and its effect depends on the magnitude of the centred cross-product sum (Sxy).
- The intercept is not penalised by Lambda.
- A higher R-Squared indicates that the regression model explains a greater proportion of the observed price variation.
- Unlike conventional OLS, Lasso Regression does not guarantee a non-negative R-Squared. Regularisation can produce a fitted line with a higher residual sum of squares than the OLS model.
- R-Squared does not measure trend direction or guarantee forecast accuracy.
- A positive residual indicates that the observed price is above the regression model's predicted value. A negative residual indicates that it is below.
- A lower standard error indicates that observed prices are generally closer to the fitted regression line.
- The standard error is expressed in the same units as the selected applied price. It is calculated using the same residual-based formula as the original OLS indicator and should be treated as a descriptive fit statistic rather than an OLS-based inferential estimate.
- The regression channels measure the dispersion of observed prices around the fitted regression line using the standard deviation of the residuals.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression line, forecast, or statistics panel.
- The forecast represents a linear projection of the current Lasso Regression model and does not guarantee future price behaviour.
- The fitted regression line is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted regression line.
- The statistics panel displays the latest slope, intercept, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least `3`.
- The forecast period must be greater than `0`.
- Lambda must be between `0.0` and `100000.0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses Lasso Regression with a single predictor and an unpenalised intercept.
- The indicator recalculates the rolling regression model for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Lasso Regression (L1 regularisation)
- Calculation type: Rolling Window
- Display: Main chart with optional STDV channels, on-chart statistics panel, and forecast projection