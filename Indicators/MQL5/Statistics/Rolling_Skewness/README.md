# Rolling Skewness - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling skewness coefficient of the applied price's percentage returns. It measures the asymmetry of the return distribution by comparing the third central moment against the second central moment raised to the power of 1.5. The indicator can help identify whether historical returns exhibit a longer or heavier right or left tail.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used to calculate percentage returns. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling skewness coefficient. Default: 20. Minimum: 3.

The rolling skewness coefficient is calculated using the following formula:

$$
Skewness_t = \frac{M_3}{M_2^{3/2}}
$$

Where:

$$
\begin{aligned}
Skewness_t &- \text{Current rolling skewness coefficient.}\\
M_3 &- \text{Third central moment of returns.}\\
M_2 &- \text{Second central moment of returns.}
\end{aligned}
$$

The second central moment is calculated using the following formula:

$$
M_2 = \frac{1}{N}\sum_{i=1}^{N}(R_i-\bar{R})^2
$$

Where:

$$
\begin{aligned}
M_2 &- \text{Second central moment.}\\
N &- \text{Selected lookback period.}\\
R_i &- \text{Single-period percentage return.}\\
\bar{R} &- \text{Mean percentage return over the selected period.}
\end{aligned}
$$

The third central moment is calculated using the following formula:

$$
M_3 = \frac{1}{N}\sum_{i=1}^{N}(R_i-\bar{R})^3
$$

Where:

$$
\begin{aligned}
M_3 &- \text{Third central moment.}\\
N &- \text{Selected lookback period.}\\
R_i &- \text{Single-period percentage return.}\\
\bar{R} &- \text{Mean percentage return over the selected period.}
\end{aligned}
$$

The mean percentage return is calculated using the following formula:

$$
\bar{R} = \frac{1}{N}\sum_{i=1}^{N}R_i
$$

Where:

$$
\begin{aligned}
\bar{R} &- \text{Mean percentage return.}\\
N &- \text{Selected lookback period.}\\
R_i &- \text{Single-period percentage return.}
\end{aligned}
$$

The single-period percentage return is calculated using the following formula:

$$
R_t = \frac{P_t-P_{t-1}}{P_{t-1}}\times100
$$

Where:

$$
\begin{aligned}
R_t &- \text{Current single-period percentage return.}\\
P_t &- \text{Current applied price.}\\
P_{t-1} &- \text{Previous applied price.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Calculate the single-period percentage returns using the current and previous applied prices.
3. Calculate the mean percentage return over the selected lookback period.
4. Calculate the second central moment using the squared differences between individual returns and their mean.
5. Calculate the third central moment using the cubed differences between individual returns and their mean.
6. Divide the third central moment by the second central moment raised to the power of 1.5.
7. Store the resulting values in `SkewnessBuffer[]`.

Usage notes:

- A positive skewness value indicates a longer or heavier right tail in the return distribution.
- A negative skewness value indicates a longer or heavier left tail in the return distribution.
- A skewness value close to `0` indicates little third-moment asymmetry, but does not necessarily mean that the distribution is perfectly symmetric.
- Skewness is not restricted to the range of `-1` to `+1`.
- The indicator includes a horizontal reference level at `0`.
- The calculation uses percentage returns rather than raw prices to measure return distribution characteristics independently of nominal price levels.
- The selected lookback period must be at least `3`.
- A skewness value is left empty when the calculation window contains missing return observations or when the returns have zero variance.
- The indicator calculates the population moment coefficient without applying a small-sample bias correction.
- The skewness coefficient describes historical return distribution characteristics and does not guarantee that the observed asymmetry will persist.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Rolling third standardized central moment of percentage returns
- Calculation type: Rolling Window