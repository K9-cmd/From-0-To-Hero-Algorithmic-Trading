# Rolling Variance Ratio - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling variance ratio of the applied price's percentage returns. It compares the variance of overlapping multi-period returns against the variance of single-period returns, adjusted by a configurable horizon. The indicator can help identify momentum-like or mean-reversion-like behaviour in historical returns.

The indicator has 3 configurable inputs:

- Applied: Determines the applied price used to calculate percentage returns. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling variance ratio. Default: 20.
- Q: Defines the horizon used to calculate overlapping multi-period returns. Default: 2.

The rolling variance ratio is calculated using the following formula:

$$
VR_t(Q) = \frac{\operatorname{Var}(R_t(Q))}
{Q \cdot \operatorname{Var}(R_t(1))}
$$

Where:

$$
\begin{aligned}
VR_t(Q) &- \text{Current rolling variance ratio.}\\
Q &- \text{Selected multi-period horizon.}\\
R_t(Q) &- \text{Overlapping multi-period percentage returns.}\\
R_t(1) &- \text{Single-period percentage returns.}\\
\operatorname{Var}(R_t(Q)) &- \text{Variance of multi-period returns.}\\
\operatorname{Var}(R_t(1)) &- \text{Variance of single-period returns.}
\end{aligned}
$$

The multi-period percentage return is calculated using the following formula:

$$
R_t(Q) =
\left[
\prod_{j=0}^{Q-1}
\left(1+\frac{R_{t-j}(1)}{100}\right)-1
\right]\times 100
$$

Where:

$$
\begin{aligned}
R_t(Q) &- \text{Cumulative percentage return over } Q \text{ periods.}\\
Q &- \text{Selected horizon.}\\
R_{t-j}(1) &- \text{Single-period percentage return at observation } t-j.\\
\prod &- \text{Product of the consecutive return factors.}
\end{aligned}
$$

The single-period percentage return is calculated using the following formula:

$$
R_t(1) = \frac{P_t-P_{t-1}}{P_{t-1}}\times 100
$$

Where:

$$
\begin{aligned}
R_t(1) &- \text{Current single-period percentage return.}\\
P_t &- \text{Current applied price.}\\
P_{t-1} &- \text{Previous applied price.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Calculate the single-period percentage returns using the current and previous applied prices.
3. Calculate the overlapping multi-period returns by compounding consecutive single-period returns over the selected horizon.
4. Calculate the mean of the single-period returns over the selected lookback period.
5. Calculate the mean of the multi-period returns over the corresponding number of overlapping observations.
6. Calculate the variance of both return series using their respective means.
7. Divide the multi-period variance by the single-period variance multiplied by the selected horizon.
8. Store the resulting values in `VRBuffer[]`.

Usage notes:

- A variance ratio greater than `1` indicates that multi-period returns have historically exhibited greater variance than expected from uncorrelated single-period returns. This is generally associated with positive serial dependence or momentum-like behaviour.
- A variance ratio below `1` indicates lower multi-period variance than expected under uncorrelated returns. This is generally associated with negative serial dependence or mean-reversion-like behaviour.
- A variance ratio close to `1` indicates behaviour consistent with uncorrelated returns.
- The variance ratio is not restricted to the range of `-1` to `+1`; it is non-negative.
- The indicator includes a horizontal reference level at `1`.
- The calculation uses percentage returns rather than raw prices to measure return variability independently of nominal price levels.
- Multi-period returns are overlapping, meaning consecutive observations share some of the same single-period returns.
- The selected horizon must be smaller than the lookback period.
- A variance ratio value is left empty when the calculation window contains missing return observations or when the single-period returns have zero variance.
- The indicator calculates the variance ratio estimator only. It does not calculate a statistical significance test, test statistic, or p-value.
- The variance ratio describes historical return behaviour and does not guarantee that the observed relationship will persist.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Rolling variance ratio of overlapping percentage returns
- Calculation type: Rolling Window