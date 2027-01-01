# Exponential Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Exponential Regression model using the selected applied price. Unlike traditional Ordinary Least Squares (OLS) and polynomial regression, Exponential Regression models price behaviour using an exponential function. This allows the model to capture growth and decay patterns where price changes proportionally rather than by a constant absolute amount.

The indicator transforms the observed applied prices using the natural logarithm and performs ordinary least squares regression in logarithmic price space. The resulting coefficients are then transformed back into price space to reconstruct the fitted exponential regression curve.

The indicator calculates the exponential regression coefficients, coefficient of determination (R-Squared), residual, standard error, current fitted value, current slope, and forecast. It also includes optional upper and lower regression channels calculated using the standard error of the fitted model.

The indicator has 5 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the Exponential Regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the regression standard error. Default: 2.0.

The Exponential Regression model is calculated using the following equation:

$$
\hat{y}(x)=ae^{bx}
$$

Where:

$$
\begin{aligned}
\hat{y}(x) &- \text{Predicted price at coordinate }x.\\
a &- \text{Exponential scale coefficient.}\\
b &- \text{Exponential growth or decay coefficient.}\\
e &- \text{Euler's number.}\\
x &- \text{Normalized observation coordinate.}
\end{aligned}
$$

The exponential model is transformed into a linear regression equation by applying the natural logarithm to both sides:

$$
\ln(\hat{y}(x))=\ln(a)+bx
$$

The transformed regression equation is represented as:

$$
z(x)=\beta_0+\beta_1x
$$

Where:

$$
\begin{aligned}
z(x) &- \text{Natural logarithm of the predicted price.}\\
\beta_0 &- \text{Logarithmic intercept coefficient.}\\
\beta_1 &- \text{Exponential growth or decay coefficient.}\\
x &- \text{Normalized observation coordinate.}
\end{aligned}
$$

The original exponential coefficients are recovered through:

$$
a=e^{\beta_0}
$$

$$
b=\beta_1
$$

The fitted price is reconstructed using:

$$
\hat{y}(x)=e^{\beta_0+\beta_1x}
$$

The coefficient \(\beta_0\) determines the logarithmic intercept, while \(\beta_1\) determines the exponential growth or decay rate.

A positive \(\beta_1\) produces an increasing exponential curve, while a negative \(\beta_1\) produces a decreasing exponential curve. A coefficient close to zero produces a relatively flat fitted curve.

The observed applied prices must be strictly positive because the natural logarithm is undefined for zero and negative values.

The observation coordinates are normalized to the interval [0, 1] using the following formula:

$$
x_i=\frac{N-1-i}{N-1}
$$

Where:

$$
\begin{aligned}
x_i &- \text{Normalized observation coordinate.}\\
i &- \text{Observation index within the lookback period.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The newest observation receives a coordinate of 1, while the oldest observation receives a coordinate of 0.

Normalization provides a consistent coordinate range for constructing and evaluating the exponential regression model, independently of the selected lookback period.

The logarithmic applied prices are represented by:

$$
z_i=\ln(y_i)
$$

Where:

$$
\begin{aligned}
z_i &- \text{Logarithmically transformed applied price.}\\
y_i &- \text{Observed applied price.}
\end{aligned}
$$

The exponential regression design matrix is constructed as:

$$
A=
\begin{bmatrix}
1&x_1\\
1&x_2\\
\vdots&\vdots\\
1&x_N
\end{bmatrix}
$$

The transformed observed price vector is represented by:

$$
Z=
\begin{bmatrix}
z_1\\
z_2\\
\vdots\\
z_N
\end{bmatrix}
$$

The regression coefficients are obtained by solving the least squares system:

$$
\min_{\beta}\|A\beta-Z\|_2^2
$$

Where:

$$
\beta=
\begin{bmatrix}
\beta_0\\
\beta_1
\end{bmatrix}
$$

The design matrix is decomposed using Householder QR decomposition:

$$
A=QR
$$

Where:

$$
\begin{aligned}
A &- \text{Exponential regression design matrix.}\\
Q &- \text{Orthogonal matrix.}\\
R &- \text{Upper triangular matrix.}
\end{aligned}
$$

The least squares problem is subsequently transformed into:

$$
R\beta=Q^TZ
$$

The regression coefficients are obtained through back substitution:

$$
\beta=R^{-1}Q^TZ
$$

Householder QR decomposition is used instead of directly solving the normal equations. This improves numerical stability by avoiding the condition-number deterioration associated with forming the matrix product \(A^TA\).

The coefficient of determination (R-Squared) is calculated in logarithmic price space using:

$$
R^2=1-\frac{SS_{res}}{SS_{tot}}
$$

Where:

$$
\begin{aligned}
R^2 &- \text{Coefficient of determination.}\\
SS_{res} &- \text{Residual sum of squares in log-price space.}\\
SS_{tot} &- \text{Total sum of squares in log-price space.}
\end{aligned}
$$

The residual sum of squares is calculated using:

$$
SS_{res}=\sum_{i=1}^{N}(z_i-\hat{z}_i)^2
$$

The total sum of squares is calculated using:

$$
SS_{tot}=\sum_{i=1}^{N}(z_i-\bar{z})^2
$$

Where:

$$
\begin{aligned}
z_i &- \text{Observed logarithmic applied price.}\\
\hat{z}_i &- \text{Predicted logarithmic price.}\\
\bar{z} &- \text{Mean observed logarithmic price.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The predicted logarithmic price is calculated using:

$$
\hat{z}_i=\beta_0+\beta_1x_i
$$

The regression residual is calculated using:

$$
e_i=z_i-\hat{z}_i
$$

Where:

$$
\begin{aligned}
e_i &- \text{Logarithmic regression residual.}\\
z_i &- \text{Observed logarithmic applied price.}\\
\hat{z}_i &- \text{Predicted logarithmic price.}
\end{aligned}
$$

The regression residual and standard error are calculated using:

$$
Residual=\sqrt{\frac{SS_{res}}{N}}
$$

$$
SE=\sqrt{\frac{SS_{res}}{N-2}}
$$

Where:

$$
\begin{aligned}
Residual &- \text{Log-space root mean squared error.}\\
SE &- \text{Log-space residual standard error.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
N-2 &- \text{Residual degrees of freedom.}
\end{aligned}
$$

The residual standard error measures the dispersion of observed logarithmic prices around the fitted exponential regression curve.

Both the residual and standard error are expressed in logarithmic price units rather than ordinary price units.

The upper and lower regression channels are calculated using multiplicative exponential boundaries:

$$
UpperChannel=\hat{y}_{current}\times e^{SE\times M}
$$

$$
LowerChannel=\hat{y}_{current}\times e^{-SE\times M}
$$

Where:

$$
\begin{aligned}
UpperChannel &- \text{Upper exponential regression channel.}\\
LowerChannel &- \text{Lower exponential regression channel.}\\
\hat{y}_{current} &- \text{Latest fitted exponential regression value.}\\
SE &- \text{Log-space residual standard error.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

The multiplicative channel construction accounts for the logarithmic fitting space and produces asymmetric price-distance boundaries around the fitted exponential regression curve.

Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.

The current fitted regression value is calculated at the newest observation, where \(x=1\):

$$
CurrentValue=e^{\beta_0+\beta_1}
$$

The derivative of the exponential regression curve is:

$$
\frac{d\hat{y}(x)}{dx}=\beta_1e^{\beta_0+\beta_1x}
$$

The derivative is evaluated at the newest observation:

$$
\hat{y}'(1)=\beta_1e^{\beta_0+\beta_1}
$$

Since the normalized coordinate covers the interval [0, 1] across \(N-1\) observation intervals, the slope per candle is calculated by:

$$
CurrentSlope=\frac{\beta_1\times CurrentValue}{N-1}
$$

Where:

$$
\begin{aligned}
CurrentSlope &- \text{Current exponential regression slope per candle.}\\
\beta_1 &- \text{Exponential growth or decay coefficient.}\\
CurrentValue &- \text{Latest fitted exponential regression value.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The forecast is calculated by evaluating the exponential regression model beyond the newest observation.

The future normalized coordinate is calculated using:

$$
x_{forecast}=1+\frac{ForecastP}{N-1}
$$

The forecast is then calculated using:

$$
Forecast=e^{\beta_0+\beta_1x_{forecast}}
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected exponential regression value.}\\
x_{forecast} &- \text{Future normalized observation coordinate.}\\
\beta_0 &- \text{Logarithmic intercept coefficient.}\\
\beta_1 &- \text{Exponential growth or decay coefficient.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

Unlike linear tangent extrapolation, the forecast evaluates the complete exponential function at the future coordinate. This preserves the exponential growth or decay behaviour of the fitted model during projection.

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Validate that all retrieved applied prices are strictly positive and numerically valid.
3. Transform the observed applied prices using the natural logarithm.
4. Normalize the observation coordinates to the interval [0, 1].
5. Construct the two-column exponential regression design matrix using a constant intercept column and the normalized observation coordinates.
6. Apply Householder QR decomposition to transform the design matrix into an upper triangular system.
7. Transform the logarithmic price vector using the orthogonal matrix transformations.
8. Solve the resulting upper triangular system through back substitution to obtain the exponential regression coefficients.
9. Calculate the predicted logarithmic price for each observation using the linearized regression equation.
10. Calculate the logarithmic regression residual for each observation.
11. Calculate the residual sum of squares and total sum of squares in logarithmic price space.
12. Calculate the coefficient of determination (R-Squared) using the residual and total sum of squares.
13. Calculate the regression residual and standard error using the residual degrees of freedom.
14. Evaluate the exponential regression model at the newest observation to obtain the current fitted value.
15. Calculate the current exponential regression slope per candle.
16. Calculate the forecast by evaluating the exponential regression equation at the future normalized coordinate.
17. Calculate the upper and lower exponential regression channels using the regression standard error and channel multiplier, when channel display is enabled.
18. Store the fitted exponential regression values and channel values in their respective indicator buffers.
19. Display the forecast as a projected chart object.
20. Display the latest exponential regression statistics in the on-chart statistics panel.
21. Repeat the calculations for each available rolling window.

Usage notes:

- The Exponential Regression model uses a logarithmic transformation of the selected applied prices.
- The model performs ordinary least squares regression in logarithmic price space rather than directly minimizing squared errors in raw price space.
- The exponential regression equation is reconstructed from the two coefficients obtained through Householder QR decomposition.
- The intercept coefficient represents the logarithmic scale of the fitted exponential model.
- The second coefficient represents the exponential growth or decay rate.
- A positive growth coefficient produces an increasing exponential curve.
- A negative growth coefficient produces a decreasing exponential curve.
- A coefficient close to zero produces a relatively flat fitted curve.
- The normalized observation coordinate ranges from 0 to 1 across the selected lookback period.
- The newest observation corresponds to coordinate 1, while the oldest observation corresponds to coordinate 0.
- The coefficient of determination measures how closely the fitted model represents the observed logarithmic prices within the selected lookback period.
- A higher R-Squared does not necessarily indicate better forecasting performance.
- The residual and standard error are calculated in logarithmic price space.
- The standard error accounts for the two fitted regression coefficients and uses \(N-2\) residual degrees of freedom.
- The regression channels use multiplicative exponential boundaries rather than fixed additive price distances.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression curve, forecast, or statistics panel.
- The forecast evaluates the exponential regression function beyond the newest observation rather than using linear tangent extrapolation.
- The forecast preserves the fitted exponential growth or decay rate during projection.
- The forecast does not guarantee future price behaviour.
- The fitted exponential regression curve is displayed directly over the price chart.
- The forecast is displayed as a projected chart object extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted exponential regression curve.
- The statistics panel displays the latest exponential regression statistics, including R-Squared, residual, standard error, forecast, current value, and current slope.
- The selected lookback period must be at least `3`, ensuring positive residual degrees of freedom.
- The forecast period must be greater than `0`.
- All applied prices used in the logarithmic transformation must be strictly positive.
- The calculation uses raw applied prices transformed into logarithmic space rather than percentage returns.
- The indicator uses exponential least squares regression solved through Householder QR decomposition.
- The indicator recalculates the rolling exponential regression model for each available window.
- This implementation does not apply an additional smoothing penalty or regularization term to the regression coefficients.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Exponential Least Squares Regression
- Regression model: Exponential Function
- Transformation: Natural Logarithm
- Numerical solver: Householder QR Decomposition
- Design matrix: Two-column linearized exponential regression matrix
- Regression coefficients: Logarithmic intercept and exponential growth/decay coefficient
- Calculation type: Rolling Window
- Forecast method: Exponential Function Extrapolation
- Channel method: Multiplicative Exponential Standard Error Channels
- Display: Main chart with optional regression standard error channels, on-chart statistics panel, and forecast projection