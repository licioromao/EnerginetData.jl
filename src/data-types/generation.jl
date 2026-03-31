# ============================================================
# Renewable Energy / Electricity Production dataset types
#
# Datasets covered:
#   GenerationProdTypeExchange    — Hourly generation by type + exchange (with Version dim)
#   ProductionConsumptionSettlement — Hourly settled production/consumption (MWh)
#   ProductionRegionHour          — Hourly production by region and type (long-format)
#   Forecasts5Min                 — 5-min wind/solar forecasts (ForecastType dim)
#   PowerSystemRightNow           — 1-min realtime system snapshot (no zone)
# ============================================================

# ── GenerationProdTypeExchange ───────────────────────────────

struct GenerationProdTypeExchange <: RenewableEnergyDatasetType end

"""
    GenerationProdTypeExchangeResponseAPI

Response type for the GenerationProdTypeExchange dataset.
Includes a `Version` string dimension per record.

# Fields
- `versions`: Version tag per record (e.g. `"Initial"`, `"Revised"`).
- `quantity`: Dict with 19 numeric columns.
- `resolution`: `Hour(1)`.
"""
struct GenerationProdTypeExchangeResponseAPI <: RenewableEnergyResponseAPI
    bidding_zone :: String
    unit         :: String
    versions     :: Vector{Union{String, Missing}}
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function GenerationProdTypeExchangeResponseAPI(bidding_zone, unit, versions, quantity,
                                                    start_date, end_date, resolution)
        n = length(versions)
        lengths = unique(length(v) for v in values(quantity))
        (isempty(lengths) || (length(lengths) == 1 && first(lengths) == n)) ||
            error("quantity vector lengths do not match versions length $n; got: $lengths")
        new(bidding_zone, unit, versions, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::GenerationProdTypeExchangeResponseAPI)    = length(r.versions)
Base.lastindex(r::GenerationProdTypeExchangeResponseAPI) = length(r)

function Base.getindex(r::GenerationProdTypeExchangeResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    qty = NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
    return merge((Version=r.versions[i],), qty)
end

function Base.:*(a::GenerationProdTypeExchangeResponseAPI, b::GenerationProdTypeExchangeResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GenerationProdTypeExchangeResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.versions, b.versions),
        merged_qty,
        a.start_date, b.end_date, a.resolution,
    )
end

# ── ProductionConsumptionSettlement ──────────────────────────

struct ProductionConsumptionSettlement <: RenewableEnergyDatasetType end

"""
    ProductionConsumptionSettlementResponseAPI

Response type for the ProductionConsumptionSettlement dataset.
Hourly settled production and consumption breakdown (MWh).

# Fields
- `quantity`: Dict with 25 numeric columns (MWh values).
- `resolution`: `Hour(1)`.
"""
struct ProductionConsumptionSettlementResponseAPI <: RenewableEnergyResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function ProductionConsumptionSettlementResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::ProductionConsumptionSettlementResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::ProductionConsumptionSettlementResponseAPI) = length(r)

function Base.getindex(r::ProductionConsumptionSettlementResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── ProductionRegionHour ─────────────────────────────────────

struct ProductionRegionHour <: RenewableEnergyDatasetType end

"""
    ProductionRegionHourResponseAPI

Long-format response for the ProductionRegionHour dataset.
Multiple rows per hour: one per RegionName × ProductionType2 × ProductionType3 combination.
Filter via `zone` kwarg which maps to the `RegionName` API filter.

# Fields
- `region_names`: RegionName per row.
- `prod_types2`: ProductionType2 (broad category, e.g. "VE", "Termisk") per row.
- `prod_types3`: ProductionType3 (specific type, e.g. "Sol", "Vind") per row.
- `quantity`: Dict with key `:Production_kWh`.
"""
struct ProductionRegionHourResponseAPI <: RenewableEnergyResponseAPI
    unit          :: String
    region_names  :: Vector{Union{String, Missing}}
    prod_types2   :: Vector{Union{String, Missing}}
    prod_types3   :: Vector{Union{String, Missing}}
    quantity      :: Dict{Symbol, Vector}
    start_date    :: DateTime
    end_date      :: DateTime
    resolution    :: Period

    function ProductionRegionHourResponseAPI(unit, region_names, prod_types2, prod_types3,
                                              quantity, start_date, end_date, resolution)
        n = length(region_names)
        length(prod_types2) == n || error("prod_types2 length ≠ $n")
        length(prod_types3) == n || error("prod_types3 length ≠ $n")
        lengths = unique(length(v) for v in values(quantity))
        (isempty(lengths) || (length(lengths) == 1 && first(lengths) == n)) ||
            error("quantity vector lengths do not match row count $n; got: $lengths")
        new(unit, region_names, prod_types2, prod_types3, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::ProductionRegionHourResponseAPI)    = length(r.region_names)
Base.lastindex(r::ProductionRegionHourResponseAPI) = length(r)

function Base.getindex(r::ProductionRegionHourResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    qty = NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
    return merge((RegionName=r.region_names[i], ProductionType2=r.prod_types2[i],
                  ProductionType3=r.prod_types3[i]), qty)
end

function Base.:*(a::ProductionRegionHourResponseAPI, b::ProductionRegionHourResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ProductionRegionHourResponseAPI(
        a.unit,
        vcat(a.region_names, b.region_names),
        vcat(a.prod_types2, b.prod_types2),
        vcat(a.prod_types3, b.prod_types3),
        merged_qty,
        a.start_date, b.end_date, a.resolution,
    )
end

# ── Forecasts5Min ────────────────────────────────────────────

struct Forecasts5Min <: RenewableEnergyDatasetType end

"""
    Forecasts5MinResponseAPI

Response type for the Forecasts_5Min dataset (5-min wind/solar forecasts by type).
Multiple rows per timestamp: one per ForecastType (Offshore Wind, Onshore Wind, Solar).

# Fields
- `forecast_types`: ForecastType string per row (e.g. `"Offshore Wind"`).
- `quantity`: Dict with keys `:ForecastDayAhead`, `:Forecast5Hour`, `:Forecast1Hour`, `:ForecastCurrent`.
- `resolution`: `Minute(5)`.
"""
struct Forecasts5MinResponseAPI <: RenewableEnergyResponseAPI
    bidding_zone   :: String
    unit           :: String
    forecast_types :: Vector{Union{String, Missing}}
    quantity       :: Dict{Symbol, Vector}
    start_date     :: DateTime
    end_date       :: DateTime
    resolution     :: Period

    function Forecasts5MinResponseAPI(bidding_zone, unit, forecast_types, quantity,
                                       start_date, end_date, resolution)
        n = length(forecast_types)
        lengths = unique(length(v) for v in values(quantity))
        (isempty(lengths) || (length(lengths) == 1 && first(lengths) == n)) ||
            error("quantity vector lengths do not match forecast_types length $n; got: $lengths")
        new(bidding_zone, unit, forecast_types, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::Forecasts5MinResponseAPI)    = length(r.forecast_types)
Base.lastindex(r::Forecasts5MinResponseAPI) = length(r)

function Base.getindex(r::Forecasts5MinResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    qty = NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
    return merge((ForecastType=r.forecast_types[i],), qty)
end

function Base.:*(a::Forecasts5MinResponseAPI, b::Forecasts5MinResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return Forecasts5MinResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.forecast_types, b.forecast_types),
        merged_qty,
        a.start_date, b.end_date, a.resolution,
    )
end

# ── PowerSystemRightNow ──────────────────────────────────────

struct PowerSystemRightNow <: RenewableEnergyDatasetType end

"""
    PowerSystemRightNowResponseAPI

Response type for the PowerSystemRightNow dataset (1-min realtime system snapshot).
No zone filter. Covers whole DK system.

# Fields
- `quantity`: Dict with 22 numeric columns.
- `resolution`: `Minute(1)`.
"""
struct PowerSystemRightNowResponseAPI <: RenewableEnergyResponseAPI
    unit       :: String
    quantity   :: Dict{Symbol, Vector}
    start_date :: DateTime
    end_date   :: DateTime
    resolution :: Period

    function PowerSystemRightNowResponseAPI(unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::PowerSystemRightNowResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::PowerSystemRightNowResponseAPI) = length(r)

function Base.getindex(r::PowerSystemRightNowResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

function Base.:*(a::PowerSystemRightNowResponseAPI, b::PowerSystemRightNowResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return PowerSystemRightNowResponseAPI(a.unit, merged_qty, a.start_date, b.end_date, a.resolution)
end
