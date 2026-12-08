# Brent crude oil data

## Source and frozen input

The U.S. Energy Information Administration publishes daily **Europe Brent Spot Price FOB** observations in U.S. dollars per barrel. FRED distributes the series as **DCOILBRENTEU**, *Crude Oil Prices: Brent - Europe*, without seasonal adjustment. [EIA daily history](https://www.eia.gov/dnav/pet/hist/RBRTED.htm) · [FRED series](https://fred.stlouisfed.org/series/DCOILBRENTEU)

The [frozen CSV](raw/DCOILBRENTEU_2026-12-07.csv) matched the [bounded FRED download](https://fred.stlouisfed.org/graph/fredgraph.csv?id=DCOILBRENTEU&cosd=2021-12-01&coed=2026-12-01) byte for byte when verified on **December 7, 2026 at 01:38:10 ET**. The latest price available at verification was dated **December 1, 2026**, from the **December 2, 2026 EIA release**. The filename records the verification date. Use this file for reproduction because later source downloads can incorporate revisions.

| Field | Value |
| --- | --- |
| Columns | `observation_date`, `DCOILBRENTEU` |
| Raw date range | 2021-12-01 through 2026-12-01 |
| Raw rows | 1,305 |
| Missing price rows | 41 |
| Valid prices | 1,264 |
| Training sample | 1,263 published prices, 2021-12-01 through 2026-11-30 |
| Holdout | 1 published price, 2026-12-01 |
| SHA-256 | `7190db02e52a9a257dc1ac5ebe445a281751c4e5fc5748b070043dcdf653d670` |

## Missing prices and the modeling index

The CSV has a row for every weekday in the window. Its 41 blank price cells match blanks in the EIA daily history and coincide with bank holidays in England and Wales. EIA reports prices on two other bank holidays in the window, January 3 and June 3, 2022. The analysis retains all published prices and excludes the verified source blanks without imputation. The [date-by-date audit](brent_missing_audit.csv) records the treatment and evidence for every blank. [UK government bank holiday calendar](https://www.gov.uk/bank-holidays)

After the blanks are excluded, the forecasting index advances by one for each published quotation. Consecutive quotations can be several calendar days apart. The last quotation is held out until the two prediction intervals have been computed from the training sample.

## Attribution

Source: U.S. Energy Information Administration, *Europe Brent Spot Price FOB* (December 2, 2026 release), distributed as *Crude Oil Prices: Brent - Europe* (DCOILBRENTEU) by FRED, Federal Reserve Bank of St. Louis. The snapshot was verified on December 7, 2026. FRED labels this series public domain with citation requested, and EIA requests acknowledgment of the agency and publication date. [FRED series information](https://fred.stlouisfed.org/series/DCOILBRENTEU) · [EIA reuse policy](https://www.eia.gov/about/copyrights_reuse.php)
