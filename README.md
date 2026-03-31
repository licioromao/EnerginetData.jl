# EnerginetData.jl

[![Build Status](https://github.com/licioromao/EnerginetData.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/licioromao/EnerginetData.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A Julia package for fetching data from the **Danish Energy Data Service**
([energidataservice.dk](https://www.energidataservice.dk)). Covers electricity,
ancillary services, transmission, environment, municipalities, renewable energy,
and gas markets — with no API key required.

---

## Background

[Energinet](https://energinet.dk) is the Danish transmission system operator (TSO)
responsible for gas and electricity transmission throughout Denmark. As part of its
public-interest mandate Energinet maintains the **Energy Data Service** portal, which
provides open, machine-readable access to the operational, market, and environmental
datasets that Energinet collects and publishes.

The API behind the portal is documented at
**<https://www.energidataservice.dk/guides/api-guides>**

`EnerginetData.jl` was created to provide Julia users with a convenient, type-safe
interface to all datasets exposed by that API. Every dataset is represented as a
zero-field singleton type (e.g. `AFRRCapacityMarket()`), so tab-completion in the REPL
serves as a built-in dataset browser. Responses are typed structs that support indexing,
iteration, and merging — and can be converted to a `DataFrame` in one call.

---

## Installation

```julia
using Pkg
Pkg.add(url="https://github.com/licioromao/EnerginetData.jl")
```

Or from the Julia package manager REPL (`]`):

```text
pkg> add https://github.com/licioromao/EnerginetData.jl
```

---

## Quick Start

```julia
using EnerginetData, Dates

# Fetch day-ahead electricity prices for a 7-day window
start = DateTime(2024, 11, 1)
stop  = DateTime(2024, 11, 8)

prices = get_data(start, stop, DayAheadPrices(); zone="DK1")

# The result is a typed struct
println(prices.start_date)          # 2024-11-01T00:00:00
println(prices.end_date)            # 2024-11-07T23:00:00
println(length(prices))             # number of hourly records

# Index into it like an array — returns a NamedTuple for that row
row = prices[1]
println(row)                        # (SpotPriceDKK = 423.21, SpotPriceEUR = 56.78)

# Convert to a DataFrame
using DataFrames
df = DataFrame(prices)
```

---

## API Reference

### `get_data`

```julia
get_data(
    start    :: DateTime,
    stop     :: DateTime,
    dataset  :: DatasetType;
    zone     :: Union{String, Nothing}  = nothing,
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String}  = nothing,
    currency :: Symbol                  = :EUR,
) -> ResponseAPI
```

Fetches records for `dataset` over `[start, stop)`. For datasets that require a price
zone (e.g. `DayAheadPrices`, `AFRRCapacityMarket`) pass it as `zone="DK1"` or
`zone="DK2"`. Long date ranges are automatically split into chunks and merged
transparently.

| Keyword | Type | Description |
| --- | --- | --- |
| `zone` | `String` | Price zone filter (`"DK1"`, `"DK2"`, or a country code). Required by some datasets. |
| `columns` | `Vector{String}` | Restrict which columns are returned from the API. |
| `sort` | `String` | Column name to sort the API response by. |
| `currency` | `Symbol` | `:EUR` (default) or `:DKK` — selects the price columns returned by market datasets. |

### `get_metadata`

```julia
get_metadata(name::String) -> EnerginetResponse
```

Returns the metadata record for a dataset by its Energinet dataset name string
(e.g. `"DayAheadPrices"`). Useful for inspecting available columns and descriptions.

### `list_datasets`

```julia
list_datasets(; include_discontinued::Bool = false) -> DataFrame
```

Lists all datasets registered in the package as a `DataFrame` with columns for the
dataset name, type category, and Energinet API name.

---

## Supported Datasets

All datasets are shown with their Julia dispatch type and the
`zone` keyword they accept (if any).

### Ancillary Services

| Dataset | Type | Zone |
| --- | --- | --- |
| AFRR Capacity Market (Nordic) | `AFRRCapacityMarket()` | `"DK1"` / `"DK2"` |
| mFRR Capacity Market | `mFRRCapacityMarket()` | `"DK1"` / `"DK2"` |
| mFRR Capacity Market Extra | `MfrrCapacityMarketExtra()` | `"DK1"` / `"DK2"` |
| AFRR Energy Activation | `AfrrEnergyActivation()` | none |
| AFRR LFC Activation Limits | `AfrrLfcActivationLimits()` | none |
| AFRR PICASSO Corrections | `AfrrPicassoCorrections()` | none |
| AFRR Border Available Transfer Capacity | `AfrrBorderATC()` | none |
| Imbalance Price | `ImbalancePrice()` | `"DK1"` / `"DK2"` |
| mFRR Energy Activation Market | `MfrrEnergyActivationMarket()` | `"DK1"` / `"DK2"` |

### FCR / FFR

| Dataset | Type | Zone |
| --- | --- | --- |
| FCR DK1 | `FcrDK1()` | none |
| FFR DK2 | `FFRDK2()` | none |
| FCR-ND DK2 | `FcrNdDK2()` | none |
| FFR Demand DK2 | `FFRDemandDK2()` | none |
| Inertia Nordic Synchronous Area | `InertiaNordicSyncharea()` | none |

### Electricity Market & Prices

| Dataset | Type | Zone |
| --- | --- | --- |
| Day-Ahead Prices | `DayAheadPrices()` | `"DK1"` / `"DK2"` |
| Foreign Exchange | `ForeignExchange()` | none |
| Electricity Prodex 5-Min Realtime | `ElectricityProdex5Min()` | none |
| Countertrade Intraday | `CountertradeIntraday()` | none |

### Generation & Production

| Dataset | Type | Zone |
| --- | --- | --- |
| Generation by Production Type and Exchange | `GenerationProdTypeExchange()` | `"DK1"` / `"DK2"` |
| Production & Consumption Settlement | `ProductionConsumptionSettlement()` | `"DK1"` / `"DK2"` |
| Production by Region (Hourly) | `ProductionRegionHour()` | none |
| 5-Min Forecasts | `Forecasts5Min()` | none |
| Power System Right Now | `PowerSystemRightNow()` | none |

### Consumption

| Dataset | Type | Zone |
| --- | --- | --- |
| Consumption by Grid Area (Hourly) | `ConsumptionGridAreaHour()` | none |
| Consumption by Consumer Category (Hourly) | `ConsumptionConsumerCategoryHour()` | none |
| Consumption by Consumer Category (Monthly) | `ConsumptionConsumerCategoryMonth()` | none |
| Private Consumption by Heating Type (Hourly) | `PrivateConsumptionHeatingHour()` | none |
| Private Consumption by Heating Type (Monthly) | `PrivateConsumptionHeatingMonth()` | none |
| Private Consumption by Heating Type – National (Hourly) | `PrivateConsumptionHeatingNationalHour()` | none |
| Consumption DK3619 Industry (Hourly) | `ConsumptionDK3619IndustryHour()` | none |
| Consumption DK10 Industry (Yearly) | `ConsumptionDK10IndustryYear()` | none |

### Environment & Declarations

| Dataset | Type | Zone |
| --- | --- | --- |
| CO₂ Emissions | `CO2Emis()` | `"DK1"` / `"DK2"` |
| CO₂ Emissions Prognosis | `CO2EmisProg()` | `"DK1"` / `"DK2"` |
| Consumption Coverage (Location-Based) | `ConsumptionCoverageLocationBased()` | none |
| Consumption Coverage (Transmission) | `ConsumptionCoverageTransmission()` | none |
| Consumption Coverage – National Declaration | `ConsumptionCoverageNationalDecl()` | none |
| Declaration Grid Emission | `DeclarationGridEmission()` | none |
| Declaration Grid Emission (Versioned) | `DeclarationGridEmissionVer()` | none |
| Declaration Gridmix | `DeclarationGridmix()` | none |
| Declaration Gridmix (Versioned) | `DeclarationGridmixVer()` | none |
| Declaration Transmission Emission | `DeclarationTransmissionEmission()` | none |
| Declaration Transmission Emission (Versioned) | `DeclarationTransmissionEmissionVer()` | none |
| Declaration Transmission Gridmix | `DeclarationTransmissionGridmix()` | none |
| Declaration Transmission Gridmix (Versioned) | `DeclarationTransmissionGridmixVer()` | none |
| Declaration Production | `DeclarationProduction()` | none |
| Declaration Production (Versioned) | `DeclarationProductionVersion()` | none |
| Declaration Import | `DeclarationImport()` | none |
| Production Types Import | `ProductionTypesImport()` | none |

### Municipalities & Renewable Energy

| Dataset | Type | Zone |
| --- | --- | --- |
| RE Coverage per Municipality | `ReCoverageMunicipality()` | none |
| Installed Capacity per Municipality | `CapacityPerMunicipality()` | none |
| Datahub Measuring Point Statistics per Municipality | `DatahubMeasuringPointStatsMunicipality()` | none |

### Transmission & Grid

| Dataset | Type | Zone |
| --- | --- | --- |
| Grid Capacity Map – DSO | `GridCapacityMapDSO()` | none |
| Grid Capacity Map – TSO | `GridCapacityMapTSO()` | none |
| Connection Points in Grid | `ConnectionPointsInGrid()` | none |
| Transmission Lines | `Transmissionlines()` | none |

### Gas

| Dataset | Type | Category | Time key |
| --- | --- | --- | --- |
| Entry/Exit Gas Quality | `EntryExitGasquality()` | Physical gas | Hourly |
| Gas Composition | `GasComposition()` | Physical gas | Hourly |
| Gas Capacity Usage | `GasCapacityUsage()` | Physical gas | Daily |
| Gas System Commercial Balance | `GasSystemCommercialBalance()` | Gas market | Daily |
| Gas Daily Balancing Price | `GasDailyBalancingPrice()` | Gas market | Daily |
| Storage Capacity | `StorageCapacity()` | Gas storage | Daily |
| Storage Nomination | `StorageNomination()` | Gas storage | Hourly |
| Storage Available Pct | `StorageAvailablePct()` | Gas storage | Daily |

---

## Working with Responses

Every `get_data` call returns a concrete subtype of `ResponseAPI`. All response types
share a common interface:

```julia
d = get_data(DateTime(2024,11,1), DateTime(2024,11,8), AFRRCapacityMarket(); zone="DK1")

# Typed fields — unit, start/end dates, resolution
d.unit         # "MW"
d.start_date   # DateTime(2024, 11, 1, 0, 0, 0)
d.end_date     # DateTime(2024, 11, 7, 23, 0, 0)
d.resolution   # Hour(1)

# Length — number of records in the response
length(d)      # e.g. 168

# Index to get a NamedTuple for a single record
d[1]           # (CapacityDK1Up = 160.0, CapacityDK1Down = 140.0, ...)

# Iterate over all records
for row in d
    println(row.CapacityDK1Up)
end

# Convert to a DataFrame (requires DataFrames.jl)
using DataFrames
df = DataFrame(d)
```

### Merging responses

Responses from the same dataset can be concatenated with `*`:

```julia
d1 = get_data(DateTime(2024, 1, 1), DateTime(2024, 4, 1), DayAheadPrices(); zone="DK1")
d2 = get_data(DateTime(2024, 4, 1), DateTime(2024, 7, 1), DayAheadPrices(); zone="DK1")
d_full = d1 * d2
```

For large date ranges `get_data` does this automatically — the `*` operator is exposed
for cases where you want to combine results fetched in separate calls.

### Multi-column responses

Datasets with multiple numeric outputs return them in a `quantity` dictionary keyed by
`Symbol`:

```julia
d = get_data(DateTime(2024,11,1), DateTime(2024,11,8), GenerationProdTypeExchange(); zone="DK1")

# Available columns
keys(d.quantity)   # [:OffshoreWindPower, :OnshoreWindPower, :SolarPower, ...]

# Extract a single column as a Vector
d.quantity[:OffshoreWindPower]

# Or access it through indexing
d[1].OffshoreWindPower
```

### Datasets with dimension vectors

Some datasets have an additional categorical dimension (e.g. DSO name, connection
point, price zone). These appear as named vector fields on the struct:

```julia
d = get_data(DateTime(2024,11,1), DateTime(2024,11,8), GridCapacityMapDSO())

d.dso_abbreviations[1]   # "RAH"
d[1]                     # (dso_abbreviation = "RAH", PeakLoadCapacity = 123.4, ...)
```

---

## Discovering Datasets

Use tab-completion on the `DatasetType` subtypes, or call `list_datasets()` in the REPL:

```julia
list_datasets()
# Returns a DataFrame with one row per registered dataset

get_metadata("DayAheadPrices")
# Returns metadata for the given Energinet dataset name
```

The [Energinet API guide](https://www.energidataservice.dk/guides/api-guides) provides
full documentation for each dataset, including available filters, column definitions,
and data retention windows.

---

## Contributing

Contributions are welcome. To add a new dataset:

1. Add the dispatch tag struct to the appropriate file in `src/data-types/`.
2. Register the dataset in all three dispatch dicts in `src/package-aux-funcs-and-dics.jl`
   (`_dict_break_calls`, `_dict_dataset_name`, `_dict_response_type`).
3. Add `_prepare_api` and `_get_data` overloads in `src/data-set-aux-func.jl`.
4. Export the new types from `src/EnerginetData.jl`.
5. Add tests to `scripts/type-tests/`.

---

## License

MIT License. See [LICENSE](LICENSE) for details.
