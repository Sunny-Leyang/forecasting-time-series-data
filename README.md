# STAT-GB 6018 · Forecasting Time Series Data

NYU Stern · Professor Clifford Hurvich

Two reproducible studies start with the same Box–Jenkins workflow and ask different questions about uncertainty. The first tests how the innovation distribution changes a long-horizon forecast band. The second tests how current volatility changes the uncertainty of the next published quote.

[Project 1: Industrial production](#project-1--us-industrial-production) · [Project 2: Brent crude oil](#project-2--brent-crude-oil) · [Reproduce the analyses](#reproduce-the-analyses)

## Project 1 · U.S. industrial production

**How sensitive are 50-month prediction intervals to the distribution of forecast shocks?**

The study fits a no-drift ARIMA(2,1,0) to 240 monthly observations of the seasonally adjusted U.S. industrial production index. It compares Gaussian prediction intervals with intervals from 20,000 simulated paths using resampled residuals. The bootstrap interval is 21.7% narrower at one month and 12.6% wider at 12 months, illustrating that sensitivity varies with the horizon.

![Monthly U.S. industrial production and 50-month ARIMA forecasts with Gaussian 95% prediction intervals](projects/industrial-production/figures/figure_4_forecast.png)

[Project overview](projects/industrial-production/README.md) · [Final report](projects/industrial-production/Project%201.pdf) · [Executed Python notebook](projects/industrial-production/notebooks/01_indpro_analysis.ipynb) · [Forecast comparison](projects/industrial-production/results/bootstrap_comparison.csv)

## Project 2 · Brent crude oil

**How does a conditional volatility forecast change the prediction interval for the next Brent quote?**

The study fits a no-drift ARIMA(2,1,2) to 1,263 published Brent quotes and a GARCH(1,1) to the ARIMA innovations. The GARCH interval is 25.45% wider at the final forecast origin. Both nominal 95% intervals cover the December 1, 2026 holdout of $98.28 per barrel.

![Training-sample log Brent spot prices and fitted GARCH conditional variance, with volatile and quiet periods marked](projects/brent-volatility/figures/figure7_brent_conditional_variance.png)

[Project overview](projects/brent-volatility/README.md) · [R notebook](projects/brent-volatility/notebooks/Project2.ipynb) · [Historical intervals](projects/brent-volatility/figures/figure8_brent_historical_intervals.png) · [Holdout results](projects/brent-volatility/results/holdout_evaluation.csv)

## Reproduce the analyses

From the course repository root, enter the project directory and use the environment specified in its README. Each directory includes its own frozen dataset, figures, results, and script.

| Project | Working directory | Environment | How to reproduce |
| --- | --- | --- | --- |
| U.S. industrial production | `projects/industrial-production` | Python 3.13.5, pinned requirements | [Setup and commands](projects/industrial-production/README.md#reproducibility) |
| Brent crude oil | `projects/brent-volatility` | R 4.5.3, Conda environment and macOS `osx-64` lock | [Setup and commands](projects/brent-volatility/README.md#reproducibility) |

The industrial production runner regenerates its checked-in notebook outputs, figures, and results in place. Run it in a clean checkout if you want to keep your reference outputs handy. The Brent runner writes its executed notebook and regenerated files to its own `build/` directory.

## Original repositories

Each project directory contains a snapshot of the original standalone repository. The original repositories retain their Git history.

- [U.S. Industrial Production Forecasting](https://github.com/Sunny-Leyang/industrial-production-forecasting) · [Imported revision](https://github.com/Sunny-Leyang/industrial-production-forecasting/tree/a2c33dc90a2e3f0bc5cd72590a87dfc45f6893f5)
- [Brent Crude Oil Volatility Forecasting](https://github.com/Sunny-Leyang/brent-volatility-forecasting) · [Imported revision](https://github.com/Sunny-Leyang/brent-volatility-forecasting/tree/d7a54d1877fc84872fb36e38a5defe51163e870c)
