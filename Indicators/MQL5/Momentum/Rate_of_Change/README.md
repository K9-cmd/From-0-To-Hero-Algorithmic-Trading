# Rate of Change (ROC) - Overview and Documentation

Custom MQL5-coded momentum indicator that calculates the percentage change in price over a specified lookback period.

The indicator consists of one line in total:
- ROC: Percentage change between the current applied price and its value N periods ago.

The indicator contains 2 configurable inputs:
- N Period: Number of observations used as the lookback period
- Applied Price: Price source used in the calculation (Open, High, Low, Close, Median, Typical and Weighted)

The following mathematical formula was used for the Rate of Change indicator:

$$
ROC_t=\frac{P_t-P_{t-N}}{P_{t-N}}\times100
$$

Where:
- $$\(P_t\)$$ = Current applied price
- $$\(P_{t-N}\)$$ = Applied price N periods ago
- $$\(N\)$$ = Lookback period
- $$\(ROC_t\)$$ = Rate of Change at the current observation

The whole calculation process:

For every valid observation, the indicator:
- Retrieves the current applied price
- Retrieves the applied price N periods ago
- Validates that neither price is equal to zero
- Calculates the percentage change between the two prices
- Assigns the result to the ROC indicator buffer

Usage notes:
- A larger N Period measures price momentum over a longer period
- A smaller N Period responds more quickly to recent price movements
- Positive ROC values indicate upward price momentum
- Negative ROC values indicate downward price momentum
- A ROC value of zero indicates no price change over the selected period
- Larger absolute ROC values indicate greater percentage price movement
- The indicator uses the selected applied price, with closing price as the default

Important:
There are functions included from an MQH file named "MQL5Checks.mqh". Make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling and the indicator will not be able to retrieve the selected applied price or deinitialization reason text.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for this indicator.

Misc Information:
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Indicator type: Momentum
- Calculation method: Percentage price change
- Calculation type: Lookback-based Rate of Change