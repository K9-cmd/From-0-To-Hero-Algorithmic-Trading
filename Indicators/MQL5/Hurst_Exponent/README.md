# Hurst Exponent - Overview and Documentation

Custom MQL5-coded indicator that estimates the Hurst Exponent using Rescaled Range (R/S) analysis and Ordinary Least Squares (OLS) linear regression.

The indicator consists of one line in total:
- Hurst Exponent: Estimates the long-term statistical persistence of a time series based on the scaling behaviour of its Rescaled Range.

The indicator contains 2 configurable inputs:
- N Period: Number of logarithmic returns used in the calculation (requires N+1 price observations).
- Applied Price: Price source used in the calculation (Open, High, Low, Close, Median, Typical and Weighted).

The following mathematical formulas were used for the Hurst Exponent indicator:

$$
r_t=\ln\left(\frac{P_t}{P_{t-1}}\right)
$$

Where:
- $$\(P_t\)$$ = Current price
- $$\(P_{t-1}\)$$ = Previous price
- $$\(r_t\)$$ = Logarithmic return

Mean Return calculation for each subwindow:

$$
\bar{r}=\frac{1}{n}\sum_{i=1}^{n}r_i
$$

Cumulative Deviations calculation:

$$
X_k=\sum_{i=1}^{k}(r_i-\bar{r})
$$

Range calculation:

$$
R(n)=\max(X_k)-\min(X_k)
$$

Standard Deviation calculation:

$$
S(n)=\sqrt{\frac{\sum_{i=1}^{n}(r_i-\bar{r})^2}{n-1}}
$$

Rescaled Range calculation:

$$
\frac{R(n)}{S(n)}
$$

Average Rescaled Range calculation across valid non-overlapping subwindows:

$$
(R/S)_n=\frac{1}{M}\sum_{k=1}^{M}\frac{R_k(n)}{S_k(n)}
$$

Where:
- $$\(n\)$$ = Subwindow length
- $$\(M\)$$ = Number of valid subwindows at the selected scale
- $$\(R_k(n)\)$$ = Range of cumulative deviations for subwindow \(k\)
- $$\(S_k(n)\)$$ = Standard deviation of returns for subwindow \(k\)

The relationship between the Rescaled Range and the window scale is approximated by:

$$
(R/S)_n=c n^H
$$

Applying logarithms:

$$
\ln((R/S)_n)=H\ln(n)+\ln(c)
$$

Where:
- $$\(H\)$$ = Hurst Exponent
- $$\(c\)$$ = Scaling constant
- $$\(n\)$$ = Subwindow length

The Hurst Exponent is estimated as the slope of the linear regression between the logarithmic scales and logarithmic average Rescaled Ranges.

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

Where:
- $$\(x_i=\ln(n_i)\)$$
- $$\(y_i=\ln((R/S)_{n_i})\)$$

Linear Regression Slope calculation:

$$
H=\frac{M\sum XY-\sum X\sum Y}
{M\sum X^2-(\sum X)^2}
$$

The whole calculation process:

For every rolling window, the indicator:
- Retrieves the selected applied price
- Calculates logarithmic returns
- Divides the returns into non-overlapping subwindows at power-of-two scales (16, 32, 64, 128, 256, etc.)
- Calculates the mean return for each subwindow
- Calculates cumulative deviations and their range
- Calculates the standard deviation of returns
- Calculates the Rescaled Range (R/S) for each valid subwindow
- Averages the Rescaled Range values across valid subwindows for each scale
- Applies logarithmic transformations to the scale and average R/S values
- Performs linear regression using the logarithmic observations
- Extracts the Hurst Exponent from the regression slope
- Assigns the result to the indicator buffer

Usage notes:

- A larger N Period uses more historical observations and generally provides a more stable estimate, but responds more slowly to changing market behaviour
- A smaller N Period responds more quickly to recent changes, but can produce less stable estimates
- Hurst Exponent values above 0.5 suggest persistence (trending behaviour)
- Hurst Exponent values below 0.5 suggest anti-persistence (mean-reverting behaviour)
- Hurst Exponent values around 0.5 suggest behaviour consistent with a random walk
- At least 3 valid scales are required for the linear regression calculation
- The default N Period of 256 produces five scales: 16, 32, 64, 128 and 256

Important:

There are functions included from an MQH file named "MQL5Checks.mqh", make sure to have it in your include folder located in your MT5 root folder. If you do not properly install the file, you will encounter errors when compiling, and the applied price retrieval function will not be available.

The needed include file is located in this repository under "Modules/MQL5/" and is named "MQL5Checks.mqh".

There are no more dependencies for this indicator.

Misc Information:
- Platform designed for: MetaTrader 5 (MT5)
- Language used: MQL5
- Estimation method: Rescaled Range (R/S) Analysis
- Regression method: Ordinary Least Squares (OLS)
- Calculation type: Rolling Hurst Exponent