# Rolling Linear Regression Channel - Overview and Documentation
Custom MQL5-coded indicator that calculates a rolling linear regression with channels using Ordinary Least Squares (OLS) method.

The indicator consists of three lines in total:
- Middle: The linear regression trendline
- Upper:  Regression line + residual standard error (Upper channel)
- Lower:  Regression line - residual standard error (Lower channel)

The indicator contains 3 configurable inputs:
- N Period:         Number of observations used for the regresseion (aka candlesticks)
- Applied Price:    Price source used in the calculation (Open, High, Low, Close, Median, Typical and Weighted)
- StdDev:           Multiplier controlling channel width

The following mathematical formulas were used for the linear regression indicator:

$$
\hat{y}=a+bx
$$

Where:
- (a) = Intercept
- (b) = Slope
- (x) = Observation index
- (\hat{y}) = Predicted price

Summations used:

$$
\sum X=\sum x_i
$$

$$
\sum Y=\sum y_i
$$

$$
\sum XY=\sum x_i y_i
$$

$$
\sum X^2=\sum x_i^2
$$

Regression slope calculation:

$$
b=\frac{N\sum XY-\sum X\sum Y}
{N\sum X^2-(\sum X)^2}
$$

Regression intercept calculation:

$$
a=\frac{\sum Y-b\sum X}{N}
$$

Predicted Values calculation:

$$
\hat{y}_i=a+bx_i
$$

Residuals calculation:

$$
e_i=y_i-\hat{y}_i
$$

Residual Sum of Squares calculation:

$$
RSS=\sum_{i=0}^{N-1}e_i^2
$$

Standard Error for regression calculation:

$$
SE=\sqrt{\frac{RSS}{N-2}}
$$

Upper & Lower Channel calculations:
The middle line is evaluated at the newest observation, where (x=N-1):

$$
Middle=a+b(N-1)
$$

Upper channel:

$$
Upper=Middle+(StdDev\times SE)
$$

Lower channel:

$$
Lower=Middle-(StdDev\times SE)
$$

The whole calculation process:
For every rolling window, the indicator:
- Retrieves the selected applied price
- Calculates the required summations
- Calculates the regression slope and intercept
- Calculates predicted values and residuals
- Calculates RSS and residual standard error
- Calculates the middle line and the channels
- Assings the result to their respective indicator buffer

Usage notes:
- A larger N Period uses more historical observations
- A smaller N Period responds more quickly to recent price movements
- Increasing and Decreasing StdDev has impact on channles widining or narrowing
- Positive regression slope indicates an upward trend, a negative slope indicates a downward trend
- At least 3 observations are required for the residual standard error calculation (if your chart for some reason has only 2 candles, please give it atleast 3 lol)

Important:
There are functions included from MQH file named "MQL5Checks.mqh", make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors with compiling, and even if you somehow compile it (which i doubt), you will face price input failures that will result in a non-working indicator. 

There are no more dependencies for this indicator, for your ease of use: I individually placed the needed library in the folder "Included" inside where this documentation is placed, enjoy!

Misc Information:
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Regression method: Ordinary Least Squares (OLS)
- Channel methodL: Residual standard error
- Calculation type: Rolling Linear Regression

