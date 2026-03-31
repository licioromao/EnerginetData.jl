# Plan: EnerginetData.jl — Dataset Implementation Strategy

## References

- **Dataset catalog:** `docs/dataset-catalog.md` in this repo — full column schemas, resolutions,
  filter fields, and valid bidding zones for all ~50 active datasets.
- **Architectural inspiration:** `/Users/licro/.julia/dev/EntsoeData` — the sibling package this
  one is modelled after. Before implementing any dataset, read the equivalent dataset file(s) in
  EntsoeData to understand the established patterns for `ResponseAPI` structs, `_get_data`
  parsing, `_prepare_api` construction, and dispatch dictionaries.
- **Test script inspiration:** `/Users/licro/.julia/dev/EntsoeData/scripts/test-api.jl` and the
  sub-files in `type-tests/` — the pattern to follow for `scripts/test-api.jl` in this package.

## How to inspect a dataset before implementing it

Before writing any code for a new dataset, make two live API calls to understand the exact
JSON structure:

```julia
# 1. Check the metadata (column names, types, filter field)
using HTTP, JSON3
meta = JSON3.read(String(HTTP.get(
    "https://api.energidataservice.dk/meta/Dataset/{DatasetName}"
).body))

# 2. Fetch a small real sample to see the actual JSON record structure
sample = JSON3.read(String(HTTP.get(
    "https://api.energidataservice.dk/dataset/{DatasetName}",
    query = Dict("limit" => "3", "filter" => JSON3.write(Dict("PriceArea" => "DK1")))
).body))
# For datasets without PriceArea, omit the filter:
sample = JSON3.read(String(HTTP.get(
    "https://api.energidataservice.dk/dataset/{DatasetName}",
    query = Dict("limit" => "3")
).body))
```

Key things to verify from the sample:
- Exact JSON key names (case-sensitive — e.g. `"UpPriceEUR"` not `"UppriceEur"`)
- Which fields are nullable (appear as `null` in JSON → `Missing` in Julia)
- Whether the API returns records newest-first or oldest-first (affects `start_date`/`end_date` assignment)
- Whether integer columns need `Int` vs `Float64` parsing
- Whether string dimension columns are present (e.g. `ProductName`, `Version`, `Direction`)

---

## Key Observations from Metadata

### 1. Filter field is NOT uniform

The `_prepare_api` function currently hardcodes `filter = JSON3.write(Dict("PriceArea" => zone))`.
This only works for datasets that (a) have a `PriceArea` column and (b) use `TimeUTC` as their
start/end filter. Other patterns:

| Filter field | Used by |
|---|---|
| `TimeUTC` | AfrrReservesNordic, mFRRCapacityMarket, ImbalancePrice, DayAheadPrices, GenerationProdTypeExchange, ... |
| `HourUTC` | FCR/FFR datasets, ForeignExchange, Forecasts_Hour, DeclarationProduction, EntryExitGasquality, StorageNomination |
| `Minutes5UTC` | CO2Emis, CO2EmisProg, ElectricityProdex5MinRealtime |
| `Minutes1UTC` | PowerSystemRightNow |
| `TimeMsUTC` | Millisecond datasets (AfrrEnergyActivation, AfrrPicassoCorrections, ...) |
| `GasDay` | All daily gas datasets |
| `Date` | ConsumptionGridAreaHour |

### 2. Zone/area filter varies

- Most electricity datasets: filter `PriceArea` (DK1, DK2, ...)
- Some electricity: no PriceArea at all (FcrDK1, FFRDK2, PowerSystemRightNow, InertiaNordicSyncharea)
- Gas: no PriceArea — filter by entry/exit point or nothing
- Some use other dimension columns (`BorderEIC`, `GridArea`, `Direction`)

### 3. Valid bidding zones per dataset

| Dataset | Valid PriceArea values |
|---|---|
| AfrrReservesNordic | DK1, DK2, FI, NO1, NO2, NO3, NO4, NO5, SE1, SE2, SE3, SE4 |
| mFRRCapacityMarket | DK1, DK2, DE, NO2, SE3, SE4 |
| MfrrEnergyActivationMarket | DK1, DK2, DE, NO2, SE3, SE4 |
| DayAheadPrices | DK1, DK2, DE, NO2, SE3, SE4 |
| GenerationProdTypeExchange | DK1, DK2, DE, NO2, SE3, SE4 |
| ImbalancePrice | DK1, DK2 |
| ForeignExchange | DK1, DK2 (+ DK aggregate) |
| FcrNdDK2 | DK2, SE1, SE2, SE3, SE4 |
| CO2Emis / CO2EmisProg | DK1, DK2 |
| ConsumptionGridAreaHour | DK1, DK2 (+ GridArea sub-zones) |
| FcrDK1 | N/A — no zone filter (DK1-specific) |
| FFRDK2 | N/A — no zone filter (DK2-specific) |
| Gas datasets | N/A |

### 4. Schema similarity groups (shared parsing possible)

| Group | Datasets | Schema |
|---|---|---|
| AFRR/mFRR capacity (identical) | AfrrReservesNordic, mFRRCapacityMarket, MfrrCapacityMarketExtra | 11 columns: TimeUTC, TimeDK, PriceArea, Up/Down ×4 |
| 15-min imbalance | ImbalancePrice | 18 columns |
| mFRR activation | MfrrEnergyActivationMarket | 19 columns |
| FCR-DK1 / FFR-DK2 (no zone) | FcrDK1, FFRDK2 | 4–6 columns, HourUTC |
| FCR long-format | FcrNdDK2 | ProductName dimension |
| Millisecond (rolling 3-month) | AfrrEnergyActivation, AfrrLfcActivationLimits, AfrrPicassoCorrections, AfrrBorderATC | TimeMsUTC |
| Daily gas | GasCapacityUsage, GasSystemCommercialBalance, GasDailyBalancingPrice, StorageCapacity, StorageAvailablePct | GasDay |

---

## Proposed Package Structure

### EntsoeData patterns to follow

Before each implementation phase, read the relevant files in `/Users/licro/.julia/dev/EntsoeData/src/`:
- `data-types/` — how `ResponseAPI` structs are defined per dataset family
- `data-set-aux-func.jl` — how `_get_data` and `_prepare_api` are overloaded
- `package-aux-funcs-and-dics.jl` — how dispatch dictionaries are populated
- `call-data-sets.jl` — the public `get_data` interface with auto-chunking

The EnerginetData.jl package mirrors this architecture 1:1. Deviations from EntsoeData
patterns should be deliberate and documented.

### New dispatch dictionaries (add to `package-aux-funcs-and-dics.jl`)

```julia
# Maps DatasetType → API field name used for start/end filtering
const _dict_filter_field = Dict{DatasetType, String}()

# Maps DatasetType → zone column name in the API filter, or nothing if no zone filter
const _dict_zone_key = Dict{DatasetType, Union{String, Nothing}}()
```

Each dataset file appends entries to these dicts when it is loaded.

### Make `zone` optional in `get_data` (required before Phase 2)

```julia
function get_data(
    start    :: DateTime,
    stop     :: DateTime,
    doc_type :: DatasetType;
    zone     :: Union{String, Nothing} = nothing,
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String} = nothing,
)
```

### `_prepare_api` overload strategy

Keep one overload per concrete type initially (current approach). When ≥3 datasets share
identical filter construction, refactor to an abstract-type overload. The key variation points
per overload are:
- The filter field name (TimeUTC / HourUTC / GasDay / ...)
- Whether a zone filter is added
- The datetime format string (ISO with time vs date-only for GasDay)

### File layout for new datasets

```
src/data-types/
  ancillary-services.jl     # AFRRCapacityMarket (exists)
  mfrr.jl                   # mFRRCapacityMarket, MfrrCapacityMarketExtra
  imbalance.jl              # ImbalancePrice, MfrrEnergyActivationMarket, CountertradeIntraday_v2
  fcr.jl                    # FcrDK1, FcrNdDK2, FFRDK2
  high-frequency.jl         # AfrrEnergyActivation, AfrrLfcActivationLimits,
                            #   AfrrPicassoCorrections, AfrrBorderAvailableTransferCapacity
  prices.jl                 # DayAheadPrices
  generation.jl             # GenerationProdTypeExchange, ElectricityProdex5MinRealtime
  consumption.jl            # ConsumptionGridAreaHour, ConsumptionConsumerCategoryHour,
                            #   ProductionRegionHour
  system.jl                 # PowerSystemRightNow, CO2Emis, CO2EmisProg,
                            #   InertiaNordicSyncharea, ForeignExchange
  gas-physical.jl           # EntryExitGasquality, GasComposition
  gas-balance.jl            # GasSystemCommercialBalance, GasDailyBalancingPrice
  gas-capacity.jl           # GasCapacityUsage
  gas-storage.jl            # StorageCapacity, StorageNomination, StorageAvailablePct
```

Each file:
1. Defines `DatasetType` struct(s)
2. Defines `ResponseAPI` struct(s) with inner constructor validating equal vector lengths
3. Implements `Base.length`, `Base.lastindex`, `Base.getindex` returning NamedTuple
4. Implements `_get_data` overload(s)
5. Implements `_prepare_api` overload(s)
6. Appends to all dispatch dicts

---

## Implementation Priority

### Phase 1 — Ancillary services completion (identical schema to existing)

**Datasets:** mFRRCapacityMarket, MfrrCapacityMarketExtra
**Catalog reference:** `docs/dataset-catalog.md` → Section 1, mFRRCapacityMarket / MfrrCapacityMarketExtra
**EntsoeData reference:** Read `src/data-types/ancillary-services.jl` in EntsoeData for comparison

Same column schema as `AfrrReservesNordic`. Options:
- **Option A (simpler):** Map both to the existing `AFRRCapacityMarketResponseAPI` by adding them
  to `_dict_response_type` and adding `_prepare_api` / `_get_data` overloads for the new types.
- **Option B (cleaner):** Rename `AFRRCapacityMarketResponseAPI` → `CapacityMarketResponseAPI`
  and have all three dataset types return it.

Recommended: Option A first (no renaming churn), Option B when a 4th identical-schema dataset appears.

**API call to verify before implementing:**
```
GET https://api.energidataservice.dk/dataset/mFRRCapacityMarket?limit=3&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/MfrrCapacityMarketExtra?limit=3&filter={"PriceArea":"DK1"}
```

### Phase 2 — FCR / FFR (requires `zone` made optional)

**Datasets:** FcrDK1, FcrNdDK2, FFRDK2
**Catalog reference:** `docs/dataset-catalog.md` → Section 1, FcrDK1 / FcrNdDK2 / FFRDK2
**EntsoeData reference:** Check if EntsoeData has FCR datasets; if so, read those files

- FcrDK1 and FFRDK2: no zone filter, `HourUTC` filter field
- FcrNdDK2: `HourUTC`, PriceArea valid zones: DK2, SE1–SE4, long-format (ProductName dimension — one row per product per hour)

**API calls to verify before implementing:**
```
GET https://api.energidataservice.dk/dataset/FcrDK1?limit=3
GET https://api.energidataservice.dk/dataset/FcrNdDK2?limit=3&filter={"PriceArea":"DK2"}
GET https://api.energidataservice.dk/dataset/FFRDK2?limit=3
```

### Phase 3 — Imbalance / 15-min activation

**Datasets:** ImbalancePrice, MfrrEnergyActivationMarket, CountertradeIntraday_v2
**Catalog reference:** `docs/dataset-catalog.md` → Section 1, ImbalancePrice / MfrrEnergyActivationMarket

All use `TimeUTC` + `PriceArea`. `ImbalancePrice` has 18 columns. Verify which are nullable
(likely the price columns when no activation occurred).

**API calls to verify before implementing:**
```
GET https://api.energidataservice.dk/dataset/ImbalancePrice?limit=5&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/MfrrEnergyActivationMarket?limit=5&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/CountertradeIntraday_v2?limit=5
```

### Phase 4 — Day-ahead prices

**Dataset:** DayAheadPrices (4 data columns, simple; note: only from 2025-10-01)
**Catalog reference:** `docs/dataset-catalog.md` → Section 2

**API call to verify:**
```
GET https://api.energidataservice.dk/dataset/DayAheadPrices?limit=5&filter={"PriceArea":"DK1"}
```

### Phase 5 — Generation & consumption

**Datasets:** GenerationProdTypeExchange, ProductionRegionHour, ConsumptionGridAreaHour,
ConsumptionConsumerCategoryHour, ForeignExchange
**Catalog reference:** `docs/dataset-catalog.md` → Sections 3–4

Note: `ProductionRegionHour` and `ConsumptionConsumerCategoryHour` use `RegionName` not `PriceArea`.
`GenerationProdTypeExchange` has a `Version` dimension (multiple rows per timestamp).

**API calls to verify before implementing:**
```
GET https://api.energidataservice.dk/dataset/GenerationProdTypeExchange?limit=5&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/ProductionRegionHour?limit=5
GET https://api.energidataservice.dk/dataset/ConsumptionGridAreaHour?limit=5&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/ForeignExchange?limit=5&filter={"PriceArea":"DK1"}
```

### Phase 6 — System / real-time

**Datasets:** PowerSystemRightNow (PT1M), CO2Emis (PT5M), CO2EmisProg (PT5M), InertiaNordicSyncharea
**Catalog reference:** `docs/dataset-catalog.md` → Section 5

No zone filter. Short chunk windows needed (Month(1) or less for PT1M/PT5M).

**API calls to verify before implementing:**
```
GET https://api.energidataservice.dk/dataset/PowerSystemRightNow?limit=3
GET https://api.energidataservice.dk/dataset/CO2Emis?limit=3&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/InertiaNordicSyncharea?limit=3
```

### Phase 7 — Millisecond high-frequency

**Datasets:** AfrrEnergyActivation, AfrrLfcActivationLimits, AfrrPicassoCorrections,
AfrrBorderAvailableTransferCapacity
**Catalog reference:** `docs/dataset-catalog.md` → Section 1 (high-frequency entries)

Requires:
- Millisecond datetime parsing/formatting (`TimeMsUTC` is milliseconds since epoch or ISO with ms)
- Hard cap of `Month(3)` in `_dict_break_calls`
- Mandatory pagination (huge row counts)
- Rolling-window warning in `get_data` if range exceeds 3 months

**API calls to verify before implementing (use short range):**
```
GET https://api.energidataservice.dk/dataset/AfrrEnergyActivation?limit=3&filter={"PriceArea":"DK1"}
GET https://api.energidataservice.dk/dataset/AfrrBorderAvailableTransferCapacity?limit=3
```
Inspect the `TimeMsUTC` value format (ISO string with ms, or integer epoch ms) before writing
the timestamp parser.

### Phase 8 — Gas

**Datasets:** EntryExitGasquality, GasComposition, GasCapacityUsage, GasSystemCommercialBalance,
GasDailyBalancingPrice, StorageCapacity, StorageNomination, StorageAvailablePct
**Catalog reference:** `docs/dataset-catalog.md` → Sections 8–11
**EntsoeData reference:** Check if EntsoeData has gas datasets; adapt patterns if present

Requires:
- `GasDay` filter field (date-only format `"yyyy-mm-dd"`)
- No zone filter for any gas dataset
- Separate `_prepare_api` overload for `PhysicalGasDatasetType` / `GasStorageDatasetType`

**API calls to verify before implementing:**
```
GET https://api.energidataservice.dk/dataset/EntryExitGasquality?limit=3
GET https://api.energidataservice.dk/dataset/GasSystemCommercialBalance?limit=3
GET https://api.energidataservice.dk/dataset/StorageCapacity?limit=3
```
Verify the `GasDay` field format in the JSON (date string vs datetime string).

---

## Prompt Template for Adding a Dataset

Use this template when asking Claude to implement each new dataset. Fill in all fields from
`docs/dataset-catalog.md` before submitting.

```
Add the `{DatasetName}` dataset to EnerginetData.jl.

## References
- Dataset catalog entry: docs/dataset-catalog.md → {section and heading}
- EntsoeData equivalent (if any): /Users/licro/.julia/dev/EntsoeData/src/data-types/{file}
- Current package entry point: src/data-types/ancillary-services.jl (follow this pattern)

## Dataset details
Energinet API name: {EnergidataserviceName}
Abstract type parent: {AbstractTypeName} (defined in data-set-types.jl)
Resolution: {PT1H / PT15M / P1D / ...}
Filter field: {TimeUTC / HourUTC / GasDay / ...}
Zone filter: {"PriceArea" column, valid zones: [DK1, DK2, ...] / None — no zone filter}
Data available from: {date}
Chunking window: {Month(6) / Month(1) / ...}
Pagination required: {Yes / No}

## Verification step (do this first)
Before writing any code, make this API call and inspect the JSON record structure:
  GET https://api.energidataservice.dk/dataset/{EnergidataserviceName}?limit=3{&filter=...}
Confirm: exact field names, nullable fields, record ordering (newest-first?), integer vs float types.

## Column schema (from docs/dataset-catalog.md)
{paste the column table for this dataset}

## Implementation requirements
1. In src/data-types/{file}.jl:
   - Add `struct {DatasetName} <: {AbstractType} end`
   - Add `struct {DatasetName}ResponseAPI <: {AbstractResponseType}` with fields:
     bidding_zone::String, unit::String, quantity::Dict{Symbol,Vector},
     start_date::DateTime, end_date::DateTime, resolution::Period
   - Add inner constructor validating all quantity vectors have equal length
   - Implement Base.length, Base.lastindex, Base.getindex(i::Int) returning NamedTuple
2. In src/data-set-aux-func.jl:
   - Add `_get_data(records, ::Type{T}; ...) where T<:{DatasetName}` parsing all
     numeric columns to Vector{Union{Float64,Missing}}, pre-allocated with undef.
   - Add `_prepare_api` overload for T<:{DatasetName}:
     * Use filter field "{FilterField}" for start/end parameters
     * {Add PriceArea filter from zone argument / No zone filter — omit filter key}
     * Use _paginate_request if pagination is required, else _base_api_request
3. In src/package-aux-funcs-and-dics.jl, append:
   _dict_break_calls[{DatasetName}()]   = {Period}
   _dict_dataset_name[{DatasetName}()]  = "{EnergidataserviceName}"
   _dict_response_type[{DatasetName}()] = {DatasetName}ResponseAPI
4. In src/EnerginetData.jl, add exports:
   export {DatasetName}, {DatasetName}ResponseAPI

Follow the exact pattern of AFRRCapacityMarket in src/data-types/ancillary-services.jl
and src/data-set-aux-func.jl. Cross-check against the EntsoeData equivalent if one exists.
```

---

## Core Infrastructure Changes (required before Phase 2)

### 1. Make `zone` optional in `get_data` and `_prepare_api`

In `src/call-data-sets.jl`:
```julia
function get_data(
    start    :: DateTime,
    stop     :: DateTime,
    doc_type :: DatasetType;
    zone     :: Union{String, Nothing} = nothing,
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String} = nothing,
)
```

In all `_prepare_api` overloads, change `zone :: String` to `zone :: Union{String, Nothing}`.
Overloads for no-zone datasets can ignore the argument; overloads that need it can assert
`!isnothing(zone) || error("zone required for ...")`.

### 2. Add `_dict_filter_field` to dispatch dictionaries

```julia
const _dict_filter_field = Dict{DatasetType, String}()
```

This allows `_prepare_api` overloads to look up the correct start/end field name instead of
hardcoding `"start"`/`"end"` against `TimeUTC`.

---

## Testing Strategy

### Structure (mirrors EntsoeData)

```
scripts/
  test-api.jl                       # orchestrator — includes all sub-files
  type-tests/
    test-api-ancillary-services.jl  # AFRRCapacityMarket, mFRRCapacityMarket, MfrrCapacityMarketExtra
    test-api-fcr.jl                 # FcrDK1, FcrNdDK2, FFRDK2
    test-api-imbalance.jl           # ImbalancePrice, MfrrEnergyActivationMarket, CountertradeIntraday_v2
    test-api-prices.jl              # DayAheadPrices
    test-api-generation.jl          # GenerationProdTypeExchange, ElectricityProdex5MinRealtime
    test-api-consumption.jl         # ConsumptionGridAreaHour, ConsumptionConsumerCategoryHour
    test-api-system.jl              # PowerSystemRightNow, CO2Emis, CO2EmisProg, InertiaNordicSyncharea
    test-api-high-frequency.jl      # AfrrEnergyActivation, AfrrLfcActivationLimits, AfrrPicassoCorrections
    test-api-gas.jl                 # all gas datasets
```

### Core invariants to assert (per dataset)

These mirror the EntsoeData `@assert` pattern:

```julia
# 1. Return type is correct
@assert isa(d, {DatasetName}ResponseAPI) "Expected {DatasetName}ResponseAPI, got $(typeof(d))"

# 2. Non-empty response
@assert length(d) > 0 "Response is empty for {DatasetName}"

# 3. start_date ≤ end_date
@assert d.start_date <= d.end_date "start_date ($(d.start_date)) is after end_date ($(d.end_date))"

# 4. Length matches expected number of periods given resolution
expected_n = round(Int, (d.end_date - d.start_date) / resolution(d))
@assert length(d) == expected_n "Length mismatch: expected $expected_n, got $(length(d))"

# 5. Indexing works correctly
r1 = d[1]
@assert isa(r1, NamedTuple) "getindex should return a NamedTuple, got $(typeof(r1))"
@assert d[end] == d[length(d)] "d[end] and d[length(d)] should be equal"

# 6. Quantity columns are all present
expected_cols = {:UpPriceEUR, :DownPriceEUR, ...}  # from catalog
@assert Set(keys(d.quantity)) == expected_cols "Missing or unexpected columns in quantity dict"

# 7. Values are Float64 or Missing (no other types)
for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "Column $k has unexpected eltype $(eltype(v))"
end
```

For `EnerginetResponse`-backed datasets (future generic datasets using DataFrame):
```julia
@assert isa(d, EnerginetResponse) "Expected EnerginetResponse"
@assert !isempty(d.data) "DataFrame is empty"
@assert d.start_date <= d.end_date "Dates are reversed"
```

### Chunking test (long date range triggers auto-split)

For each dataset that has a `_dict_break_calls` entry, verify that a range exceeding the
chunk window returns the same data as sequential manual requests would:

```julia
# Long range (spans multiple chunks)
d_long = get_data(DateTime(2023,1,1), DateTime(2024,6,1), AFRRCapacityMarket(); zone="DK1")
@assert length(d_long) > 0 "Chunked request returned empty result"
@assert d_long.start_date <= d_long.end_date "Dates reversed after merge"

# Short range (no chunking)
d_short = get_data(DateTime(2024,1,1), DateTime(2024,1,7), AFRRCapacityMarket(); zone="DK1")
@assert length(d_short) == 7 * 24 "Expected 168 hourly records for a 7-day DK1 request"
```

### Full content of `scripts/test-api.jl` to create

```julia
# ============================================================
# EnerginetData.jl — API test script
# Run sections interactively or all at once to validate
# that each dataset can be fetched and parsed correctly.
#
# Modelled after /Users/licro/.julia/dev/EntsoeData/scripts/test-api.jl
# ============================================================

using EnerginetData
using Dates

# Shared date range used by most tests (small window to keep requests fast)
const startDate₊ = DateTime(2024, 1, 1, 0, 0)
const endDate₊   = DateTime(2024, 1, 8, 0, 0)   # 7 days

# ─── Ancillary services ──────────────────────────────────────
include("type-tests/test-api-ancillary-services.jl")

# ─── FCR / FFR ───────────────────────────────────────────────
# include("type-tests/test-api-fcr.jl")

# ─── Imbalance / 15-min activation ───────────────────────────
# include("type-tests/test-api-imbalance.jl")

# ─── Day-ahead prices ────────────────────────────────────────
# include("type-tests/test-api-prices.jl")

# ─── Generation & production ─────────────────────────────────
# include("type-tests/test-api-generation.jl")

# ─── Consumption ─────────────────────────────────────────────
# include("type-tests/test-api-consumption.jl")

# ─── System / real-time ──────────────────────────────────────
# include("type-tests/test-api-system.jl")

# ─── Millisecond high-frequency (short window only) ──────────
# include("type-tests/test-api-high-frequency.jl")

# ─── Gas ─────────────────────────────────────────────────────
# include("type-tests/test-api-gas.jl")
```

### Full content of `scripts/type-tests/test-api-ancillary-services.jl` to create

```julia
# ============================================================
# Ancillary Services dataset tests
# ============================================================

# ──────────────────────────────────────────────────────────────
# AFRRCapacityMarket — DK1, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, AFRRCapacityMarket(); zone="DK1")

@assert isa(d, AFRRCapacityMarketResponseAPI) "Expected AFRRCapacityMarketResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "AFRRCapacityMarket: response is empty"
@assert d.start_date <= d.end_date "AFRRCapacityMarket: start_date after end_date"
@assert length(d) == 7 * 24 "AFRRCapacityMarket DK1: expected $(7*24) hourly records, got $(length(d))"

# Indexing
r1 = d[1]
@assert isa(r1, NamedTuple) "AFRRCapacityMarket: d[1] should return a NamedTuple"
@assert d[end] == d[length(d)] "AFRRCapacityMarket: d[end] != d[length(d)]"

# All expected columns present
expected_cols = Set([:UpPriceEUR, :UpPriceDKK, :DownPriceEUR, :DownPriceDKK,
                     :UpDemandMW, :UpProcuredMW, :DownDemandMW, :DownProcuredMW])
@assert Set(keys(d.quantity)) == expected_cols "AFRRCapacityMarket: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

# Value types
for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "AFRRCapacityMarket: column $k has eltype $(eltype(v))"
end

# Nordic zone (SE3) — larger zone list
d_se = EnerginetData.get_data(startDate₊, endDate₊, AFRRCapacityMarket(); zone="SE3")
@assert length(d_se) > 0 "AFRRCapacityMarket SE3: response is empty"

# Long range (triggers chunking across Month(6) boundary)
d_long = EnerginetData.get_data(DateTime(2023,1,1), DateTime(2024,3,1), AFRRCapacityMarket(); zone="DK1")
@assert d_long.start_date <= d_long.end_date "AFRRCapacityMarket chunked: dates reversed"
@assert length(d_long) > 0 "AFRRCapacityMarket chunked: empty result"


# ──────────────────────────────────────────────────────────────
# mFRRCapacityMarket — DK1, 7-day window
# (Uncomment after Phase 1 is implemented)
# ──────────────────────────────────────────────────────────────

# d = EnerginetData.get_data(startDate₊, endDate₊, mFRRCapacityMarket(); zone="DK1")
# @assert isa(d, mFRRCapacityMarketResponseAPI) "Expected mFRRCapacityMarketResponseAPI"
# @assert length(d) == 7 * 24 "mFRRCapacityMarket DK1: expected $(7*24) records, got $(length(d))"
# @assert d.start_date <= d.end_date "mFRRCapacityMarket: dates reversed"
# r1 = d[1]; @assert isa(r1, NamedTuple) "mFRRCapacityMarket: d[1] not a NamedTuple"
# for (k,v) in d.quantity
#     @assert eltype(v) == Union{Float64,Missing} "mFRRCapacityMarket: column $k bad eltype"
# end

# d = EnerginetData.get_data(startDate₊, endDate₊, MfrrCapacityMarketExtra(); zone="DK1")
# @assert isa(d, MfrrCapacityMarketExtraResponseAPI) "Expected MfrrCapacityMarketExtraResponseAPI"
# @assert length(d) >= 0 "MfrrCapacityMarketExtra: negative length"  # may be empty if no extra auctions
```

### Contents of remaining type-test files to create (stubs — uncomment per phase)

Each file follows the same pattern as above. Key assertions per dataset:

| Dataset | Key assertion |
|---|---|
| FcrDK1 | `length(d) == 7 * 24`, no zone arg needed, `HourUTC`-keyed |
| FcrNdDK2 | `length(d) == 7 * 24 * 3` (3 products per hour), zone="DK2" |
| FFRDK2 | `length(d) == 7 * 24`, no zone arg |
| ImbalancePrice | `length(d) == 7 * 24 * 4` (15-min → 4 per hour), zone="DK1" |
| MfrrEnergyActivationMarket | `length(d) == 7 * 24 * 4`, zone="DK1" |
| DayAheadPrices | `length(d) == 7 * 24 * 4` (PT15M), zone="DK1" (data from 2025-10-01) |
| GenerationProdTypeExchange | multiple rows per timestamp (Version dimension) |
| CO2Emis | `length(d) == 7 * 24 * 12` (PT5M → 12 per hour), zone="DK1" |
| PowerSystemRightNow | `length(d) == 7 * 24 * 60` (PT1M), no zone |
| AfrrEnergyActivation | use 1-hour window only; assert rolling-window warning if > 3 months |
| GasCapacityUsage | `length(d) == 7` (P1D), no zone |
| StorageCapacity | `length(d) == 7` (P1D), no zone |

### Test for `list_datasets` and `get_metadata`

Add to `test-api.jl` (always active, no dataset implementation needed):

```julia
# ──────────────────────────────────────────────────────────────
# Metadata / discovery functions
# ──────────────────────────────────────────────────────────────

ds = EnerginetData.list_datasets()
@assert length(ds) > 40 "list_datasets: expected >40 datasets, got $(length(ds))"
@assert !any(d -> occursin(r"discontinued"i, get(d, "title", "")), ds) "list_datasets: includes discontinued datasets"

ds_all = EnerginetData.list_datasets(include_discontinued=true)
@assert length(ds_all) > length(ds) "list_datasets(include_discontinued=true) should return more datasets"

meta = EnerginetData.get_metadata("AfrrReservesNordic")
@assert get(meta, "datasetName", "") == "AfrrReservesNordic" "get_metadata: wrong datasetName"
```
