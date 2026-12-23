# From 0 To Hero: Algorithmic Trading

[![Language: MQL5](https://img.shields.io/badge/Language-MQL5-blue)](https://www.mql5.com/en/docs)
[![Platform: MetaTrader 5](https://img.shields.io/badge/Platform-MetaTrader%205-blue)](https://www.metatrader5.com/)
[![Indicators: 32](https://img.shields.io/badge/Indicators-32-informational)](#indicator-catalog)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Status: In Development](https://img.shields.io/badge/Status-In%20Development-orange)](#roadmap)

An open-source library of **statistical and quantitative indicators for MetaTrader 5**, written in MQL5. The project implements methods from statistics, regression analysis and time-series analysis (rolling moments, linear regression families, persistence and momentum measures) as clean, documented, ready-to-compile indicators.

Every indicator comes with its own documentation: the formula, the inputs, the step-by-step calculation and the practical notes, so you can use it, audit it, or learn from it.

> **Disclaimer:** Everything in this repository is for educational and informational purposes only. It is not financial advice. Trading involves substantial risk of loss. See the [full disclaimer](#disclaimer).

---

## Table of Contents

- [Highlights](#highlights)
- [Indicator Catalog](#indicator-catalog)
- [Quick Start](#quick-start)
- [Repository Structure](#repository-structure)
- [Code Standards and Quality Control](#code-standards-and-quality-control)
- [Roadmap](#roadmap)
- [FAQ](#faq)
- [Bug Reports and Feedback](#bug-reports-and-feedback)
- [Contributing](#contributing)
- [Disclaimer](#disclaimer)
- [License](#license)
- [Author and Contact](#author-and-contact)

---

## Highlights

- **32 indicators** across momentum, statistics, regression analysis and persistence measurement.
- **Documented individually.** Each indicator folder has a README with the mathematics, inputs, calculation steps and usage notes.
- **Readable, consistent code.** Shared structure, clear separation of logic and input validation throughout.
- **Source code only.** Nothing is distributed precompiled, so you always build against your own terminal.
- **MIT licensed.** Use it, modify it, fork it.

---

## Indicator Catalog

The full list of indicators, grouped by category, is in [CATALOG.md](CATALOG.md).

---

## Quick Start

**Requirements:** MetaTrader 5 with MetaEditor (included with the terminal). MetaTrader 4 is not supported.

1. **Download** the repository (`Code` > `Download ZIP`) or clone it:
   ```bash
   git clone https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading.git
   ```
2. **Open your MT5 data folder:** in MetaTrader 5, go to `File` > `Open Data Folder`, then open the `MQL5` directory.
3. **Install the helper library.** Copy `Modules/MQL5/MQL5Checks.mqh` into `MQL5/Include`. Every indicator depends on it.
4. **Install an indicator.** Copy the indicator folder you want (for example `Statistics/Z_Score`) into `MQL5/Indicators`.
5. **Compile.** Open the `.mq5` file in MetaEditor and press `F7`. It should compile with 0 errors and 0 warnings.
6. **Attach to a chart.** In the terminal Navigator, refresh `Indicators` > `Custom` (or restart MT5), then drag the indicator onto a chart and adjust its inputs.

> Each indicator folder has its own README documenting inputs, defaults and calculation details. Read it before using the indicator.

---

## Repository Structure

```text
From-0-To-Hero-Algorithmic-Trading/
│
├── Indicators/
│   └── MQL5/
│       ├── Hurst_Exponent/
│       ├── Momentum/
│       ├── Regressions/
│       │   ├── Alternative_Estimators/
│       │   └── Classical/
│       └── Statistics/
│
├── Modules/
│   └── MQL5/                 # Shared helper libraries (MQL5Checks.mqh, ...)
│
├── CATALOG.md
├── LICENSE
└── README.md
```

- `Indicators/`: custom indicators grouped by category. Each indicator lives in its own folder with its source file and documentation.
- `Modules/`: reusable code shared across the project.

---

## Code Standards and Quality Control

- **Hand-written code.** Every module in this repository is written by hand by the author.
- **Readable by design.** Consistent formatting, commented sections and a uniform file structure across all indicators.
- **Input validation and error handling.** Inputs are checked on initialization, and calculations guard against invalid states such as division by zero or insufficient data.
- **Compile-clean policy.** Nothing is published unless it compiles with **0 errors and 0 warnings**, has no unresolved dependencies, and has had its calculations and structure verified.

A clean compile does not prove the math is right or that an indicator is profitable. Treat every file as software you must test yourself. Verify on a demo account before relying on any output.

---

## Roadmap

The long-term goal is a large, well-documented quantitative toolkit for MetaTrader 5.

- Expand the indicator collection toward 200+ implementations (statistics, calculus-based methods, stochastic processes, linear algebra, forecasting).
- Add volatility estimators and further trend and regime-detection tools.
- Build reusable libraries (regression, statistical functions, volatility calculations).
- Improve validation and documentation tooling.
- Add C++, Python and SQL implementations and example projects in later stages.

---

## FAQ

**Is this free to use?**
Yes. The project is released under the [MIT License](LICENSE). You may use, copy, modify and distribute it, including commercially, as long as you keep the copyright notice and license text.

**Is this financial advice or a trading system?**
No. These are analytical tools for educational and research use. They do not generate guaranteed signals, and past or backtested results do not predict future performance.

**Why is the code not provided compiled?**
A compiled MT5 program (`.ex5`) must match the terminal it runs on, and prebuilt files can fail to load on a different terminal build. Compiling the source in your own MetaEditor avoids this and also lets you read exactly what the code does.

**Does it work on MetaTrader 4?**
No. The code is written for MQL5 and MetaTrader 5.

**An indicator shows nothing at the beginning of the chart. Is that a bug?**
Usually not. Most indicators need a minimum number of bars (their lookback period) before the first value can be computed. See the indicator's README for the required history.

**I get "cannot open include file".**
Copy `Modules/MQL5/MQL5Checks.mqh` into your `MQL5/Include` folder (see [Quick Start](#quick-start)) and recompile.

**Can I use these in my own Expert Advisor or product?**
Yes, under the MIT License. Keep the license notice and copyright in any copies or substantial portions.

**Can I request an indicator or report an error in the math?**
Yes. Open a [GitHub Issue](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading/issues) with the indicator name, what you expected, and what you saw.

**Will there be Expert Advisors and other languages?**
Both are planned. See the [Roadmap](#roadmap).

---

## Bug Reports and Feedback

Found a bug, a typo, or a calculation that looks wrong? Please open a [GitHub Issue](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading/issues) and include:

- The affected indicator and its input settings.
- What you expected versus what happened.
- Steps to reproduce, with the symbol and timeframe if relevant.
- Your MetaTrader 5 build number (`Help` > `About`).

Reports are reviewed and fixed as quickly as possible.

---

## Contributing

This is a solo-maintained project and **pull requests are not accepted**. Issues and suggestions are welcome. You are free to fork the repository and build on it under the terms of the MIT License.

---

## Disclaimer

**Educational purposes only.** All code, indicators, documentation and other material in this repository are provided for educational and informational purposes. Nothing here is financial, investment, tax or legal advice, or a recommendation to buy or sell any asset.

**Trading involves risk.** You can lose some or all of your capital. Past performance, including backtested or historical results, does not guarantee future results. Backtests can be misleading because of overfitting, look-ahead bias, survivorship bias and unrealistic assumptions about costs and execution.

**No warranty.** The software is provided "as is", without warranty of any kind, express or implied. It may contain bugs or errors. Test everything on a demo account before using it with real money.

**No liability.** The author is not liable for any losses or damages arising from the use of this code or its results. You are solely responsible for your own trading decisions and for any code you run.

**Do your own research** and consult a licensed professional before making financial decisions.

---

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 Kaloyan L. ("Limit Test My Life").

---

## Author and Contact

**Kaloyan L.**, known online as **Limit Test My Life**.

- GitHub: [K9-cmd](https://github.com/K9-cmd)
- Discord: `theb1tt33rtruth`
- Bugs and requests: [GitHub Issues](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading/issues)