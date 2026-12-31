# Cubic B-Spline Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling cubic B-Spline regression model using the selected applied price. Unlike traditional Ordinary Least Squares (OLS) and global polynomial regression, B-Spline regression uses a series of locally supported polynomial basis functions connected across a sequence of knots. This allows the model to capture nonlinear relationships, changing curvature, and more complex price structures while maintaining local flexibility across the selected lookback period.

The indicator calculates the B-Spline coefficients, coefficient of determination (R-Squared), residual, standard error, and forecast. It also includes optional upper and lower regression channels calculated using the standard error of the fitted B-Spline model.

The indicator has 6 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the B-Spline regression model. Default: 20. Minimum: 3, subject to the knot-count validation.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the regression residual standard error. Default: 2.0.
- KnotCount: Determines the number of internal knots used to construct the B-Spline basis. Default: 4. Minimum: 1.

The B-Spline regression model is calculated using the following equation:

$$
\hat{y}(x)=\sum_{j=0}^{K+3}\beta_j B_{j,3}(x)
$$

Where:

$$
\begin{aligned}
\hat{y}(x) &- \text{Predicted price at coordinate }x.\\
\beta_j &- \text{B-Spline regression coefficient.}\\
B_{j,3}(x) &- \text{Cubic B-Spline basis function.}\\
K &- \text{Number of internal knots.}\\
x &- \text{Normalized observation coordinate.}
\end{aligned}
$$

The model uses cubic B-Spline basis functions, meaning that each basis function is a piecewise polynomial of degree 3. The basis functions are connected across the knot sequence to form a continuous regression curve.

Unlike global polynomial regression, where each coefficient contributes to the curve across the entire observation range, B-Spline basis functions have local support. Each basis function influences only a limited section of the fitted curve, allowing the model to adapt to local price behaviour.

The number of basis functions is determined by:

$$
BCount=KnotCount+Degree+1
$$

Since the implementation uses a fixed cubic degree:

$$
BCount=KnotCount+4
$$

Where:

$$
\begin{aligned}
BCount &- \text{Total number of B-Spline basis functions.}\\
KnotCount &- \text{Number of internal knots.}\\
Degree &- \text{B-Spline polynomial degree, fixed at 3.}
\end{aligned}
$$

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

Normalization provides a consistent coordinate range for constructing and evaluating the B-Spline basis functions, independently of the selected lookback period.

The B-Spline model uses a clamped knot vector. The boundary knots are repeated to ensure that the fitted curve reaches the boundaries of the observation interval. Internal knots are distributed evenly across the normalized coordinate range.

The knot vector is constructed using:

$$
U=
\begin{bmatrix}
0,0,0,0,u_1,\ldots,u_K,1,1,1,1
\end{bmatrix}
$$

Where:

$$
\begin{aligned}
U &- \text{Complete B-Spline knot vector.}\\
u_1,\ldots,u_K &- \text{Internal knot positions.}\\
K &- \text{Number of internal knots.}
\end{aligned}
$$

The internal knot positions are distributed using:

$$
u_j=\frac{j}{K+1}
$$

Where:

$$
\begin{aligned}
u_j &- \text{Position of internal knot }j.\\
j &- \text{Internal knot index.}\\
K &- \text{Number of internal knots.}
\end{aligned}
$$

The repeated boundary knots create a clamped cubic B-Spline configuration. This provides a defined starting and ending boundary for the fitted curve.

The B-Spline basis functions are calculated using the Cox-de Boor recursive formula.

The degree-zero basis functions are defined as:

$$
B_{i,0}(x)=
\begin{cases}
1 & \text{if } U_i\leq x<U_{i+1}\\
0 & \text{otherwise}
\end{cases}
$$

Higher-degree basis functions are calculated recursively:

$$
B_{i,p}(x)=
\frac{x-U_i}{U_{i+p}-U_i}B_{i,p-1}(x)
+
\frac{U_{i+p+1}-x}{U_{i+p+1}-U_{i+1}}B_{i+1,p-1}(x)
$$

Where:

$$
\begin{aligned}
B_{i,p}(x) &- \text{B-Spline basis function of degree }p.\\
U_i &- \text{Current knot position.}\\
x &- \text{Normalized observation coordinate.}\\
p &- \text{Basis function degree.}
\end{aligned}
$$

Terms with zero denominators are treated as zero.

The recursion constructs the cubic basis functions from the degree-zero knot intervals. The resulting basis functions are used to construct the B-Spline regression design matrix.

The design matrix is constructed as:

$$
A=
\begin{bmatrix}
B_{0,3}(x_1)&B_{1,3}(x_1)&\cdots&B_{BCount-1,3}(x_1)\\
B_{0,3}(x_2)&B_{1,3}(x_2)&\cdots&B_{BCount-1,3}(x_2)\\
\vdots&\vdots&\ddots&\vdots\\
B_{0,3}(x_N)&B_{1,3}(x_N)&\cdots&B_{BCount-1,3}(x_N)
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

The B-Spline coefficients are obtained by solving the least squares system:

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
A &- \text{B-Spline regression design matrix.}\\
Q &- \text{Orthogonal matrix.}\\
R &- \text{Upper triangular matrix.}
\end{aligned}
$$

The least squares problem is subsequently transformed into:

$$
R\beta=Q^TY
$$

The B-Spline coefficients are obtained through back substitution:

$$
\beta=R^{-1}Q^TY
$$

Where:

$$
\begin{aligned}
\beta &- \text{Vector of B-Spline regression coefficients.}\\
Q^T &- \text{Transpose of the orthogonal matrix.}\\
R &- \text{Upper triangular matrix.}
\end{aligned}
$$

Householder QR decomposition is used instead of directly solving the normal equations. This improves numerical stability by avoiding the condition-number deterioration associated with forming the matrix product \(A^TA\).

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
\hat{y}_i &- \text{Predicted price from the B-Spline regression model.}\\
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
e_i &- \text{B-Spline regression residual.}\\
y_i &- \text{Observed applied price.}\\
\hat{y}_i &- \text{Predicted price from the B-Spline regression model.}
\end{aligned}
$$

The regression residual and standard error are calculated using:

$$
Residual=\sqrt{\frac{SS_{res}}{N-BCount}}
$$

$$
SE=\sqrt{\frac{SS_{res}}{N-BCount}}
$$

Where:

$$
\begin{aligned}
Residual &- \text{Regression residual measure.}\\
SE &- \text{Regression standard error.}\\
SS_{res} &- \text{Residual sum of squares.}\\
N &- \text{Selected lookback period.}\\
BCount &- \text{Number of fitted B-Spline coefficients.}\\
N-BCount &- \text{Residual degrees of freedom.}
\end{aligned}
$$

The residual standard error is used to measure the dispersion of observed prices around the fitted B-Spline regression curve.

The upper and lower regression channels are calculated using:

$$
UpperChannel=\hat{y}_{current}+(SE\times M)
$$

$$
LowerChannel=\hat{y}_{current}-(SE\times M)
$$

Where:

$$
\begin{aligned}
UpperChannel &- \text{Upper B-Spline regression channel.}\\
LowerChannel &- \text{Lower B-Spline regression channel.}\\
\hat{y}_{current} &- \text{Latest fitted B-Spline regression value.}\\
SE &- \text{Regression standard error.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

The forecast is calculated using the derivative of the fitted cubic B-Spline curve at the newest observation.

The derivative of a B-Spline basis function is calculated using:

$$
B'_{i,p}(x)=
\frac{p}{U_{i+p}-U_i}B_{i,p-1}(x)
-
\frac{p}{U_{i+p+1}-U_{i+1}}B_{i+1,p-1}(x)
$$

Where:

$$
\begin{aligned}
B'_{i,p}(x) &- \text{Derivative of the B-Spline basis function.}\\
B_{i,p-1}(x) &- \text{Previous-degree B-Spline basis function.}\\
U_i &- \text{Knot position.}\\
p &- \text{Basis function degree.}
\end{aligned}
$$

The derivative of the complete fitted regression curve is:

$$
\frac{d\hat{y}(x)}{dx}
=
\sum_{j=0}^{BCount-1}\beta_j B'_{j,3}(x)
$$

The derivative is evaluated at the newest observation, where \(x=1\).

Since the normalized coordinate covers the interval [0, 1] across \(N-1\) observation intervals, the slope per candle is calculated by:

$$
CurrentSlope=
\frac{\hat{y}'(1)}{N-1}
$$

The forecast is then calculated using linear extrapolation from the latest fitted value and its endpoint slope:

$$
Forecast=\hat{y}(1)+(CurrentSlope\times ForecastP)
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected B-Spline regression value.}\\
\hat{y}(1) &- \text{Latest fitted regression value.}\\
CurrentSlope &- \text{Endpoint slope expressed in price per candle.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

The forecast therefore uses the local tangent of the fitted B-Spline curve at its newest observation rather than evaluating the spline outside its defined knot interval.

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Normalize the observation coordinates to the interval [0, 1].
3. Construct the clamped B-Spline knot vector using the selected internal knot count.
4. Calculate the cubic B-Spline basis functions using the Cox-de Boor recursion.
5. Construct the B-Spline regression design matrix using the calculated basis functions.
6. Validate the retrieved prices and design matrix before performing the regression calculation.
7. Apply Householder QR decomposition to transform the design matrix into an upper triangular system.
8. Transform the observed price vector using the orthogonal matrix transformations.
9. Solve the resulting upper triangular system through back substitution to obtain the B-Spline coefficients.
10. Calculate the predicted price for each observation using the cubic B-Spline regression equation.
11. Calculate the residual for each observation by subtracting its predicted price from its observed price.
12. Calculate the residual sum of squares and total sum of squares.
13. Calculate the coefficient of determination (R-Squared) using the residual and total sum of squares.
14. Calculate the regression residual and standard error using the residual degrees of freedom.
15. Calculate the upper and lower regression channels using the regression standard error and channel multiplier, when channel display is enabled.
16. Evaluate the fitted B-Spline curve at the newest observation to obtain the current fitted value.
17. Calculate the endpoint derivative of the fitted B-Spline curve.
18. Convert the normalized-coordinate derivative into a price-per-candle slope.
19. Calculate the forecast using the current fitted value, endpoint slope, and forecast period.
20. Store the fitted B-Spline regression values and channel values in their respective indicator buffers.
21. Display the forecast as a projected chart object.
22. Display the latest B-Spline regression statistics in the on-chart statistics panel.
23. Repeat the calculations for each available rolling window.

Usage notes:

- The B-Spline regression model uses cubic basis functions with a fixed polynomial degree of 3.
- The `KnotCount` input determines the number of internal knots and therefore controls the number of B-Spline basis functions.
- Increasing the internal knot count increases the number of fitted coefficients and provides more local flexibility to the regression curve.
- Reducing the internal knot count produces a simpler curve with fewer local sections.
- Increasing the knot count can allow the model to capture more detailed price structures, but it can also increase sensitivity to temporary price fluctuations and market noise.
- The number of B-Spline basis functions is always equal to `KnotCount + 4`.
- The knot vector uses clamped boundaries, with four repeated knots at each end of the normalized interval.
- Internal knots are distributed evenly across the normalized observation range.
- The B-Spline basis functions are calculated recursively using the Cox-de Boor algorithm.
- B-Spline basis functions have local support, meaning that each coefficient influences only a limited section of the fitted curve.
- The B-Spline regression coefficients describe the contribution of their corresponding basis functions. They should not be interpreted directly as the slope or intercept of a conventional linear regression.
- The newest observation corresponds to normalized coordinate +1 in terms of recency, represented by the normalized coordinate value 1. The oldest observation corresponds to 0.
- The coefficient of determination measures how closely the fitted B-Spline curve represents the observed prices within the selected lookback period.
- A higher R-Squared does not necessarily indicate better forecasting performance.
- The regression residual and standard error are calculated using the residual degrees of freedom, accounting for the number of fitted B-Spline coefficients.
- The regression standard error is expressed in the same units as the selected applied price.
- The regression channels measure the dispersion of observed prices around the fitted B-Spline curve using the regression standard error.
- Increasing the channel multiplier widens the upper and lower channels, while decreasing it narrows them.
- Setting `ShowChannels` to `false` hides both channels without affecting the regression curve, forecast, or statistics panel.
- The forecast uses the endpoint tangent of the fitted B-Spline curve to project the latest local slope forward.
- The forecast is a linear extrapolation of the current endpoint slope, not an extension of the cubic B-Spline polynomial beyond the knot interval.
- The forecast does not guarantee future price behaviour.
- The fitted B-Spline regression curve is displayed directly over the price chart.
- The forecast is displayed as a projected chart object extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted B-Spline regression curve.
- The statistics panel displays the latest B-Spline regression statistics, including R-Squared, residual, standard error, and forecast.
- The internal knot count must be at least `1`.
- The selected lookback period must be greater than `KnotCount + 4`, ensuring that the regression has more observations than fitted coefficients and a positive residual degrees-of-freedom denominator.
- The forecast period must be greater than `0`.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator uses cubic B-Spline least squares regression solved through Householder QR decomposition.
- The indicator recalculates the rolling B-Spline regression model for each available window.
- This implementation uses ordinary least squares fitting of the B-Spline basis. It does not apply an additional smoothing penalty or regularization term to the coefficients.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Cubic B-Spline Least Squares Regression
- Basis function: Cox-de Boor Recursive B-Spline Basis
- Numerical solver: Householder QR Decomposition
- Knot configuration: Clamped boundaries with evenly spaced internal knots
- Polynomial degree: Fixed at 3 (Cubic)
- Basis count: KnotCount + 4
- Calculation type: Rolling Window
- Forecast method: Endpoint Tangent Linear Extrapolation
- Display: Main chart with optional regression standard error channels, on-chart statistics panel, and forecast projection