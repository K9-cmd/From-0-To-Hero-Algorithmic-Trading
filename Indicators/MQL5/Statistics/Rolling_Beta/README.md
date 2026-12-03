# Rolling Beta - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling beta coefficient between the applied prices of the current chart symbol and a configurable second symbol. It measures the sensitivity of the current chart symbol's percentage returns relative to the percentage returns of the second symbol over a configurable period using linear regression.

The indicator has 3 configurable inputs:

- Applied: Determines the applied price used for both symbols in the calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling beta coefficient. Default: 20.
- SecondSymbol: Defines the second financial instrument to compare against the current chart symbol. Default: GBPUSD.

The rolling beta coefficient is calculated using the following formula:

$$
\beta_t = \frac{N\sum XY-(\sum X)(\sum Y)}
{N\sum X^2-(\sum X)^2}
$$

Where:

$$
\begin{aligned}
\beta_t &- \text{Current rolling beta coefficient.}\\
N &- \text{Selected lookback period.}\\
X &- \text{Percentage returns of the second symbol.}\\
Y &- \text{Percentage returns of the current chart symbol.}\\
\sum X &- \text{Sum of the second symbol's percentage returns.}\\
\sum Y &- \text{Sum of the current chart symbol's percentage returns.}\\
\sum X^2 &- \text{Sum of squared percentage returns of the second symbol.}\\
\sum XY &- \text{Sum of the products of corresponding percentage returns.}
\end{aligned}
$$

The percentage return for each symbol is calculated using the following formula:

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

1. Retrieve the historical price data of the selected second symbol using `CopyRates()`.
2. Synchronize the second symbol's price data with the current chart symbol by matching candle opening timestamps.
3. Retrieve the selected applied price for both symbols using `GetAppliedPrice()`.
4. Calculate the percentage returns of both symbols using the current and previous applied prices.
5. Calculate the rolling sums of the second symbol's returns, the current chart symbol's returns, the squared second-symbol returns, and the corresponding products over the selected period.
6. Calculate the rolling beta coefficient using the resulting sums.
7. Store the resulting values in `BetaBuffer[]`.

Usage notes:

- A beta coefficient of `+1` indicates that the current chart symbol has historically moved approximately in line with the second symbol, based on their percentage returns.
- A beta coefficient greater than `+1` indicates that the current chart symbol has historically been more sensitive to movements in the second symbol.
- A beta coefficient between `0` and `+1` indicates positive sensitivity, but with smaller movements relative to the second symbol.
- A negative beta indicates that the instruments have historically tended to move in opposite directions.
- A beta coefficient of `0` indicates no linear sensitivity to movements in the second symbol within the fitted regression.
- Beta is not restricted to the range of `-1` to `+1`; values outside this range are valid.
- The indicator includes a horizontal reference level at `0`.
- The calculation uses percentage returns rather than raw prices to measure the relationship between the instruments independently of their nominal price levels.
- The second symbol's historical data is synchronized with the current chart symbol using candle opening timestamps. Candles without matching timestamps are not used.
- A beta value is left empty when the calculation window contains missing return observations or the second symbol's returns have zero variance.
- Beta measures historical linear sensitivity and does not establish causation or guarantee that the relationship will persist.
- Beta can change over time, and historical beta does not guarantee future sensitivity.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Rolling OLS regression beta coefficient of percentage returns
- Calculation type: Rolling Window