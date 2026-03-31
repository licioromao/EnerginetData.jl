"""
    DatasetType

Root abstract type for all Energinet dataset dispatch tags.
Concrete subtypes are zero-field structs passed to [`get_data`](@ref) to select which
dataset to query.
"""
abstract type DatasetType end

abstract type ResponseAPI end

# -----------------------------------------------------------------------
# Dataset type hierarchy
# -----------------------------------------------------------------------

abstract type ElectricityConsumptionDatasetType <: DatasetType end
abstract type ElectricityProductionDatasetType  <: DatasetType end
abstract type ElectricityMarketDatasetType      <: DatasetType end
abstract type AncillaryServicesDatasetType      <: DatasetType end
abstract type TransmissionDatasetType           <: DatasetType end
abstract type EnvironmentDatasetType            <: DatasetType end
abstract type MunicipalityDatasetType           <: DatasetType end
abstract type RenewableEnergyDatasetType        <: DatasetType end
abstract type PhysicalGasDatasetType            <: DatasetType end
abstract type GasMarketDatasetType              <: DatasetType end
abstract type GasStorageDatasetType             <: DatasetType end

# -----------------------------------------------------------------------
# Response type hierarchy (mirrors DatasetType 1-to-1)
# -----------------------------------------------------------------------

abstract type ElectricityConsumptionResponseAPI <: ResponseAPI end
abstract type ElectricityProductionResponseAPI  <: ResponseAPI end
abstract type ElectricityMarketResponseAPI      <: ResponseAPI end
abstract type AncillaryServicesResponseAPI      <: ResponseAPI end
abstract type TransmissionResponseAPI           <: ResponseAPI end
abstract type EnvironmentResponseAPI            <: ResponseAPI end
abstract type MunicipalityResponseAPI           <: ResponseAPI end
abstract type RenewableEnergyResponseAPI        <: ResponseAPI end
abstract type PhysicalGasResponseAPI            <: ResponseAPI end
abstract type GasMarketResponseAPI              <: ResponseAPI end
abstract type GasStorageResponseAPI             <: ResponseAPI end

include("data-types/ancillary-services.jl")
include("data-types/electricity-market.jl")
include("data-types/generation.jl")
include("data-types/consumption.jl")
include("data-types/environment.jl")
include("data-types/municipality.jl")
include("data-types/transmission.jl")
include("data-types/gas.jl")

# -----------------------------------------------------------------------
# Generic response wrapper (used at scaffolding stage and for simple datasets)
# -----------------------------------------------------------------------

"""
    EnerginetResponse{T<:DatasetType}

Generic response container wrapping a `DataFrame` of records for dataset type `T`.

# Fields
- `dataset_type::T`: The dataset dispatch tag.
- `data::Dict{Symbol, Vector}`: Parsed records.
- `start_date::DateTime`: Requested start of the date range.
- `end_date::DateTime`: Requested end of the date range.
"""
struct EnerginetResponse{T<:DatasetType} <: ResponseAPI
    dataset_type :: T
    data         :: DataFrame
    start_date   :: DateTime
    end_date     :: DateTime
end

# -----------------------------------------------------------------------
# Accessors — generic (all ResponseAPI subtypes that have these fields)
# -----------------------------------------------------------------------

start_date(r::ResponseAPI) = r.start_date
end_date(r::ResponseAPI)   = r.end_date
records(r::EnerginetResponse) = r.data

# -----------------------------------------------------------------------
# Merge operator: concatenate two responses of the same type
# -----------------------------------------------------------------------

# EnerginetResponse: merge by concatenating DataFrames
function Base.:*(a::EnerginetResponse, b::EnerginetResponse)
    return EnerginetResponse(a.dataset_type, vcat(a.data, b.data), a.start_date, b.end_date)
end

# ElectricityMarketResponseAPI: merge for standard 6-field numeric-only types.
# Mixed-dimension types (CountertradeIntraday) have their own overloads defined first.
function Base.:*(a::T, b::T) where T <: ElectricityMarketResponseAPI
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return T(a.bidding_zone, a.unit, merged, a.start_date, b.end_date, a.resolution)
end

# AncillaryServicesResponseAPI: merge by concatenating each quantity vector
function Base.:*(a::T, b::T) where T <: AncillaryServicesResponseAPI
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return T(a.bidding_zone, a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.prod(responses::Vector{<:ResponseAPI})
    isempty(responses) && error("Cannot merge an empty list of responses.")
    return reduce(*, responses)
end
