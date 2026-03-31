########################################################
#   Transmission / Grid dataset types
#   All subtypes of TransmissionDatasetType / TransmissionResponseAPI
########################################################

# ── Dataset dispatch tags ────────────────────────────────────────────────────

struct GridCapacityMapDSO  <: TransmissionDatasetType end
struct GridCapacityMapTSO  <: TransmissionDatasetType end
struct ConnectionPointsInGrid <: TransmissionDatasetType end
struct Transmissionlines   <: TransmissionDatasetType end

# ── Response structs ─────────────────────────────────────────────────────────

"""
Monthly DSO grid capacity map by station.
Dimension columns: `dso_abbreviations`, `dso_names`, `tso_abbreviations`, `voltage_levels`.
Numeric columns: capacity and connected MW values + lat/lon.
"""
struct GridCapacityMapDSOResponseAPI <: TransmissionResponseAPI
    unit              :: String
    dso_abbreviations :: Vector{Union{String, Missing}}
    dso_names         :: Vector{Union{String, Missing}}
    tso_abbreviations :: Vector{Union{String, Missing}}
    voltage_levels    :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end

function Base.:*(a::GridCapacityMapDSOResponseAPI, b::GridCapacityMapDSOResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GridCapacityMapDSOResponseAPI(
        a.unit,
        vcat(a.dso_abbreviations, b.dso_abbreviations),
        vcat(a.dso_names, b.dso_names),
        vcat(a.tso_abbreviations, b.tso_abbreviations),
        vcat(a.voltage_levels, b.voltage_levels),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::GridCapacityMapDSOResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GridCapacityMapDSOResponseAPI, i::Int)
    return (;
        dso_abbreviation = r.dso_abbreviations[i],
        dso_name         = r.dso_names[i],
        tso_abbreviation = r.tso_abbreviations[i],
        voltage_level    = r.voltage_levels[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Monthly TSO grid capacity map by station.
Dimension columns: `tso_abbreviations`, `tso_names`, `grid_preconditions`, `voltage_levels`.
Numeric columns: capacity in percent + lat/lon.
"""
struct GridCapacityMapTSOResponseAPI <: TransmissionResponseAPI
    unit              :: String
    tso_abbreviations :: Vector{Union{String, Missing}}
    tso_names         :: Vector{Union{String, Missing}}
    grid_preconditions :: Vector{Union{String, Missing}}
    voltage_levels    :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end

function Base.:*(a::GridCapacityMapTSOResponseAPI, b::GridCapacityMapTSOResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GridCapacityMapTSOResponseAPI(
        a.unit,
        vcat(a.tso_abbreviations, b.tso_abbreviations),
        vcat(a.tso_names, b.tso_names),
        vcat(a.grid_preconditions, b.grid_preconditions),
        vcat(a.voltage_levels, b.voltage_levels),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::GridCapacityMapTSOResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GridCapacityMapTSOResponseAPI, i::Int)
    return (;
        tso_abbreviation  = r.tso_abbreviations[i],
        tso_name          = r.tso_names[i],
        grid_precondition = r.grid_preconditions[i],
        voltage_level     = r.voltage_levels[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Static connection points in the grid (no time dimension).
Dimension columns: `codes`, `names`, `municipality_nos`, `municipalities`,
  `region_names`, `net_company_names`.
Numeric columns: `ConnectionPointLatitude`, `ConnectionPointLongitude`.
`start_date` and `end_date` are set to `DateTime(0)` (static dataset).
"""
struct ConnectionPointsInGridResponseAPI <: TransmissionResponseAPI
    unit               :: String
    codes              :: Vector{Union{String, Missing}}
    names              :: Vector{Union{String, Missing}}
    municipality_nos   :: Vector{Union{String, Missing}}
    municipalities     :: Vector{Union{String, Missing}}
    region_names       :: Vector{Union{String, Missing}}
    net_company_names  :: Vector{Union{String, Missing}}
    quantity           :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date         :: DateTime
    end_date           :: DateTime
    resolution         :: Period
end

function Base.:*(a::ConnectionPointsInGridResponseAPI, b::ConnectionPointsInGridResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConnectionPointsInGridResponseAPI(
        a.unit,
        vcat(a.codes, b.codes),
        vcat(a.names, b.names),
        vcat(a.municipality_nos, b.municipality_nos),
        vcat(a.municipalities, b.municipalities),
        vcat(a.region_names, b.region_names),
        vcat(a.net_company_names, b.net_company_names),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConnectionPointsInGridResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConnectionPointsInGridResponseAPI, i::Int)
    return (;
        code             = r.codes[i],
        name             = r.names[i],
        municipality_no  = r.municipality_nos[i],
        municipality     = r.municipalities[i],
        region_name      = r.region_names[i],
        net_company_name = r.net_company_names[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly transmission line exchange data by connected area.
Dimension column: `connected_areas`.
Numeric columns: `ImportCapacity`, `ExportCapacity`, `ScheduledExchangeDayAhead`,
  `ScheduledExchangeIntraday`, `PhysicalExchangeNonvalidated`, `PhysicalExchangeSettlement`,
  `CongestionIncomeDKK`, `HomePriceDKK`, `ConnectedPriceDKK`,
  `CongestionIncomeEUR`, `HomePriceEUR`, `ConnectedPriceEUR`.
"""
struct TransmissionlinesResponseAPI <: TransmissionResponseAPI
    bidding_zone    :: String
    unit            :: String
    connected_areas :: Vector{Union{String, Missing}}
    quantity        :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date      :: DateTime
    end_date        :: DateTime
    resolution      :: Period
end

function Base.:*(a::TransmissionlinesResponseAPI, b::TransmissionlinesResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return TransmissionlinesResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.connected_areas, b.connected_areas),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::TransmissionlinesResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::TransmissionlinesResponseAPI, i::Int)
    return (;
        connected_area = r.connected_areas[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end
