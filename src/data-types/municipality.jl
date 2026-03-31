########################################################
#   Municipality dataset types
#   All subtypes of MunicipalityDatasetType / MunicipalityResponseAPI
########################################################

# ── Dataset dispatch tags ────────────────────────────────────────────────────

struct CapacityPerMunicipality                    <: MunicipalityDatasetType end
struct DatahubMeasuringPointStatsMunicipality     <: MunicipalityDatasetType end

# ── Response structs ─────────────────────────────────────────────────────────

"""
Monthly installed capacity by municipality.
Dimension column: `municipality_nos`.
Numeric columns: `CapacityGe100MW`, `CapacityLt100MW`, `OffshoreWindCapacity`,
  `OnshoreWindCapacity`, `SolarPowerCapacity`, `NumberGenerationUnitsGe100MW`,
  `NumberGenerationUnitsLt100MW`, `NumberOffshoreWindGenerators`,
  `NumberOnshoreWindGenerators`, `NumberSolarPanels`.
"""
struct CapacityPerMunicipalityResponseAPI <: MunicipalityResponseAPI
    unit             :: String
    municipality_nos :: Vector{Union{String, Missing}}
    quantity         :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date       :: DateTime
    end_date         :: DateTime
    resolution       :: Period
end

function Base.:*(a::CapacityPerMunicipalityResponseAPI, b::CapacityPerMunicipalityResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return CapacityPerMunicipalityResponseAPI(
        a.unit,
        vcat(a.municipality_nos, b.municipality_nos),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::CapacityPerMunicipalityResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::CapacityPerMunicipalityResponseAPI, i::Int)
    return (;
        municipality_no = r.municipality_nos[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Monthly datahub measuring point statistics by municipality.
Dimension columns: `municipality_nos`, `settlement_methods`, `settlement_method_descs`,
  `mp_physical_statuses`, `mp_physical_status_descs`, `mp_types`, `mp_type_descs`,
  `meter_reading_occurrences`, `meter_reading_occurrence_descs`.
Numeric column: `Number_MP`.
"""
struct DatahubMeasuringPointStatsMunicipalityResponseAPI <: MunicipalityResponseAPI
    unit                         :: String
    municipality_nos             :: Vector{Union{String, Missing}}
    settlement_methods           :: Vector{Union{String, Missing}}
    mp_physical_statuses         :: Vector{Union{String, Missing}}
    mp_types                     :: Vector{Union{String, Missing}}
    meter_reading_occurrences    :: Vector{Union{String, Missing}}
    quantity                     :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date                   :: DateTime
    end_date                     :: DateTime
    resolution                   :: Period
end

function Base.:*(a::DatahubMeasuringPointStatsMunicipalityResponseAPI,
                 b::DatahubMeasuringPointStatsMunicipalityResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return DatahubMeasuringPointStatsMunicipalityResponseAPI(
        a.unit,
        vcat(a.municipality_nos, b.municipality_nos),
        vcat(a.settlement_methods, b.settlement_methods),
        vcat(a.mp_physical_statuses, b.mp_physical_statuses),
        vcat(a.mp_types, b.mp_types),
        vcat(a.meter_reading_occurrences, b.meter_reading_occurrences),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::DatahubMeasuringPointStatsMunicipalityResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::DatahubMeasuringPointStatsMunicipalityResponseAPI, i::Int)
    return (;
        municipality_no          = r.municipality_nos[i],
        settlement_method        = r.settlement_methods[i],
        mp_physical_status       = r.mp_physical_statuses[i],
        mp_type                  = r.mp_types[i],
        meter_reading_occurrence = r.meter_reading_occurrences[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end
