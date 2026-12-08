# Brent Crude Oil Volatility Forecasting

**Volatility Clustering, Persistence, and Adaptive Prediction Intervals**

A reproducible R analysis of daily Brent crude oil spot prices using ARIMA and GARCH models.

## Overview

How persistent is volatility in Brent prices, and how does modeling it change the uncertainty around the next quoted price? The analysis compares two one-step prediction intervals with the same ARIMA point forecast. One uses a constant innovation variance, and the other uses a GARCH forecast of the conditional variance.

![Training-sample log Brent prices and GARCH conditional variance, with high- and low-volatility periods highlighted](figures/figure7_brent_conditional_variance.png)

[Analysis notebook](notebooks/Project2.ipynb) · [Historical prediction intervals](figures/figure8_brent_historical_intervals.png) · [Standardized residual Q–Q plot](figures/figure9_brent_standardized_residual_qq.png)

## Dataset

The U.S. Energy Information Administration's **Europe Brent Spot Price FOB** series contains daily prices in U.S. dollars per barrel, without seasonal adjustment. The [frozen CSV](data/raw/DCOILBRENTEU_2026-12-07.csv) contains 1,305 rows and 1,264 published prices. The first **1,263 quotations**, from December 1, 2021 through November 30, 2026, form the training sample. The **December 1, 2026** quotation is the single holdout. A forecast step advances to the next published quotation. [FRED series](https://fred.stlouisfed.org/series/DCOILBRENTEU) · [EIA series](https://www.eia.gov/dnav/pet/hist/RBRTED.htm) · [Data provenance and audit](data/README.md)

## Methodology and key findings

The log price is highly persistent. First differencing reduces that persistence and leaves 1,262 log changes. The rolling standard deviation still shows distinct periods of high and low volatility, particularly in spring 2022 and spring 2026 compared with early 2024.

AICc selects **ARIMA(2,1,2) without drift** from 18 candidate mean models, with $p,q=0,1,2$ and both drift settings. The selected model's AICc is **−5478.102**. Adding drift raises it by 1.897. Adjusted Ljung–Box tests suggest some residual autocorrelation, with conventional p-values interpreted cautiously under time-varying variance. The squared residuals show volatility clustering. [Mean model comparison](results/mean_model_comparison.csv)

The second stage compares **ARCH(0)–ARCH(10)** and **GARCH(1,1)** on the 1,262 aligned ARIMA residuals. The course's AICc criterion uses the package likelihoods and a common penalty sample size of 1,262. It selects **GARCH(1,1)** with AICc **−5828.047**, 62.541 points below ARCH(9). The fitted variance recursion is

$$
h_t = 8.33533\times 10^{-6} + 0.087055\,\varepsilon_{t-1}^2
      + 0.904432\,h_{t-1}.
$$

The estimated persistence, $\hat{\alpha}+\hat{\beta}=0.99149$, implies slow decay of variance shocks and a finite model-implied unconditional shock variance of 0.0009791. [Variance model comparison](results/variance_model_comparison.csv)

## One-step forecast and evaluation

From the November 30 training origin, both models forecast a December 1 log price of **4.594626**. The intervals below are on the natural-log scale.

| Model | Forecast standard error | Nominal 95% prediction interval | Width | Covers holdout |
| --- | ---: | --- | ---: | --- |
| ARIMA only | 0.027550 | [4.540629, 4.648622] | 0.107993 | Yes |
| ARIMA–GARCH(1,1) | 0.034560 | [4.526890, 4.662362] | 0.135472 | Yes |

The GARCH interval is **25.45% wider** at this forecast origin. Both intervals cover the observed **$98.28 per barrel** (log price **4.587821**). [Forecasts](results/one_step_forecasts.csv) · [Holdout evaluation](results/holdout_evaluation.csv)

Across the training sample, the GARCH interval covered **1,201 of 1,261** usable quotations (95.24%). Standardization reduced excess kurtosis from 4.461 to 1.236 on the same dates, with departures from normality remaining in both tails. [Diagnostic results](results/diagnostics.csv)

## Reproducibility

From the repository root, create the [Conda environment](environment.yml) and run the [reproduction script](scripts/reproduce.py).

```bash
conda env create -f environment.yml
conda activate brent-volatility
python scripts/reproduce.py
```

The reference run uses macOS `osx-64`, R 4.5.3, and Python 3.14.10. On that platform, use the [explicit package lock](environment-osx-64.lock) to install the exact package builds in place of `conda env create`.

```bash
conda create --name brent-volatility --file environment-osx-64.lock
```

The script starts a fresh R kernel and executes Phase 0 through the final evaluation in order. Notebook checks cover the snapshot hash, the training split, residual and interval alignment, and the locked forecast. After environment setup the run uses the bundled snapshot and needs no network or API key.

| Path | Contents |
| --- | --- |
| [`notebooks/Project2.ipynb`](notebooks/Project2.ipynb) | Source analysis, with cell outputs cleared |
| [`data/`](data/) | Frozen FRED data, missing-price audit, and provenance |
| [`figures/`](figures/) | Reference PNG and vector PDF figures |
| [`results/`](results/) | Reference CSV tables for model comparisons, forecasts, diagnostics, and holdout evaluation |
| `build/` | Regenerated figures and tables, aligned RDS objects, R session information, and `Project2.executed.ipynb` |

To open the source notebook in an existing Jupyter interface, register the project's R kernel from the activated environment.

```bash
Rscript -e 'IRkernel::installspec(name="brent-volatility-r", displayname="R (Brent volatility)", user=TRUE)'
```

## Limitations

The historical coverage estimate uses parameters fitted over the full training sample. The single holdout shows whether each interval covered one quotation. Estimating future coverage would require more out-of-sample forecasts. The Gaussian intervals also rely on a distributional assumption that the standardized residuals do not fully support.

## Acknowledgments

Developed for Professor Clifford Hurvich's STAT-GB 6018 *Forecasting Time Series Data* course at NYU Stern. Data attribution and release details are in the [data README](data/README.md).
