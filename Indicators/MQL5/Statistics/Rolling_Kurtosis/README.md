# Rolling Kurtosis - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling excess kurtosis of the applied price's percentage returns. It measures the tail behaviour and concentration of the return distribution by comparing the fourth central moment against the squared second central moment. The indicator can help identify whether historical returns exhibit heavier or lighter tails than a normal distribution.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used to calculate percentage returns. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling excess kurtosis. Default: 20. Minimum: 4.

The rolling excess kurtosis is calculated using the following formula:

$$
Kurtosis_t = \frac{M_4}{M_2^2}-3
$$

Where:

$$
\begin{aligned}
Kurtosis_t &- \text{Current rolling excess kurtosis.}\\
M_4 &- \text{Fourth central moment of returns.}\\
M_2 &- \text{Second central moment of returns.}\\
3 &- \text{Normal distribution kurtosis adjustment.}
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

The fourth central moment is calculated using the following formula:

$$
M_4 = \frac{1}{N}\sum_{i=1}^{N}(R_i-\bar{R})^4
$$

Where:

$$
\begin{aligned}
M_4 &- \text{Fourth central moment.}\\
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
5. Calculate the fourth central moment using the fourth powers of the differences between individual returns and their mean.
6. Divide the fourth central moment by the squared second central moment and subtract `3`.
7. Store the resulting values in `KurtosisBuffer[]`.

Usage notes:

- A positive excess kurtosis value indicates heavier tails than a normal distribution.
- A negative excess kurtosis value indicates lighter tails than a normal distribution.
- An excess kurtosis value close to `0` indicates kurtosis similar to that of a normal distribution.
- The kurtosis coefficient is not restricted to a fixed range.
- The indicator includes a horizontal reference level at `0`.
- The calculation uses percentage returns rather than raw prices to measure return distribution characteristics independently of nominal price levels.
- The selected lookback period must be at least `4`.
- A kurtosis value is left empty when the calculation window contains missing return observations or when the returns have zero variance.
- The indicator calculates population excess kurtosis without applying a small-sample bias correction.
- The kurtosis coefficient describes historical return distribution characteristics and does not guarantee that the observed tail behaviour will persist.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Rolling fourth standardized central moment (excess kurtosis) of percentage returns
- Calculation type: Rolling Window