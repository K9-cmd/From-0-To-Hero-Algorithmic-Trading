# Rolling Correlation - Overview and Documentation

Custom MQL5-coded indicator that calculates the rolling Pearson correlation coefficient between the applied prices of the current chart symbol and a configurable second symbol. It measures the strength and direction of the linear relationship between the percentage returns of two financial instruments over a configurable period.

The indicator has 3 configurable inputs:

- Applied: Determines the applied price used for both symbols in the calculation. Default: PRICE_CLOSE.
- NPeriod: Defines the lookback period used to calculate the rolling Pearson correlation coefficient. Default: 20.
- SecondSymbol: Defines the second financial instrument to compare against the current chart symbol. Default: GBPUSD.

The Pearson correlation coefficient is calculated using the following formula:

$$
r_t = \frac{N\sum XY-(\sum X)(\sum Y)}
{\sqrt{[N\sum X^2-(\sum X)^2][N\sum Y^2-(\sum Y)^2]}}
$$

Where:

$$
- \(r_t\) - Current Pearson correlation coefficient.
- \(N\) - Selected lookback period.
- \(X\) - Percentage returns of the current chart symbol.
- \(Y\) - Percentage returns of the second symbol.
- \(\sum X\) - Sum of the first symbol's percentage returns.
- \(\sum Y\) - Sum of the second symbol's percentage returns.
- \(\sum X^2\) - Sum of squared percentage returns of the first symbol.
- \(\sum Y^2\) - Sum of squared percentage returns of the second symbol.
- \(\sum XY\) - Sum of the products of corresponding percentage returns.
$$

The percentage return for each symbol is calculated using the following formula:

$$
R_t = \frac{P_t-P_{t-1}}{P_{t-1}}\times 100
$$

Where:

$$
- \(R_t\) - Current percentage return.
- \(P_t\) - Current applied price.
- \(P_{t-1}\) - Previous applied price.
$$

The whole calculation process:

1. Retrieve the historical price data of the selected second symbol using `CopyRates()`.
2. Synchronize the second symbol's price data with the current chart symbol by matching candle opening timestamps.
3. Retrieve the selected applied price for both symbols using `GetAppliedPrice()`.
4. Calculate the percentage returns of both symbols using the current and previous applied prices.
5. Calculate the rolling sums of both return series, their squared values, and their corresponding products over the selected period.
6. Calculate the Pearson correlation coefficient using the rolling sums.
7. Constrain the resulting coefficient to the valid range of `-1` to `+1` to account for minor floating-point rounding errors.
8. Store the resulting values in `CorrelationBuffer[]`.

Usage notes:

- A correlation coefficient of `+1` indicates a perfect positive linear relationship between the two return series.
- A correlation coefficient of `0` indicates no linear correlation between the two return series.
- A correlation coefficient of `-1` indicates a perfect negative linear relationship between the two return series.
- Positive values indicate that both instruments generally move in the same direction.
- Negative values indicate that the instruments generally move in opposite directions.
- Values closer to `+1` or `-1` indicate a stronger linear relationship.
- Values closer to `0` indicate a weaker linear relationship.
- The indicator includes a horizontal reference level at `0`.
- The calculation uses percentage returns rather than raw prices to measure the relationship between the instruments independently of their nominal price levels.
- The second symbol's historical data is synchronized with the current chart symbol using candle opening timestamps. Candles without matching timestamps are not used.
- A correlation value is left empty when the calculation window contains missing return observations or either return series has zero variance.
- Correlation measures linear association and does not establish causation or guarantee that the relationship will persist.
- Correlation can change over time, and historical correlation does not guarantee future correlation.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical indicator
- Calculation method: Rolling Pearson correlation coefficient of percentage returns
- Calculation type: Rolling Window