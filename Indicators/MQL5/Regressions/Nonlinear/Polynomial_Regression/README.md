# Polynomial Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling polynomial regression model using the selected applied price. It extends traditional Ordinary Least Squares (OLS) linear regression by fitting a polynomial curve to the selected lookback period, allowing the model to capture nonlinear relationships, changing curvature, and more complex price structures.

The indicator calculates the polynomial coefficients, coefficient of determination (R-Squared), residual, standard error, and forecast. It also includes optional upper and lower regression channels calculated using the standard deviation of the polynomial regression residuals.

The indicator has 7 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the polynomial regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMultiplier: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.
- Degree: Determines the degree of the polynomial regression model. Default: 2. Minimum: 1. Maximum: 5.

The polynomial regression model is calculated using the following equation:

$$
\hat{y}_i = \beta_0+\beta_1x_i+\beta_2x_i^2+\cdots+\beta_dx_i^d
$$

Where:

$$
\begin{aligned}
\hat{y}_i &- \text{Predicted price.}\\
\beta_0 &- \text{Polynomial intercept.}\\
\beta_1,\beta_2,\ldots,\beta_d &- \text{Polynomial regression coefficients.}\\
x_i &- \text{Normalized observation coordinate.}\\
d &- \text{Selected polynomial degree.}
\end{aligned}
$$

The polynomial degree determines the maximum power of the independent variable used in the regression model.

For example:

Degree 1:

$$
\hat{y}=\beta_0+\beta_1x
$$

Degree 2:

$$
\hat{y}=\beta_0+\beta_1x+\beta_2x^2
$$

Degree 3:

$$
\hat{y}=\beta_0+\beta_1x+\beta_2x^2+\beta_3x^3
$$

Degree 4:

$$
\hat{y}=\beta_0+\beta_1x+\beta_2x^2+\beta_3x^3+\beta_4x^4
$$

Degree 5:

$$
\hat{y}=\beta_0+\beta_1x+\beta_2x^2+\beta_3x^3+\beta_4x^4+\beta_5x^5
$$

Where:

$$
\begin{aligned}
d &- \text{Polynomial degree.}\\
\beta_j &- \text{Coefficient associated with polynomial power }j.\\
x &- \text{Normalized observation coordinate.}
\end{aligned}
$$

The observation coordinates are normalized to the interval [-1, 1] using the following formula:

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

Normalization reduces the magnitude of the polynomial powers and improves numerical stability when calculating higher-degree polynomial models.

The polynomial coefficients are calculated by constructing a design matrix:

$$
A=
\begin{bmatrix}
1 & x_1 & x_1^2 & \cdots & x_1^d\\
1 & x_2 & x_2^2 & \cdots & x_2^d\\
\vdots & \vdots & \vdots & \ddots & \vdots\\
1 & x_N & x_N^2 & \cdots & x_N^d
\end{bmatrix}
$$

The observed applied prices are represented by:

$$
Y=
\begin{bmatrix}
y_1\\
y_2\\
\vdots\\
y_N
\end{bmatrix}
$$

The regression coefficients are obtained by solving the least squares system:

$$
\min_{\beta}\|A\beta-Y\|_2^2
$$

The design matrix is decomposed using Householder QR decomposition:

$$
A=QR
$$

Where:

$$
\begin{aligned}
A &- \text{Polynomial design matrix.}\\
Q &- \text{Orthogonal matrix.}\\
R &- \text{Upper triangular matrix.}
\end{aligned}
$$

The least squares problem is subsequently transformed into:

$$
R\beta=Q^TY
$$

The polynomial coefficients are obtained through back substitution:

$$
\beta=R^{-1}Q^TY
$$

Where:

$$
\begin{aligned}
\beta &- \text{Vector of polynomial coefficients.}\\
Q^T &- \text{Transpose of the orthogonal matrix.}\\
R &- \text{Upper triangular matrix.}
\end{aligned}
$$

Householder QR decomposition is used instead of directly solving the normal equations. This improves numerical stability by avoiding the condition-number deterioration associated with forming the matrix product \(A^TA\), particularly when using higher polynomial degrees.

The coefficient of determination (R-Squared) is calculated using:

$$
R^2=1-\frac{SS_{res}}{SS_{tot}}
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
SS_{res}=\sum_{i=1}^{N}(y_i-\hat{y}_i)^2
$$

The total sum of squares is calculated using:

$$
SS_{tot}=\sum_{i=1}^{N}(y_i-\bar{y})^2
$$

Where:

$$
\begin{aligned}
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the polynomial regression model.}\\
\bar{y} &- \text{Mean observed applied price.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The regression residual is calculated using:

$$
e_i=y_i-\hat{y}_i
$$

Where:

$$
\begin{aligned}
e_i &- \text{Polynomial regression residual.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the polynomial regression model.}
\end{aligned}
$$

The regression residual is expressed as the root mean squared residual:

$$
Residual=\sqrt{\frac{SS_{res}}{N}}
$$

The regression standard error is calculated using:

$$
SE=\sqrt{\frac{SS_{res}}{N-d-1}}
$$

Where:

$$
\begin{aligned}
SE &- \text{Regression standard error.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
d &- \text{Selected polynomial degree.}\\
N-d-1 &- \text{Residual degrees of freedom.}
\end{aligned}
$$

The residual standard deviation used for the regression channels is calculated using:

$$
STDV=\sqrt{\frac{SS_{res}}{N}}
$$

Where:

$$
\begin{aligned}
STDV &- \text{Standard deviation of the polynomial regression residuals.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}
\end{aligned}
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
UpperChannel &- \text{Upper polynomial regression channel.}\\
LowerChannel &- \text{Lower polynomial regression channel.}\\
\hat{y}_{current} &- \text{Latest fitted polynomial regression value.}\\
STDV &- \text{Standard deviation of the regression residuals.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

The forecast is calculated by evaluating the polynomial equation beyond the latest observation:

$$
Forecast=\sum_{j=0}^{d}\beta_j
\left(1+\frac{2\times ForecastP}{N-1}\right)^j
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected polynomial regression value.}\\
\beta_j &- \text{Polynomial coefficient for power }j.\\
d &- \text{Selected polynomial degree.}\\
N &- \text{Selected lookback period.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Normalize the observation coordinates to the interval [-1, 1].
3. Construct the polynomial design matrix using the selected polynomial degree.
4. Validate the retrieved prices and design matrix before performing the regression calculation.
5. Apply Householder QR decomposition to transform the design matrix into an upper triangular system.
6. Transform the observed price vector using the orthogonal matrix transformations.
7. Solve the resulting upper triangular system through back substitution to obtain the polynomial coefficients.
8. Calculate the predicted price for each observation using the polynomial regression equation.
9. Calculate the residual for each observation by subtracting its predicted price from its observed price.
10. Calculate the residual sum of squares and total sum of squares.
11. Calculate the coefficient of determination (R-Squared) using the residual and total sum of squares.
12. Calculate the regression residual using the root mean squared residual.
13. Calculate the regression standard error using the residual sum of squares and polynomial degrees of freedom.
14. Calculate the residual standard deviation separately for the regression channels.
15. Calculate the upper and lower channels using the residual standard deviation and channel multiplier, when channel display is enabled.
16. Calculate the forecast by evaluating the polynomial equation beyond the latest observation.
17. Store the fitted polynomial regression values and channel values in their respective indicator buffers.
18. Display the forecast as a projected chart object.
19. Display the latest polynomial regression statistics in the on-chart statistics panel.
20. Repeat the calculations for each available rolling window.

Usage notes:

- The polynomial degree determines the complexity and flexibility of the fitted regression curve.
- Degree 1 produces a linear regression model and is mathematically equivalent to ordinary least squares linear regression when using the same observations and fitting objective.
- Degree 2 produces a quadratic curve capable of representing basic curvature and acceleration or deceleration in price movement.
- Degree 3 introduces additional flexibility for modelling more complex changes in curvature.
- Degree 4 and Degree 5 allow increasingly complex nonlinear relationships to be represented within the selected lookback period.
- Higher polynomial degrees provide greater flexibility but can also fit temporary price fluctuations and noise rather than persistent market structure.
- A higher R-Squared does not necessarily indicate better forecasting performance. Increasing the polynomial degree can improve historical fit without improving future predictions.
- The polynomial regression coefficients describe the fitted curve in normalized coordinates. They should not be interpreted directly as the slope and intercept of a conventional linear regression using raw observation indices.
- The newest observation corresponds to normalized coordinate +1, while the oldest corresponds to -1.
- A positive or negative first-order coefficient does not independently describe the overall direction of a higher-degree polynomial curve. The local derivative and fitted values determine its behaviour.
- The regression residual measures the average magnitude of the unexplained price variation around the fitted polynomial curve.
- A lower residual indicates that observed prices are generally closer to the fitted polynomial curve.
- The standard error accounts for the number of fitted polynomial coefficients through its degrees-of-freedom adjustment.
- The standard error is expressed in the same units as the selected applied price.
- The regression channels measure the dispersion of observed prices around the fitted polynomial curve using the standard deviation of the residuals.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression curve, forecast, or statistics panel.
- The forecast evaluates the current polynomial model beyond the latest observation. Higher-degree polynomial extrapolation can become unstable, particularly over longer forecast horizons.
- The forecast does not guarantee future price behaviour.
- The fitted polynomial regression curve is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted polynomial regression curve.
- The statistics panel displays the selected polynomial degree, R-Squared, residual, standard error, and forecast.
- The selected polynomial degree must be between `1` and `5`.
- The selected lookback period must be greater than `Degree + 1`, ensuring sufficient observations for the regression and a positive residual degrees-of-freedom denominator.
- The forecast period must be greater than `0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses polynomial least squares regression solved through Householder QR decomposition.
- The indicator recalculates the rolling polynomial regression model for each available window.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Polynomial Least Squares Regression
- Numerical solver: Householder QR Decomposition
- Calculation type: Rolling Window
- Polynomial degree: Configurable, 1–5
- Display: Main chart with optional STDV channels, on-chart statistics panel, and forecast projection