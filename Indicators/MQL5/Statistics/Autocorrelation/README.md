# Rolling Autocorrelation - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling autocorrelation coefficient of the applied price's percentage returns. It measures the linear relationship between current returns and their previous returns at a configurable lag over a rolling lookback period.

The indicator has 3 configurable inputs:

- Applied: Determines the applied price used to calculate percentage returns. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling autocorrelation coefficient. Default: 20.
- Lag: Defines the number of periods between the returns being compared. Default: 1.

The rolling autocorrelation coefficient is calculated using the following formula:

$$
\rho_k =
\frac{\sum_{j=1}^{N-k}(X_j-\bar X)(X_{j+k}-\bar X)}
{\sum_{j=1}^{N}(X_j-\bar X)^2}
$$

Where:

$$
\begin{aligned}
\rho_k &- \text{Current rolling autocorrelation coefficient.}\\
N &- \text{Selected lookback period.}\\
k &- \text{Selected lag.}\\
X_j &- \text{Percentage return at observation } j.\\
\bar X &- \text{Mean percentage return over the selected period.}\\
\sum &- \text{Summation over the specified observations.}
\end{aligned}
$$

The percentage return is calculated using the following formula:

$$
R_t = \frac{P_t-P_{t-1}}{P_{t-1}}\times 100
$$

Where:

$$
\begin{aligned}
R_t &- \text{Current percentage return.}\\
P_t &- \text{Current applied price.}\\
P_{t-1} &- \text{Previous applied price.}
\end{aligned}
$$

The whole calculation process:

1. Retrieve the selected applied price for each candle using `GetAppliedPrice()`.
2. Calculate the percentage returns using the current and previous applied prices.
3. Calculate the mean percentage return over the selected lookback period.
4. Calculate the numerator by multiplying deviations from the mean for each valid pair of returns separated by the selected lag.
5. Calculate the denominator by summing the squared deviations from the mean across the entire lookback period.
6. Divide the numerator by the denominator to obtain the rolling autocorrelation coefficient.
7. Store the resulting values in `ACCBuffer[]`.

Usage notes:

- A positive autocorrelation coefficient indicates that returns have historically tended to move in the same direction across the selected lag.
- A negative autocorrelation coefficient indicates that returns have historically tended to move in opposite directions across the selected lag.
- A coefficient close to `0` indicates little linear autocorrelation at the selected lag.
- The coefficient generally ranges between `-1` and `+1`.
- A lag of `1` compares each return with the immediately preceding return. Larger lag values compare returns further apart.
- The calculation uses percentage returns rather than raw prices to measure the relationship between price movements independently of their nominal price levels.
- The selected lag must be smaller than the lookback period.
- A value is left empty when the calculation window contains missing return observations or when the returns have zero variance.
- The indicator includes a horizontal reference level at `0`.
- Autocorrelation measures historical linear dependence between returns and does not guarantee that the observed relationship will persist.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Rolling autocorrelation coefficient of percentage returns
- Calculation type: Rolling Window