# Z-Score - Overview and Documentation

Custom MQL5-coded indicator that calculates the Z-Score of an applied price over a configurable period. It measures how many standard deviations the current price is away from its rolling arithmetic mean, providing a statistical representation of price deviation from its average.

The indicator has 2 configurable inputs:

- Applied: Determines the applied price used in the calculation. Default: PRICE_CLOSE.
- ZPeriod: Defines the lookback period used to calculate the rolling mean and standard deviation. Default: 20.

The Z-Score is calculated using the following formula:

$$
Z_t = \frac{x_t-\mu_t}{\sigma_t}
$$

Where:

$$
- \(Z_{t}\) - Current Z-Score value.
- \(x_{t}\) - Current applied price.
- \(\mu_{t}\) - Rolling arithmetic mean over the selected period.
- \(\sigma_{t}\) - Rolling population standard deviation over the selected period.
$$

The whole calculation process:

1. Retrieve the selected applied price for each bar using `GetAppliedPrice()`.
2. Calculate the rolling arithmetic mean over the selected period.
3. Calculate the squared differences between each price observation and the corresponding rolling mean.
4. Calculate the population standard deviation by dividing the sum of squared differences by the selected period and taking the square root.
5. Calculate the Z-Score by subtracting the rolling mean from the current applied price and dividing the result by the standard deviation.
6. Store the resulting values in `ZScoreBuffer[]`.

Usage notes:

- A Z-Score of `0` indicates that the current price is equal to its rolling mean.
- Positive values indicate that the current price is above its rolling mean.
- Negative values indicate that the current price is below its rolling mean.
- A value of `+2` indicates that the current price is two standard deviations above its rolling mean.
- A value of `-2` indicates that the current price is two standard deviations below its rolling mean.
- The indicator includes horizontal reference levels at `0`, `+2` and `-2`.
- The calculation uses population standard deviation, dividing by the selected period rather than the period minus one.
- When the standard deviation is zero, the Z-Score output is left empty to prevent division by zero.
- Extreme Z-Score readings indicate statistical distance from the mean and do not guarantee a price reversal.

Important:

This indicator uses the custom `MQL5Checks.mqh` helper library. Make sure to place the file inside the `Include` directory of your MetaTrader 5 installation.

The library is available in the repository under `Modules/MQL5/` and is used for retrieving applied prices and obtaining deinitialization reason descriptions.

There are no more dependencies or external libraries required.

Misc Information:

- Platform: MetaTrader 5
- Language: MQL5
- Indicator type: Statistical oscillator
- Calculation method: Rolling arithmetic mean and population standard deviation
- Calculation type: Rolling Window