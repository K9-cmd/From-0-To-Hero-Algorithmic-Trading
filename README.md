# From 0 To Hero - Algorithmic Trading

[![MQL5](https://img.shields.io/badge/Language-MQL5-blue)](https://www.mql5.com/en/docs)
[![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue)](https://www.metatrader5.com/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Status](https://img.shields.io/badge/Status-In%20Development-orange)](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading)

A collection of custom MQL5 indicators, statistical tools, mathematical implementations, and reusable modules for algorithmic trading.

This project is created just to save and preserve my creations to use them later, open repo for the purpose if someone finds it useful, they can have it ;)

## Project Scope

The repository covers several areas of algorithmic trading:

- **Technical Indicators:** Custom implementations of technical analysis tools.
- **Statistics:** Statistical methods and measurements applied to financial data.
- **Mathematical Models:** Mathematical concepts used in quantitative analysis.
- **Reusable Modules:** Shared functions and utilities for MQL5 development.
- **Research:** Exploring and implementing different approaches to market analysis.

The project is continuously evolving, with new implementations and improvements added over time.

## Repository Structure

```text
From-0-To-Hero-Algorithmic-Trading/
│
├── Indicators/
│   └── MQL5/
│       ├── Momentum/
│       ├── Statistics/
│       ├── Regressions/
│       └── Husrt_Exponent/
│
├── Modules/
│   └── MQL5/
│
├── .gitignore
├── LICENSE
└── README.md
```

- `Indicators/` - Custom MQL5 indicators organized by category.
- `Modules/` - Reusable functions and supporting code.

## Development Standards

Anything i ever code i try to keep consistent readable format of code, using comments to separate logic and ease up eye soreness. The code can get bigger, complicated but i aim for readability. 

- Everything in this repo is also updated and maintained constantly if it needs to, so updates such as bug fixes, new functions and new features are to follow up.
- Artificial Intelligence is not used across the developement of any module, everything is purely hand-coded and i want to keep it that way to actually gain experience in coding.
- I try to keep stuff in order as much as i can, sometimes i leave small cosmetical mistakes such as typos inside descriptions and mistakes that does not affect performance of the program. (i try to fix them wherever i can, bare with me)



## Testing & Quality Control
Each program no matter if its indicator, a library, or a indicator or whatever other type must compile clean. What does that mean? It must not have ANY warnings or errors for it to be committed to this repo. Sometimes problems escape the compiler and sometimes i mess up the mathematical calculations which leads to the indicator being committed with errors that i just didn't see. Please report any bugs you find, any typos and anything that doesn't look right, i will try to get back to it ASAP. 

Personally i just upload them when i verified the following points:

- Compiles 0 errors and 0 warnings (Ofcourse doesn't always prove that it works correctly)
- No library <include> problems or indirect problems caused from 3rd party modules
- Correct calculation and code structure
- Sufficient error handling (error checks in inputs, error validation and proper back-up in case of critical failure)

Therefore you should always perform tests and treat any file here stored as not fully tested and proven to work. Please backtest them before trusting them with your own money!

## Roadmap
The official target for this repo and overall developement in my github is to accumulate indicators, libraries and EA's to use in my trading and investing. I do upload most of it for free just because idc if anyone uses it or not. But however im not responsible for any losses caused by my solutions as per License.

- Expanding the technical indicator collection.
- Developing statistical and mathematical tools.
- Building reusable MQL5 modules and libraries.
- Improving testing and verification.
- Exploring more advanced algorithmic trading concepts.
- Learning Advanced programming
- Building up knowledge base

## Bug Reports & Feedback

Found a bug or have a suggestion?

Feel free to open a [GitHub Issue](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading/issues).

Please include the affected implementation, a description of the problem, and steps to reproduce it where possible.

All contributions and proposed changes are subject to maintainer review.

## Disclaimer

All code and implementations are provided for educational and informational purposes only.

Nothing in this repository constitutes financial or investment advice. Trading involves risk, and past or backtested performance does not guarantee future results.

Backtests may be affected by overfitting, look-ahead bias, survivorship bias, and unrealistic execution assumptions.

The software is provided "as is", without warranties of any kind. Users are responsible for testing and verifying implementations before use and for their own trading decisions.

This project is licensed under the [MIT License](LICENSE).
