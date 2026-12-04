# From 0 To Hero - Algorithmic Trading

[![MQL5](https://img.shields.io/badge/Language-MQL5-blue)](https://www.mql5.com/en/docs)
[![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue)](https://www.metatrader5.com/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Status](https://img.shields.io/badge/Status-In%20Development-orange)](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading)

A collection of custom MQL5 indicators, statistical tools, mathematical implementations, and reusable modules for algorithmic trading.

This project focuses on understanding and implementing quantitative concepts through clean code, mathematical accuracy, and proper documentation.

---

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
│       └── ...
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

Implementations aim to follow a consistent set of coding practices:

- Modular code with separate calculation functions.
- Clear naming conventions and readable structure.
- Proper input validation and boundary checks.
- Correct indicator buffer initialization and management.
- Avoiding unnecessary calculations and code duplication.
- Mathematical formulas documented alongside their implementations.

## Testing & Quality Control
Each implementation is released only when it compiles with 0 errors and 0 warnings as minimum benchmark, most if not all tools currently stored here should be checked individually for working calculations and display of data.

Personally i just upload them when i verified the following points:

- Compiles 0 errors and 0 warnings (Ofcourse doesn't always prove that it works correctly)
- No library <include> problems or indirect problems caused from 3rd party modules
- Correct calculation and code structure
- Sufficient error handling

Therefore you should always perform tests and treat any file here stored as not fully tested and proven to work. Please backtest them before trusting them with your own money!

## Roadmap

Planned development includes:

- Expanding the technical indicator collection.
- Developing statistical and mathematical tools.
- Building reusable MQL5 modules and libraries.
- Improving testing and verification.
- Exploring more advanced algorithmic trading concepts.

## Bug Reports & Feedback

Found a bug or have a suggestion?

Feel free to open a [GitHub Issue](https://github.com/K9-cmd/From-0-To-Hero-Algorithmic-Trading/issues).

Please include the affected implementation, a description of the problem, and steps to reproduce it where possible.

All contributions and proposed changes are subject to maintainer review.

## License

This project is licensed under the [MIT License](LICENSE).

## Disclaimer

All code and implementations are provided for educational and informational purposes only.

Nothing in this repository constitutes financial or investment advice. Trading involves risk, and past or backtested performance does not guarantee future results.

Backtests may be affected by overfitting, look-ahead bias, survivorship bias, and unrealistic execution assumptions.

The software is provided "as is", without warranties of any kind. Users are responsible for testing and verifying implementations before use and for their own trading decisions.
