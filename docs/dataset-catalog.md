# Energinet Data Service — Dataset Catalog

Source: [https://api.energidataservice.dk/meta/Dataset](https://api.energidataservice.dk/meta/Dataset)
Metadata fetched: 2026-03-31

This document records all datasets from the Energinet Data Service API, their schemas, resolutions, filter fields, and implementation notes. Datasets marked **(Discontinued)** are legacy and not prioritised for implementation.

---

## Quick-Reference: Filter Field Patterns

Understanding filter field naming is critical — the `_prepare_api` implementation must use the correct field name per dataset:

| Filter field | Used by |
|---|---|
| `TimeUTC` | Most electricity datasets (AfrrReservesNordic, mFRRCapacityMarket, ImbalancePrice, GenerationProdTypeExchange, DayAheadPrices, etc.) |
| `HourUTC` | FCR/FFR, ForeignExchange, Forecasts_Hour, InertiaNordicSyncharea, DeclarationProduction, EntryExitGasquality, GasComposition, StorageNomination |
| `Minutes5UTC` | ElectricityProdex5MinRealtime, CO2Emis, CO2EmisProg |
| `Minutes1UTC` | PowerSystemRightNow |
| `TimeMsUTC` | Millisecond-precision datasets (AfrrEnergyActivation, AfrrLfcActivationLimits, AfrrPicassoCorrections, AfrrBorderAvailableTransferCapacity) |
| `GasDay` | All gas capacity/balance/storage daily datasets |
| `ValidFrom` | DatahubPricelist (validity-period based, not a time-series) |
| `Date` | ConsumptionGridAreaHour |

---

## Valid Bidding Zones per Dataset

| Dataset | Valid PriceArea values |
|---|---|
| AfrrReservesNordic | DK1, DK2, FI, NO1, NO2, NO3, NO4, NO5, SE1, SE2, SE3, SE4 |
| mFRRCapacityMarket | DK1, DK2, DE, NO2, SE3, SE4 |
| MfrrEnergyActivationMarket | DK1, DK2, DE, NO2, SE3, SE4 |
| ImbalancePrice | DK1, DK2 |
| DayAheadPrices | DK1, DK2, DE, NO2, SE3, SE4 |
| GenerationProdTypeExchange | DK1, DK2, DE, NO2, SE3, SE4 |
| ForeignExchange | DK1, DK2 (+ DK aggregate) |
| FcrNdDK2 | DK2, SE1, SE2, SE3, SE4 |
| CO2Emis / CO2EmisProg | DK1, DK2 |
| ConsumptionGridAreaHour | DK1, DK2 (+ GridArea sub-zones) |
| FcrDK1 | N/A — no zone filter (DK1-specific) |
| FFRDK2 | N/A — no zone filter (DK2-specific) |
| PowerSystemRightNow | N/A — national/per-interconnector |
| InertiaNordicSyncharea | N/A — Nordic aggregate |
| All gas datasets | N/A — no PriceArea column |

---

## 1. Ancillary Services (Electricity Balancing & Reserves)

### AfrrReservesNordic
**Title:** aFRR, Capacity Market
**Resolution:** PT1H | **Filter:** `TimeUTC` | **PriceArea:** Yes (DK1, DK2, FI, NO1–5, SE1–4)
**Data from:** 2022-12-08 | **Updated:** Daily ~09:00 CET
**Chunking:** Month(6) recommended

| Column | Type | Unit |
|---|---|---|
| TimeUTC | datetime | — |
| TimeDK | datetime | — |
| PriceArea | string | — |
| UpDemandMW | number | MW |
| UpProcuredMW | number | MW |
| UpPriceEUR | number | EUR/MW |
| UpPriceDKK | number | DKK/MW |
| DownDemandMW | number | MW |
| DownProcuredMW | number | MW |
| DownPriceEUR | number | EUR/MW |
| DownPriceDKK | number | DKK/MW |

---

### mFRRCapacityMarket
**Title:** mFRR, Capacity Market
**Resolution:** PT1H | **Filter:** `TimeUTC` | **PriceArea:** Yes
**Data from:** 2023-06-21 | **Updated:** Daily ~09:00 CET
**Schema:** Identical to `AfrrReservesNordic`

| Column | Type | Unit |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| PriceArea | string | — |
| UpDemandMW / UpProcuredMW | number | MW |
| UpPriceEUR / UpPriceDKK | number | EUR/MW, DKK/MW |
| DownDemandMW / DownProcuredMW | number | MW |
| DownPriceEUR / DownPriceDKK | number | EUR/MW, DKK/MW |

> **Note:** Same schema as `AfrrReservesNordic` — can share `ResponseAPI` type and `_get_data` parsing.

---

### MfrrCapacityMarketExtra
**Title:** mFRR, Capacity Market, Extra Auctions
**Resolution:** PT1H | **Filter:** `TimeUTC` | **PriceArea:** Yes
**Schema:** Identical to `mFRRCapacityMarket` (afternoon extra auction procurement)

> **Note:** Same schema as above — can share parsing logic.

---

### MfrrEnergyActivationMarket
**Title:** mFRR Energy Activation Market
**Resolution:** PT15M | **Filter:** `TimeUTC` | **PriceArea:** Yes
**Data from:** 2025-03-04 | **Updated:** PT15M (near real-time)

| Column | Type | Notes |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| PriceArea | string | — |
| mFRR_SAReqUpMW | integer | Scheduled Activation, up |
| mFRR_SAPriceUpEUR | number | — |
| mFRR_SAReqDownMW | integer | Scheduled Activation, down |
| mFRR_SAPriceDownEUR | number | — |
| mFRR_DAUpMW | integer | Direct Activation, up |
| mFRR_DAPriceUpEUR | number | — |
| mFRR_DADownMW | integer | Direct Activation, down |
| mFRR_DAPriceDownEUR | number | — |
| mFRR_TotalUpMW / mFRR_TotalDownMW | integer | — |
| mFRR_OfferedUpMW / mFRR_OfferedDownMW | integer | — |
| mFRR_ActivatedLocalUpMW / mFRR_ActivatedLocalDownMW | integer | — |
| mFRR_SpecialUpMW / mFRR_SpecialDownMW | integer | — |

---

### ImbalancePrice
**Title:** Imbalance Price
**Resolution:** PT15M | **Filter:** `TimeUTC` | **PriceArea:** Yes

| Column | Type | Notes |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| PriceArea | string | — |
| SatisfiedDemand | number | MW |
| ImbalancePriceEUR / ImbalancePriceDKK | number | — |
| SpotPriceEUR | number | — |
| DominatingDirection | integer | — |
| aFRRUpMW / aFRRDownMW | number | MW |
| aFRRVWAUpEUR / aFRRVWAUpDKK | number | VWA price |
| aFRRVWADownEUR / aFRRVWADownDKK | number | VWA price |
| mFRRMarginalPriceUpEUR / mFRRMarginalPriceUpDKK | number | — |
| mFRRMarginalPriceDownEUR / mFRRMarginalPriceDownDKK | number | — |

---

### FcrDK1
**Title:** FCR, Frequency Containment Reserves, DK1
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** No (DK1-specific)
**Data from:** 2021-01-19

| Column | Type | Unit |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| FCRdomestic_MW | number | MW |
| FCRabroad_MW | number | MW |
| FCRcross_EUR / FCRcross_DKK | number | EUR/MW, DKK/MW |
| FCRdk_EUR / FCRdk_DKK | number | EUR/MW, DKK/MW |

> **Note:** No `PriceArea` column, no zone filter needed. Uses `HourUTC` not `TimeUTC`.

---

### FcrNdDK2
**Title:** FCR N and D, Frequency Containment Reserves, DK2
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** Yes (long-format)
**Data from:** 2021-11-10

| Column | Type | Notes |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| PriceArea | string | — |
| ProductName | string | FCR-N, FCR-D Up, FCR-D Down |
| AuctionType | string | — |
| PurchasedVolumeLocal | number | MW |
| PurchasedVolumeTotal | number | MW |
| PriceTotalEUR | number | EUR/MW |

> **Note:** Long-format (one row per product per hour — 3x row count). Known UTC/CET bug at end of DST 2024.

---

### FFRDK2
**Title:** FFR, Fast Frequency Reserve, DK2
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** No (DK2-specific)
**Data from:** 2021-04

| Column | Type | Unit |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| FFR_DemandMW | number | MW |
| FFR_PurchasedMW | number | MW |
| FFR_PriceEUR | number | EUR/MW |
| FFR_PriceDKK | number | DKK/MW |

---

### AfrrEnergyActivation ⚠️ High-frequency
**Title:** aFRR Energy Activation
**Resolution:** PT1S (millisecond precision) | **Filter:** `TimeMsUTC` | **PriceArea:** Yes
**Rolling window:** 3 months only — no historical backfill
**Updated:** PT6H

| Column | Type | Unit |
|---|---|---|
| TimeMsUTC / TimeMsDK | datetime-ms | — |
| PriceArea | string | — |
| aFRR_Activated | number | MW |
| aFRR_ActivatedEUR | number | EUR/MWh |

> **Note:** Requires millisecond-precision timestamp parsing. Pagination essential. No historical data beyond 3 months.

---

### AfrrLfcActivationLimits ⚠️ High-frequency
**Title:** aFRR LFC Activation Limits
**Resolution:** PT1S (ms) | **Filter:** `TimeMsUTC` | **PriceArea:** Yes
**Rolling window:** 3 months only

| Column | Type | Unit |
|---|---|---|
| TimeMsUTC / TimeMsDK | datetime-ms | — |
| PriceArea | string | — |
| LimitUp | number | MW |
| LimitDown | number | MW |

---

### AfrrPicassoCorrections ⚠️ High-frequency
**Title:** aFRR Picasso Corrections
**Resolution:** PT1S (ms) | **Filter:** `TimeMsUTC` | **PriceArea:** Yes (DK1, DK2, DE, NO2, SE3, SE4)
**Rolling window:** 3 months only

| Column | Type | Unit |
|---|---|---|
| TimeMsUTC / TimeMsDK | datetime-ms | — |
| PriceArea | string | — |
| Correction | number | MW |
| PriceUpEUR / PriceDownEUR | number | EUR/MWh |

---

### AfrrBorderAvailableTransferCapacity ⚠️ High-frequency
**Title:** aFRR Border Available Transfer Capacity
**Resolution:** PT1S (ms) | **Filter:** `TimeMsUTC` | **PriceArea:** No (uses `BorderEIC`)
**Rolling window:** 3 months only

| Column | Type | Notes |
|---|---|---|
| TimeMsUTC / TimeMsDK | datetime-ms | — |
| Direction | string | — |
| BorderEIC | string | — |
| BorderName | string | — |
| Limit | number | — |
| Source | string | — |

---

### CountertradeIntraday_v2
**Title:** Countertrade Procured in Intraday
**Resolution:** PT15M | **Filter:** `TimeUTC` | **PriceArea:** No
**Updated:** P1D (sparse — gaps are normal when no countertrade needed)

| Column | Type |
|---|---|
| TimeUTC / TimeDK | datetime |
| Version | string |
| VolumeUpMW / VolumeDownMW | number |
| PublicationDate | datetime |

---

### InertiaNordicSyncharea
**Title:** Inertia, Nordic Synchronous Area
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** No
**Data from:** 2019-10-26

| Column | Type | Unit |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| Inertia_Nordic_GWs | number | GWs |
| Inertia DK2, GWs | number | GWs |
| Inertia_NO_GWs | number | GWs |
| Inertia_SE_GWs | number | GWs |
| Inertia_FI_GWs | number | GWs |

> **Note:** DK1 is excluded (not part of the Nordic Synchronous Area).

---

## 2. Electricity — Price & Market

### DayAheadPrices
**Title:** Day-Ahead Prices
**Resolution:** PT15M | **Filter:** `TimeUTC` | **PriceArea:** Yes (DK1, DK2, DE, NO2, SE3, SE4)
**Data from:** 2025-10-01 (pre-2025: use `Elspotprices`) | **Updated:** P1D

| Column | Type | Unit |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| PriceArea | string | — |
| DayAheadPriceEUR | number | EUR/MWh |
| DayAheadPriceDKK | number | DKK/MWh |

> **Note:** DKK price derived from EUR via Nationalbank exchange rate.

---

### Elspotprices (Discontinued)
**Title:** Elspot Prices
Superseded by `DayAheadPrices` for data from 2025-10-01 onward.

---

## 3. Electricity — Generation & Production

### GenerationProdTypeExchange
**Title:** Generation per Production Type and Exchange
**Resolution:** PT1H | **Filter:** `TimeUTC` | **PriceArea:** Yes
**Data from:** 2015-01-01 | **Updated:** PT1H

| Column | Type | Notes |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| PriceArea | string | — |
| Version | string | Initial / Preliminary / Final |
| GrossCon | number | MWh |
| OffshoreWindPower / OnshoreWindPower | number | MWh |
| HydroPower / SolarPower / SolarPowerSelfCon | number | MWh |
| Biomass / Biogas / Waste | number | MWh |
| FossilGas / FossilOil / FossilHardCoal | number | MWh |
| ExchangeGreatBelt / ExchangeGermany / ... | number | MWh |
| CO2PerkWh | number | g/kWh |

> **Note:** Has a `Version` dimension — multiple rows per timestamp (Initial → Preliminary → Final). Replaces deprecated `ElectricityBalanceNonv`.

---

### ElectricityProdex5MinRealtime ⚠️ High-frequency
**Title:** Electricity Production and Exchange 5 min Realtime
**Resolution:** PT5M | **Filter:** `Minutes5UTC` | **PriceArea:** Yes
**Data from:** 2015-01-01 | **Updated:** PT5M | **Status:** Under Construction

| Column | Type | Notes |
|---|---|---|
| Minutes5UTC / Minutes5DK | datetime | — |
| PriceArea | string | — |
| ProductionLt100MW / ProductionGe100MW | number | MW |
| OffshoreWindPower / OnshoreWindPower / SolarPower | number | MW |
| ExchangeGreatBelt / ExchangeGermany / ... | number | MW |
| BornholmSE4 | number | MW |

> **Note:** `ExchangeGreatBritain` has inconsistent unit (MWh/h vs MW for others).

---

### ProductionRegionHour
**Title:** Production per Region per Hour
**Resolution:** PT1H | **Filter:** `TimeUTC` | **PriceArea:** No (uses `RegionName`)
**Data from:** 2021-01-01 | **Updated:** P1D | **Source:** DSO

| Column | Type | Notes |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| RegionName | string | 5 administrative regions |
| ProductionType2 / ProductionType3 | string | Category hierarchy |
| Production_kWh | number | kWh |

> **Note:** DSO data with anonymisation applied (≥20 count, 60% dominance criteria). Long-format (multiple rows per timestamp).

---

### Forecasts_Hour
**Title:** Forecast Wind and Solar Power, Hour Resolution
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** Yes
**Data from:** 2019-10-31 | **Updated:** PT5M

| Column | Type | Notes |
|---|---|---|
| HourUTC / HourDK | datetime | Delivery hour |
| PriceArea | string | — |
| ForecastType | string | Wind / Solar |
| ForecastDayAhead / ForecastIntraday | number | — |
| Forecast5Hour / Forecast1Hour / ForecastCurrent | number | — |
| TimestampUTC / TimestampDK | datetime | Forecast issue time |

> **Note:** Multiple forecast horizons per row. `TimestampUTC`/`TimestampDK` enable filtering by when the forecast was made.

---

## 4. Electricity — Consumption

### ConsumptionGridAreaHour
**Title:** Consumption per Grid Area
**Resolution:** PT1H | **Filter:** `Date` | **PriceArea:** Yes (DK1, DK2)
**Data from:** 2021-01-01 | **Updated:** P1D | **Lag:** 9–15 days | **Source:** DSO

| Column | Type | Notes |
|---|---|---|
| Date | datetime | Day |
| HourBlock6 | string | 6-hour block label |
| TimeUTC / TimeDK | datetime | — |
| PriceArea | string | — |
| GridArea | string | — |
| GridCompanyName | string | — |
| ConsumptionkWh | number | kWh |

> **Note:** Primary key is (Date, HourBlock6, TimeUTC, PriceArea, GridArea). Small areas may be grouped together.

---

### ConsumptionConsumerCategoryHour
**Title:** Consumption per Consumer Category, Region and Hour
**Resolution:** PT1H | **Filter:** `TimeUTC` | **PriceArea:** No (uses `RegionName`)
**Data from:** 2021-01-01 | **Updated:** P1D | **Lag:** 9–15 days | **Source:** DSO

| Column | Type | Notes |
|---|---|---|
| TimeUTC / TimeDK | datetime | — |
| RegionName | string | — |
| ConsumerCategory3 | string | Erhverv / Offentligt / Privat |
| ConsumerCategory2 | string | Erhverv / Privat |
| ConsumptionkWh | number | kWh |

---

## 5. Electricity — System Data

### PowerSystemRightNow ⚠️ High-frequency
**Title:** Power System Right Now
**Resolution:** PT1M | **Filter:** `Minutes1UTC` | **PriceArea:** No (national/per-interconnector)
**Data from:** 2018-10-31 | **Updated:** PT1M

| Column | Type | Notes |
|---|---|---|
| Minutes1UTC / Minutes1DK | datetime | — |
| CO2Emission | number | g/kWh |
| ProductionGe100MW / ProductionLt100MW | number | MW |
| SolarPower / OffshoreWindPower / OnshoreWindPower | number | MW |
| Exchange_Sum | number | MW |
| Exchange_DK1_DE / Exchange_DK1_NL / ... (×9) | number | MW |
| aFRR_ActivatedDK1 / aFRR_ActivatedDK2 | number | MW |
| mFRR_ActivatedDK1 / mFRR_ActivatedDK2 | number | MW |
| ImbalanceDK1 / ImbalanceDK2 | number | MW |

> **Note:** Single-row-per-minute national summary. No PriceArea dimension. Errors not corrected retroactively.

---

### CO2Emis ⚠️ High-frequency
**Title:** CO2 Emission
**Resolution:** PT5M | **Filter:** `Minutes5UTC` | **PriceArea:** Yes
**Data from:** 2017-01-01 | **Updated:** PT5M | **Status:** Under Construction

| Column | Type | Unit |
|---|---|---|
| Minutes5UTC / Minutes5DK | datetime | — |
| PriceArea | string | — |
| CO2Emission | number | g/kWh |

> **Note:** Near-real-time initial data. For final/validated emissions use `DeclarationGridEmission`.

---

### CO2EmisProg ⚠️ High-frequency
**Title:** CO2 Emission Prognosis
**Resolution:** PT5M | **Filter:** `Minutes5UTC` | **PriceArea:** Yes
**Data from:** 2017-01-01 | **Updated:** PT15M

Same schema as `CO2Emis` but forward-looking (day-ahead forecast, released ~15:00 for following day).

---

### InertiaNordicSyncharea
(Listed under Ancillary Services above — also relevant here)

---

## 6. Electricity — Emissions & Declarations

### DeclarationProduction
**Title:** Declaration, Production Types and Emissions per Hour
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** Yes
**Data from:** 2022-01-01 | **Updated:** PT1H

| Column | Type | Notes |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| PriceArea | string | — |
| ProductionType | string | — |
| CO2PerkWh | number | g/kWh |

> **Note:** Long-format (one row per production type). Not for green accounting.

---

## 7. Electricity — Transmission

### ForeignExchange
**Title:** Foreign Exchange
**Resolution:** PT1H | **Filter:** `HourUTC` | **PriceArea:** Yes
**Data from:** 2020-01-01 | **Updated:** P1D

| Column | Type | Unit |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| PriceArea | string | — |
| ExchangeImportSE_MWh / ExchangeExportSE_MWh | number | MWh |
| ExchangeImportGE_MWh / ExchangeExportGE_MWh | number | MWh |
| ExchangeImportNL_MWh / ExchangeExportNL_MWh | number | MWh |
| ExchangeImportNO_MWh / ExchangeExportNO_MWh | number | MWh |
| ExchangeImportGB_MWh / ExchangeExportGB_MWh | number | MWh |

> **Note:** Energy volumes (MWh), not instantaneous power (MW).

---

## 8. Gas — Physical Flow & Quality

### EntryExitGasquality
**Title:** Entry/Exit Gas Flow and Quality
**Resolution:** PT1H | **Filter:** `HourUTC` | **No PriceArea**
**Data from:** 2013-01-27

| Column | Type | Unit |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| Entry/exit point | string | — |
| Gross Calorific Value (MJ/Nm3) / (kWh/Nm3) | number | — |
| Net Calorific Value (MJ/Nm3) / (kWh/Nm3) | number | — |
| Wobbe Index (MJ/Nm3) / (kWh/Nm3) | number | — |
| Normal Density (kg/Nm3) | number | — |
| Flow (Nm3/h) / (kWh/h) | integer | — |

---

### GasComposition
**Title:** Gas Composition and Quality for Transmission
**Resolution:** PT1H | **Filter:** `HourUTC` | **No PriceArea**

| Column | Type | Notes |
|---|---|---|
| HourUTC / HourDK | datetime | — |
| Methane / Ethane / Propane / ... (10 gas components) | number | % composition |
| Gross/Net Calorific Value / Wobbe Index / Density | number | — |
| Water dew point / Hydrocarbon dew point | number | — |
| Hydrogen sulphide / Total sulphur | number | — |

---

## 9. Gas — Capacity & Allocation

### GasCapacityUsage
**Title:** Gas Capacity Usage
**Resolution:** P1D | **Filter:** `GasDay` | **No PriceArea** (uses `EIC code`, `Direction`)

| Column | Type | Notes |
|---|---|---|
| GasDay | date | — |
| Description / Direction | string | — |
| EIC code | string | — |
| Available Firm Capacity / Available Interruptible Capacity | integer | — |
| Firm Capacity / Interruptible Capacity | integer | — |
| Booked Firm / Booked Interruptible | integer | — |

> **Note:** Long-format (one row per direction per entry/exit point per day).

---

## 10. Gas — System Balance

### GasSystemCommercialBalance
**Title:** Gas Daily System Commercial Balance
**Resolution:** P1D | **Filter:** `GasDay` | **No PriceArea**
**Data from:** 2022-10-01

| Column | Type | Notes |
|---|---|---|
| GasDay | date | — |
| Created | datetime | Publication timestamp |
| BalanceType / ProductCode | string | — |
| greenZoneMin / greenZoneMax | integer | — |
| Balance | integer | — |

> **Note:** Non-valid balance published at 11:30 after gas day; validated balance after month-end.

---

### GasDailyBalancingPrice
**Title:** Gas Daily Balancing Price
**Resolution:** P1D | **Filter:** `GasDay` | **No PriceArea**
**Data from:** 2022-10-01

| Column | Type | Unit |
|---|---|---|
| GasDay | date | — |
| EEX SpotIndex (EGSI) EUR/MWh | number | EUR/MWh |
| EEX withinDay EUR/MWh | number | EUR/MWh |
| Exchange Rate EUR/DKK | number | — |
| SalesPrice / Purchase Price DKK/kWh | number | DKK/kWh |
| Neutral GasPrice DKK/kWh | number | DKK/kWh |
| Marginal Sale/Purchase Price DKK/kWh | number | DKK/kWh |
| THE Price DKK/kWh | number | DKK/kWh |

---

## 11. Gas Storage

### StorageCapacity
**Title:** Storage Available Capacity
**Resolution:** P1D | **Filter:** `GasDay` | **No PriceArea**

| Column | Type |
|---|---|
| GasDay | date |
| CapacityVolumeTechnical / CapacityVolumeReserved / ... (×13) | integer |
| CapacityInjection* / CapacityWithdrawal* | integer |

---

### StorageNomination
**Title:** Storage Hourly Nomination
**Resolution:** PT1H | **Filter:** `HourUTC` | **No PriceArea**
**Data from:** 2019-07-01

| Column | Type |
|---|---|
| HourUTC / HourDK | datetime |
| NominationInjectionFirm / NominationInjectionInterruptible | integer |
| NominationWithdrawalFirm / NominationWithdrawalInterruptible | integer |

---

### StorageAvailablePct
**Title:** Storage Expected Availability
**Resolution:** P1D | **Filter:** `GasDay` | **No PriceArea**

| Column | Type |
|---|---|
| GasDay | date |
| CapProcInjExpected / CapProcInjActual | integer |
| CapProcWitExpected / CapProcWitActual | integer |

---

## 12. Market Structure

### DatahubPricelist
**Title:** DataHub Price List
**Resolution:** N/A (validity-period based) | **Filter:** `ValidFrom`
**36 columns total** — structurally unlike all other datasets

| Column | Type | Notes |
|---|---|---|
| ChargeOwner / GLN_Number | string | — |
| ChargeType / ChargeTypeCode / Note / Description | string | — |
| ValidFrom / ValidTo | date | — |
| VATClass / Resolution Duration | string | — |
| Price1 – Price24 | number | 24 hourly price columns |
| Transparent Invoicing / Tax Indicator | integer | — |

> **Note:** Not a time-series dataset. Recommended usage: filter by `GLN_Number` + `ChargeTypeCode`, use `sort=ValidFrom DESC&limit=1` for current tariff. Requires dedicated query pattern.

---

## Discontinued Datasets (not prioritised)

| Dataset | Superseded By |
|---|---|
| Elspotprices | DayAheadPrices |
| AfrrActivatedAutomatic | AfrrEnergyActivation |
| AfrrReservesDK1 | AfrrReservesNordic |
| FcrReservesDK1/DK2 | FcrDK1 / FcrNdDK2 |
| FFRpurchasedDK2 | FFRDK2 |
| MfrrReservesDK1/DK2 | mFRRCapacityMarket |
| RegulatingBalancePowerdata | ImbalancePrice + MfrrEnergyActivationMarket |
| RealtimeMarket | RegulatingBalancePowerdata (also discontinued) |
| ElectricityBalanceNonv | GenerationProdTypeExchange |
| CountertradeIntraday | CountertradeIntraday_v2 |
| GridCapacityMapTSO / GridCapacityMapDSO | *_ProductionandConsumption variants |
| CalorificValues | GasCompositionMonthly |
| NordpoolMarket | DayAheadPrices |
| Transmissionlines | — |
| CapacityAuction variants | — |
