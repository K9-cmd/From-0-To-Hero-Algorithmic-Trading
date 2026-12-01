# Kaufman's Efficiency Ratio - Overview and Documentation

Custom MQL5-coded indicator that calculates Kaufman's Efficiency Ratio (ER), a technical analysis indicator that measures the efficiency of price movement over a configurable period.

The indicator compares the absolute net price change over a specified period against the sum of absolute individual price movements within that same period. The resulting value ranges from 0 to 1, indicating how efficiently price is moving.

Indicator Lines and Buffers

- ERBuffer: Main indicator buffer displaying the Efficiency Ratio.
- NetChangeBuffer: Calculation buffer storing the absolute net price change over the selected period.
- TotalMovementBuffer: Calculation buffer storing the sum of absolute individual price movements over the selected period.

Only the `ERBuffer` is displayed in the indicator window. The remaining buffers are used internally for calculations.

Configurable Inputs

- Applied: Selects the applied price used in the calculation. Default: `PRICE_CLOSE`.
- ERPeriod: Defines the number of price movements included in the calculation. Default: `20`.

Mathematical Formulas

Net Change

$$
NetChange = |P_t-P_{t-N}|
$$

Total Movement

$$
TotalMovement = \sum_{i=0}^{N-1}|P_{t-i}-P_{t-i-1}|
$$

Efficiency Ratio

$$
ER_t = \frac{|P_t-P_{t-N}|}{\sum_{i=0}^{N-1}|P_{t-i}-P_{t-i-1}|}
$$

Where:

$$
- \(P_t\) = Current applied price.
- \(P_{t-N}\) = Applied price N periods ago.
- \(N\) = Configurable Efficiency Ratio period.
- \(ER_t\) = Efficiency Ratio at the current bar.
$$

If Total Movement equals zero, the indicator returns `EMPTY_VALUE` to prevent division by zero.

Calculation Process

1. Calculate the absolute difference between the current applied price and the applied price `ERPeriod` bars ago.
2. Calculate the total movement by summing the absolute differences between consecutive applied prices over the selected period.
3. Divide the Net Change by the Total Movement to obtain the Efficiency Ratio.
4. Store the resulting value in the main indicator buffer.

Usage Notes

- Values approaching 1 indicate more efficient and directional price movement.
- Values approaching 0 indicate less efficient and more choppy price movement.
- Intermediate values indicate varying degrees of directional efficiency.
- The indicator measures movement efficiency, not trend direction.
- The Efficiency Ratio is commonly used in adaptive trading systems, including Kaufman's Adaptive Moving Average (KAMA).

Important

- A minimum of `ERPeriod + 1` price values is required to calculate a valid result.
- The calculation uses absolute price differences.
- When total movement is zero, the output is set to `EMPTY_VALUE`.
- The indicator does not independently determine market direction or guarantee future price movements.

Dependencies

This indicator requires the following custom include file:

- `MQL5Checks.mqh`

The include file is available in the repository under `Modules/MQL5/`.

To install the dependency, copy `MQL5Checks.mqh` into the `MQL5/Include/Modules/MQL5/` directory within your MetaTrader 5 terminal's data folder.

There are no more dependencies for this indicator.

Misc Information

- Platform designed for: MetaTrader 5
- Language used: MQL5
- Regression method: Not applicable
- Channel method: Not applicable
- Calculation type: Rolling Efficiency Ratio