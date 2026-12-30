# Nadaraya-Watson Regression - Overview and Documentation

Custom MQL5-coded indicator that calculates a complete rolling Nadaraya-Watson (NW) regression model using the selected applied price. Unlike traditional Ordinary Least Squares (OLS) and polynomial regression, Nadaraya-Watson regression uses kernel-weighted averaging to estimate a nonlinear relationship between observations and their corresponding price values.

The indicator uses kernel regression with configurable Gaussian, Epanechnikov, and Uniform kernel functions. Each observation receives a weight determined by its distance from the target observation. Observations closer to the target receive greater influence, while observations outside the kernel's effective range receive zero weight for compact-support kernels.

The indicator calculates the coefficient of determination (R-Squared), residual, standard error, and forecast. It also includes optional upper and lower regression channels calculated using the root mean squared regression residual.

The indicator has 8 configurable inputs:

- Applied: Determines the applied price used in the regression calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the Nadaraya-Watson regression model. Default: 20. Minimum: 3.
- ForecastP: Defines the number of periods ahead for the regression forecast projection. Default: 1. Minimum: 1.
- ShowChannels: Enables or disables the display of the upper and lower regression channels. Default: true.
- ChannelMult: Determines the width of the regression channels by multiplying the residual standard deviation. Default: 2.0.
- KernelType: Selects the kernel weighting function used to calculate the regression estimates. Default: KERNEL_GAUSSIAN.
- Bandwidth: Controls the width of the kernel neighbourhood relative to the selected lookback period. Default: 0.30. Must be greater than 0.

## Nadaraya-Watson Regression Model

Nadaraya-Watson regression is a nonparametric regression technique that estimates a target value using a weighted average of neighbouring observations.

Unlike OLS regression, which estimates a global linear relationship using a fixed set of coefficients, Nadaraya-Watson regression calculates each fitted value independently using kernel-based weights.

The general Nadaraya-Watson estimator is:

$$
\hat{m}(x_0)=
\frac{\sum_{i=1}^{N}K\left(\frac{x_i-x_0}{h}\right)y_i}
{\sum_{i=1}^{N}K\left(\frac{x_i-x_0}{h}\right)}
$$

Where:

$$
\begin{aligned}
\hat{m}(x_0) &- \text{Estimated value at the target observation.}\\
x_i &- \text{Observation coordinate.}\\
x_0 &- \text{Target observation coordinate.}\\
y_i &- \text{Observed applied price.}\\
K &- \text{Selected kernel function.}\\
h &- \text{Kernel bandwidth.}\\
N &- \text{Number of observations in the kernel window.}
\end{aligned}
$$

The estimator calculates a weighted average of observed prices. The kernel function determines how much influence each observation contributes to the final estimate.

The resulting regression curve is nonlinear because the kernel weights change for every target observation.

## Kernel Weighting

The indicator supports three configurable kernel functions:

### Gaussian Kernel

The Gaussian kernel assigns weights according to the Gaussian function:

$$
K(u)=e^{-\frac{1}{2}u^2}
$$

Where:

$$
u=\frac{i}{h}
$$

The Gaussian kernel assigns the highest weight to the target observation and progressively decreases the influence of older observations.

Unlike compact-support kernels, the Gaussian kernel has a nonzero weight at every finite distance. Consequently, every observation within the selected lookback window contributes to the regression estimate, although distant observations can have extremely small weights.

### Epanechnikov Kernel

The Epanechnikov kernel is defined as:

$$
K(u)=
\begin{cases}
\frac{3}{4}(1-u^2) & |u|<1\\
0 & |u|\geq1
\end{cases}
$$

The kernel assigns greater weight to observations close to the target and reduces their influence quadratically as their normalized distance approaches the bandwidth boundary.

Observations outside the kernel bandwidth receive zero weight.

### Uniform Kernel

The Uniform kernel is defined as:

$$
K(u)=
\begin{cases}
\frac{1}{2} & |u|<1\\
0 & |u|\geq1
\end{cases}
$$

Every observation inside the kernel bandwidth receives the same weight.

This produces a simple moving-average-like local estimator within the selected kernel window.

The Uniform kernel does not prioritize more recent observations within its effective range.

## Normalized Distance

The distance between an observation and the target is normalized using:

$$
u_i=\frac{i}{h}
$$

Where:

$$
\begin{aligned}
u_i &- \text{Normalized observation distance.}\\
i &- \text{Distance in candle indices from the target observation.}\\
h &- \text{Kernel bandwidth.}
\end{aligned}
$$

The target observation has a distance of zero and therefore receives the maximum kernel weight.

Older observations receive weights according to their normalized distance.

The implementation uses historical observations only. For a target at the current shift, the kernel evaluates observations at that shift and progressively older shifts.

## Bandwidth

The kernel bandwidth is calculated using:

$$
h=Bandwidth\times NPeriod
$$

Where:

$$
\begin{aligned}
h &- \text{Kernel bandwidth in observation-index units.}\\
Bandwidth &- \text{User-configured bandwidth multiplier.}\\
NPeriod &- \text{Selected lookback period.}
\end{aligned}
$$

A smaller Bandwidth causes the kernel weights to decrease more rapidly with distance, increasing the influence of observations close to the target.

A larger Bandwidth distributes influence across a wider range of historical observations.

The Bandwidth parameter does not directly change the number of observations in the rolling window. It changes how strongly each observation contributes to the weighted estimate.

For the Gaussian kernel, all observations have positive theoretical weights, although sufficiently distant observations may contribute negligibly.

For the Epanechnikov and Uniform kernels, observations with normalized distances greater than or equal to 1 receive zero weight.

## Weighted Kernel Estimation

The implementation calculates the fitted value using the weighted sum of observed prices:

$$
\hat{y}_t=
\frac{\sum_{i=0}^{N-1}w_i y_{t-i}}
{\sum_{i=0}^{N-1}w_i}
$$

Where:

$$
w_i=K\left(\frac{i}{h}\right)
$$

And:

$$
\begin{aligned}
\hat{y}_t &- \text{Estimated regression value at the target candle.}\\
y_{t-i} &- \text{Applied price of the historical observation.}\\
w_i &- \text{Kernel weight assigned to the observation.}\\
K &- \text{Selected kernel function.}\\
h &- \text{Kernel bandwidth.}\\
N &- \text{Selected lookback period.}
\end{aligned}
$$

The weighted sum and total weight are calculated separately:

$$
WeightedSum=\sum_{i=0}^{N-1}w_i y_{t-i}
$$

$$
WeightSum=\sum_{i=0}^{N-1}w_i
$$

The fitted value is obtained using:

$$
\hat{y}_t=\frac{WeightedSum}{WeightSum}
$$

The implementation validates the total weight before performing the division to prevent invalid regression estimates.

If the total weight is sufficiently close to zero, the calculation returns EMPTY_VALUE.

## Rolling Regression Calculation

The indicator calculates the Nadaraya-Watson estimator independently for each observation within the selected rolling window.

For each target observation:

1. Select the historical observation window.
2. Calculate the normalized distance of each observation from the target.
3. Calculate the kernel weight using the selected KernelType.
4. Multiply each observed applied price by its corresponding kernel weight.
5. Accumulate the weighted prices.
6. Accumulate the total kernel weights.
7. Divide the weighted sum by the total weight.
8. Store the resulting fitted value.

This process is repeated for each target observation in the regression window.

The latest fitted value is used as the current regression value.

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
\hat{y}_i &- \text{Nadaraya-Watson fitted price.}\\
\bar{y} &- \text{Mean observed applied price.}
\end{aligned}
$$

The regression residual is expressed as the root mean squared residual:

$$
Residual=\sqrt{\frac{SS_{res}}{N}}
$$

The standard error is calculated using:

$$
SE=\sqrt{\frac{SS_{res}}{N-1}}
$$

Where:

$$
\begin{aligned}
SE &- \text{Estimated regression standard error.}\\
N &- \text{Selected lookback period.}\\
N-1 &- \text{Residual degrees of freedom used by the implementation.}
\end{aligned}
$$

The standard error calculation uses an N-1 adjustment. This is a descriptive residual-dispersion estimate rather than a conventional unbiased standard error derived from a fixed parametric regression model.

The Nadaraya-Watson estimator is nonparametric, and its effective model complexity depends on the kernel function and bandwidth.

The R-Squared value is an in-sample descriptive measure of fit. A higher value does not necessarily indicate better forecasting performance.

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
UpperChannel &- \text{Upper Nadaraya-Watson regression channel.}\\
LowerChannel &- \text{Lower Nadaraya-Watson regression channel.}\\
\hat{y}_{current} &- \text{Latest fitted regression value.}\\
STDV &- \text{Root mean squared regression residual.}\\
M &- \text{Channel multiplier.}
\end{aligned}
$$

Increasing ChannelMult widens the channels, while decreasing it narrows them.

The channels represent the dispersion of observed prices around the fitted Nadaraya-Watson regression curve.

## Current Slope

The current slope is estimated using the difference between the latest two fitted regression values:

$$
Slope_{current}=\hat{y}_0-\hat{y}_1
$$

Where:

$$
\begin{aligned}
Slope_{current} &- \text{Estimated one-candle regression slope.}\\
\hat{y}_0 &- \text{Latest fitted regression value.}\\
\hat{y}_1 &- \text{Previous fitted regression value.}
\end{aligned}
$$

This provides a simple estimate of the recent direction and magnitude of the fitted regression curve.

The slope is calculated from consecutive Nadaraya-Watson estimates rather than from an explicitly fitted local linear regression model.

## Forecast

The forecast is calculated using the latest fitted regression value and the current slope estimate.

The forecast equation is:

$$
Forecast=\hat{y}_{current}+
Slope_{current}\times ForecastP
$$

Where:

$$
\begin{aligned}
Forecast &- \text{Projected regression value.}\\
\hat{y}_{current} &- \text{Latest fitted regression value.}\\
Slope_{current} &- \text{Latest one-candle regression slope.}\\
ForecastP &- \text{Number of periods ahead.}
\end{aligned}
$$

The forecast uses linear extrapolation of the latest change in the fitted Nadaraya-Watson curve.

It does not calculate a new kernel regression estimate at a future observation.

Consequently, the forecast represents a linear projection of the latest regression movement rather than a complete future nonlinear regression curve.

The forecast can become less reliable over longer horizons, especially when market behaviour changes.

## Calculation Process

The whole calculation process:

1. Retrieve the selected applied price using `GetAppliedPrice()`.
2. Validate the selected lookback period and bandwidth.
3. Determine the available historical observation window.
4. Calculate the kernel bandwidth using the Bandwidth parameter and NPeriod.
5. Calculate normalized distances for the historical observations.
6. Calculate kernel weights using the selected kernel function.
7. Accumulate the weighted applied prices.
8. Accumulate the total kernel weights.
9. Calculate the fitted Nadaraya-Watson regression value.
10. Repeat the kernel estimation for each observation in the rolling regression window.
11. Store the fitted values.
12. Calculate residuals between observed and fitted prices.
13. Calculate the mean observed price.
14. Calculate the residual sum of squares and total sum of squares.
15. Calculate the coefficient of determination (R-Squared).
16. Calculate the regression residual using the root mean squared residual.
17. Calculate the standard error using the N-1 adjustment.
18. Retrieve the latest fitted regression value.
19. Estimate the current slope using the difference between the latest two fitted values.
20. Calculate the forecast using the current slope and ForecastP.
21. Calculate the upper and lower regression channels using the residual dispersion and channel multiplier, when channel display is enabled.
22. Store the fitted regression values and channel values in their respective indicator buffers.
23. Display the forecast as a projected chart object.
24. Display the latest regression statistics in the on-chart statistics panel.
25. Repeat the calculations for each available rolling window.

## Usage Notes

- Nadaraya-Watson regression is a nonparametric kernel regression technique.
- The regression estimates are calculated using kernel-weighted averages rather than a global polynomial or linear equation.
- The resulting regression curve can adapt to nonlinear price behaviour.
- The Gaussian kernel provides smoothly decreasing weights across the historical window.
- The Epanechnikov kernel uses compact support and assigns zero weights outside its bandwidth.
- The Uniform kernel assigns equal weights to observations inside its bandwidth.
- KernelType determines how historical observations contribute to each fitted value.
- Bandwidth controls the relative influence of historical observations.
- A smaller Bandwidth generally produces a more locally responsive estimate.
- A larger Bandwidth generally produces a smoother estimate.
- Very small bandwidths can cause compact-support kernels to include too few observations, potentially resulting in invalid estimates.
- The Gaussian kernel has nonzero theoretical weights across the entire finite window.
- The current implementation uses historical observations only and does not require future observations to calculate the latest fitted value.
- R-Squared measures the in-sample relationship between observed prices and fitted values. It should not be treated as a standalone measure of predictive accuracy.
- The regression residual measures the average magnitude of unexplained price variation around the fitted curve.
- The standard error is a descriptive residual-dispersion estimate using the N-1 adjustment.
- The standard error and residual are expressed in the same units as the selected applied price.
- The regression channels measure price dispersion around the fitted Nadaraya-Watson regression curve.
- Increasing ChannelMult widens the upper and lower channels, while decreasing it narrows them.
- Setting ShowChannels to false hides both channels without affecting the regression curve, forecast, or statistics panel.
- The forecast extrapolates the latest change in the fitted regression curve. It does not calculate a future kernel regression model.
- The forecast does not guarantee future price behaviour.
- The fitted Nadaraya-Watson regression curve is displayed directly over the price chart.
- The forecast is displayed as a dashed line extending beyond the latest observation.
- The upper and lower regression channels are displayed as optional lines around the fitted regression curve.
- The statistics panel displays current slope, current value, R-Squared, residual, standard error, and forecast.
- The selected lookback period must be at least 3.
- The forecast period must be greater than 0.
- ChannelMult must be greater than 0.
- Bandwidth must be greater than 0.
- The calculation uses raw applied prices rather than percentage returns.
- The indicator recalculates the rolling Nadaraya-Watson regression model for each available window.

## Important

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

## Misc Information

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Nonparametric Kernel Regression
- Regression type: Nadaraya-Watson
- Kernel functions: Gaussian, Epanechnikov, Uniform
- Weighting method: Kernel Distance Weighting
- Bandwidth selection: Configurable Bandwidth
- Calculation type: Rolling Window
- Forecast method: Linear Extrapolation of Fitted Values
- Display: Main chart with optional STDV channels, on-chart statistics panel, and forecast projection