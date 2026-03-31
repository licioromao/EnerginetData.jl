# ============================================================
# Electricity Market dataset types
#
# Datasets covered:
#   CountertradeIntraday       — Countertrade Intraday v2 (15-min volumes)
#   DayAheadPrices             — Day-ahead settlement prices (PT15M)
#   ForeignExchange            — Cross-border exchange volumes (PT1H)
#   ElectricityProdex5Min      — 5-min production and exchange (PT5M)
# ============================================================

struct CountertradeIntraday <: ElectricityMarketDatasetType end

"""
    CountertradeIntradayResponseAPI

Response type for the CountertradeIntraday_v2 dataset (15-min countertrade volumes).
No zone filter. Includes `Version` and `PublicationDate` dimension fields.

# Fields
- `versions`: String vector of the version tag (e.g. `"2"`).
- `publication_dates`: String vector of publication timestamps.
- `quantity`: Dict with keys `:VolumeUpMW`, `:VolumeDownMW`.
- `resolution`: `Minute(15)`.
"""
struct CountertradeIntradayResponseAPI <: ElectricityMarketResponseAPI
    bidding_zone      :: String
    unit              :: String
    versions          :: Vector{Union{String, Missing}}
    publication_dates :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period

    function CountertradeIntradayResponseAPI(bidding_zone, unit, versions, publication_dates,
                                              quantity, start_date, end_date, resolution)
        n = length(versions)
        length(publication_dates) == n ||
            error("publication_dates length ≠ versions length ($n)")
        lengths = unique(length(v) for v in values(quantity))
        (isempty(lengths) || (length(lengths) == 1 && first(lengths) == n)) ||
            error("quantity vector lengths do not match versions length $n; got: $lengths")
        new(bidding_zone, unit, versions, publication_dates, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::CountertradeIntradayResponseAPI)    = length(r.versions)
Base.lastindex(r::CountertradeIntradayResponseAPI) = length(r)

function Base.getindex(r::CountertradeIntradayResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    qty = NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
    return merge((Version=r.versions[i], PublicationDate=r.publication_dates[i]), qty)
end

function Base.:*(a::CountertradeIntradayResponseAPI, b::CountertradeIntradayResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return CountertradeIntradayResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.versions, b.versions),
        vcat(a.publication_dates, b.publication_dates),
        merged_qty,
        a.start_date, b.end_date, a.resolution,
    )
end

# ── Day-ahead prices ─────────────────────────────────────────

struct DayAheadPrices <: ElectricityMarketDatasetType end

"""
    DayAheadPricesResponseAPI

Response type for the DayAheadPrices dataset (15-min settlement prices).
Data available from 2025-10-01.

# Fields
- `quantity`: Dict with keys `:DayAheadPriceEUR`, `:DayAheadPriceDKK`.
- `resolution`: `Minute(15)`.
"""
struct DayAheadPricesResponseAPI <: ElectricityMarketResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function DayAheadPricesResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::DayAheadPricesResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::DayAheadPricesResponseAPI) = length(r)

function Base.getindex(r::DayAheadPricesResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── Foreign exchange ─────────────────────────────────────────

struct ForeignExchange <: ElectricityMarketDatasetType end

"""
    ForeignExchangeResponseAPI

Response type for the ForeignExchange dataset (hourly cross-border exchange volumes).

# Fields
- `quantity`: Dict with keys:
    `:ExchangeImportSE_MWh`, `:ExchangeExportSE_MWh`,
    `:ExchangeImportGE_MWh`, `:ExchangeExportGE_MWh`,
    `:ExchangeImportNL_MWh`, `:ExchangeExportNL_MWh`,
    `:ExchangeImportNO_MWh`, `:ExchangeExportNO_MWh`,
    `:ExchangeImportGB_MWh`, `:ExchangeExportGB_MWh`.
- `resolution`: `Hour(1)`.
"""
struct ForeignExchangeResponseAPI <: ElectricityMarketResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function ForeignExchangeResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::ForeignExchangeResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::ForeignExchangeResponseAPI) = length(r)

function Base.getindex(r::ForeignExchangeResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── 5-minute production and exchange ─────────────────────────

struct ElectricityProdex5Min <: ElectricityMarketDatasetType end

"""
    ElectricityProdex5MinResponseAPI

Response type for the ElectricityProdex5MinRealtime dataset
(5-min realtime production and cross-border exchange volumes).

# Fields
- `quantity`: Dict with keys:
    `:ProductionLt100MW`, `:ProductionGe100MW`,
    `:OffshoreWindPower`, `:OnshoreWindPower`, `:SolarPower`,
    `:ExchangeGreatBelt`, `:ExchangeGermany`, `:ExchangeNetherlands`,
    `:ExchangeGreatBritain`, `:ExchangeNorway`, `:ExchangeSweden`, `:BornholmSE4`.
- `resolution`: `Minute(5)`.
"""
struct ElectricityProdex5MinResponseAPI <: ElectricityMarketResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function ElectricityProdex5MinResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::ElectricityProdex5MinResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::ElectricityProdex5MinResponseAPI) = length(r)

function Base.getindex(r::ElectricityProdex5MinResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end
