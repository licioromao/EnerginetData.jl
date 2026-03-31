########################################################
#   Environment & Declaration dataset types
#   All subtypes of EnvironmentDatasetType / EnvironmentResponseAPI
########################################################

# ── Dataset dispatch tags ────────────────────────────────────────────────────

struct CO2Emis                            <: EnvironmentDatasetType end
struct CO2EmisProg                        <: EnvironmentDatasetType end
struct ConsumptionCoverageLocationBased   <: EnvironmentDatasetType end
struct ConsumptionCoverageTransmission    <: EnvironmentDatasetType end
struct ConsumptionCoverageNationalDecl    <: EnvironmentDatasetType end
struct DeclarationGridEmission            <: EnvironmentDatasetType end
struct DeclarationGridEmissionVer         <: EnvironmentDatasetType end
struct DeclarationGridmix                 <: EnvironmentDatasetType end
struct DeclarationGridmixVer              <: EnvironmentDatasetType end
struct DeclarationTransmissionEmission    <: EnvironmentDatasetType end
struct DeclarationTransmissionEmissionVer <: EnvironmentDatasetType end
struct DeclarationTransmissionGridmix     <: EnvironmentDatasetType end
struct DeclarationTransmissionGridmixVer  <: EnvironmentDatasetType end
struct DeclarationProduction              <: EnvironmentDatasetType end
struct DeclarationProductionVersion       <: EnvironmentDatasetType end
struct DeclarationImport                  <: EnvironmentDatasetType end
struct ProductionTypesImport              <: EnvironmentDatasetType end
struct ReCoverageMunicipality             <: EnvironmentDatasetType end

# ── Response structs ─────────────────────────────────────────────────────────

"""
5-minute CO2 emission intensity by price area.
Shared by `CO2Emis` and `CO2EmisProg`.
Numeric column: `CO2Emission`.
"""
struct CO2EmisResponseAPI <: EnvironmentResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period
end

function Base.:*(a::CO2EmisResponseAPI, b::CO2EmisResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return CO2EmisResponseAPI(a.bidding_zone, a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::CO2EmisResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::CO2EmisResponseAPI, i::Int)
    return (; (k => v[i] for (k, v) in r.quantity)...)
end

"""
Hourly consumption coverage by connected area and via area.
Shared by `ConsumptionCoverageLocationBased` and `ConsumptionCoverageTransmission`.
Dimension columns: `connected_areas`, `via_areas`, `updated_dates`.
Numeric columns: `SharePPM`, `ShareMWh`.
"""
struct ConsumptionCoverageResponseAPI <: EnvironmentResponseAPI
    bidding_zone    :: String
    unit            :: String
    connected_areas :: Vector{Union{String, Missing}}
    via_areas       :: Vector{Union{String, Missing}}
    updated_dates   :: Vector{Union{String, Missing}}
    quantity        :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date      :: DateTime
    end_date        :: DateTime
    resolution      :: Period
end

function Base.:*(a::ConsumptionCoverageResponseAPI, b::ConsumptionCoverageResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionCoverageResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.connected_areas, b.connected_areas),
        vcat(a.via_areas, b.via_areas),
        vcat(a.updated_dates, b.updated_dates),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionCoverageResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionCoverageResponseAPI, i::Int)
    return (;
        connected_area = r.connected_areas[i],
        via_area       = r.via_areas[i],
        updated_date   = r.updated_dates[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly national consumption coverage by connected area (no zone filter).
Used by `ConsumptionCoverageNationalDecl`.
Dimension column: `connected_areas`.
Numeric columns: `SharePPM`, `ShareMWh`.
"""
struct ConsumptionCoverageNationalResponseAPI <: EnvironmentResponseAPI
    unit            :: String
    connected_areas :: Vector{Union{String, Missing}}
    quantity        :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date      :: DateTime
    end_date        :: DateTime
    resolution      :: Period
end

function Base.:*(a::ConsumptionCoverageNationalResponseAPI, b::ConsumptionCoverageNationalResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionCoverageNationalResponseAPI(
        a.unit,
        vcat(a.connected_areas, b.connected_areas),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionCoverageNationalResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionCoverageNationalResponseAPI, i::Int)
    return (;
        connected_area = r.connected_areas[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly emission declaration by fuel allocation method and version.
Shared by all four DeclarationGrid/TransmissionEmission[Ver] types.
Dimension columns: `fuel_methods`, `versions`.
Numeric columns: `CO2originPerkWh`, `CO2PerkWh`, `CH4PerkWh`, `N2OPerkWh`, `TFactor`, `DFactor`.
"""
struct DeclarationEmissionResponseAPI <: EnvironmentResponseAPI
    bidding_zone :: String
    unit         :: String
    fuel_methods :: Vector{Union{String, Missing}}
    versions     :: Vector{Union{String, Missing}}
    quantity     :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period
end

function Base.:*(a::DeclarationEmissionResponseAPI, b::DeclarationEmissionResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return DeclarationEmissionResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.fuel_methods, b.fuel_methods),
        vcat(a.versions, b.versions),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::DeclarationEmissionResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::DeclarationEmissionResponseAPI, i::Int)
    return (;
        fuel_method = r.fuel_methods[i],
        version     = r.versions[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly grid mix declaration by connected area, report group, and version.
Shared by all four DeclarationGrid/TransmissionGridmix[Ver] types.
Dimension columns: `connected_areas`, `report_grp_codes`, `versions`, `report_grps`.
Numeric columns: `SharePPM`, `ShareMWh`, `CO2Emission`.
"""
struct DeclarationGridmixResponseAPI <: EnvironmentResponseAPI
    bidding_zone      :: String
    unit              :: String
    connected_areas   :: Vector{Union{String, Missing}}
    report_grp_codes  :: Vector{Union{String, Missing}}
    versions          :: Vector{Union{String, Missing}}
    report_grps       :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end

function Base.:*(a::DeclarationGridmixResponseAPI, b::DeclarationGridmixResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return DeclarationGridmixResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.connected_areas, b.connected_areas),
        vcat(a.report_grp_codes, b.report_grp_codes),
        vcat(a.versions, b.versions),
        vcat(a.report_grps, b.report_grps),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::DeclarationGridmixResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::DeclarationGridmixResponseAPI, i::Int)
    return (;
        connected_area  = r.connected_areas[i],
        report_grp_code = r.report_grp_codes[i],
        version         = r.versions[i],
        report_grp      = r.report_grps[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly production declaration by version, fuel method, report group, production type, delivery type.
Shared by `DeclarationProduction` and `DeclarationProductionVersion`.
Dimension columns: `versions`, `fuel_methods`, `report_grp_codes`, `prod_types`, `delivery_types`.
Numeric columns: `Production_MWh`, `ShareTotal`, `ShareGrid`, `FuelConsumptionGJ`,
  and per-pollutant columns: `CO2PerkWh`, `CO2originPerkWh`, `SO2PerkWh`, `NOxPerkWh`,
  `NMvocPerkWh`, `CH4PerkWh`, `COPerkWh`, `N2OPerkWh`, `SlagPerkWh`, `FlyAshPerkWh`,
  `ParticlesPerkWh`, `WastePerkWh`, `DesulpPerkWh`.
"""
struct DeclarationProductionResponseAPI <: EnvironmentResponseAPI
    bidding_zone     :: String
    unit             :: String
    versions         :: Vector{Union{String, Missing}}
    fuel_methods     :: Vector{Union{String, Missing}}
    report_grp_codes :: Vector{Union{String, Missing}}
    prod_types       :: Vector{Union{String, Missing}}
    delivery_types   :: Vector{Union{String, Missing}}
    quantity         :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date       :: DateTime
    end_date         :: DateTime
    resolution       :: Period
end

function Base.:*(a::DeclarationProductionResponseAPI, b::DeclarationProductionResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return DeclarationProductionResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.versions, b.versions),
        vcat(a.fuel_methods, b.fuel_methods),
        vcat(a.report_grp_codes, b.report_grp_codes),
        vcat(a.prod_types, b.prod_types),
        vcat(a.delivery_types, b.delivery_types),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::DeclarationProductionResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::DeclarationProductionResponseAPI, i::Int)
    return (;
        version         = r.versions[i],
        fuel_method     = r.fuel_methods[i],
        report_grp_code = r.report_grp_codes[i],
        prod_type       = r.prod_types[i],
        delivery_type   = r.delivery_types[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Annual emission declaration for imports by connected area, report/production type.
Used by `DeclarationImport`. Time key: `ValidYear`.
Dimension columns: `connected_areas`, `report_codes`, `bcodes`, `rap_grps`, `prod_types`.
"""
struct DeclarationImportResponseAPI <: EnvironmentResponseAPI
    unit            :: String
    connected_areas :: Vector{Union{String, Missing}}
    report_codes    :: Vector{Union{String, Missing}}
    bcodes          :: Vector{Union{String, Missing}}
    rap_grps        :: Vector{Union{String, Missing}}
    prod_types      :: Vector{Union{String, Missing}}
    quantity        :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date      :: DateTime
    end_date        :: DateTime
    resolution      :: Period
end

function Base.:*(a::DeclarationImportResponseAPI, b::DeclarationImportResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return DeclarationImportResponseAPI(
        a.unit,
        vcat(a.connected_areas, b.connected_areas),
        vcat(a.report_codes, b.report_codes),
        vcat(a.bcodes, b.bcodes),
        vcat(a.rap_grps, b.rap_grps),
        vcat(a.prod_types, b.prod_types),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::DeclarationImportResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::DeclarationImportResponseAPI, i::Int)
    return (;
        connected_area = r.connected_areas[i],
        report_code    = r.report_codes[i],
        bcode          = r.bcodes[i],
        rap_grp        = r.rap_grps[i],
        prod_type      = r.prod_types[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly production type import shares by report code and production type.
Used by `ProductionTypesImport`.
Dimension columns: `report_codes`, `bcodes`, `rap_grps`, `report_grps`.
Numeric column: `ShareGrid`.
"""
struct ProductionTypesImportResponseAPI <: EnvironmentResponseAPI
    bidding_zone :: String
    unit         :: String
    report_codes :: Vector{Union{String, Missing}}
    bcodes       :: Vector{Union{String, Missing}}
    rap_grps     :: Vector{Union{String, Missing}}
    report_grps  :: Vector{Union{String, Missing}}
    quantity     :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period
end

function Base.:*(a::ProductionTypesImportResponseAPI, b::ProductionTypesImportResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ProductionTypesImportResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.report_codes, b.report_codes),
        vcat(a.bcodes, b.bcodes),
        vcat(a.rap_grps, b.rap_grps),
        vcat(a.report_grps, b.report_grps),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ProductionTypesImportResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ProductionTypesImportResponseAPI, i::Int)
    return (;
        report_code = r.report_codes[i],
        bcode       = r.bcodes[i],
        rap_grp     = r.rap_grps[i],
        report_grp  = r.report_grps[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly renewable energy coverage by municipality.
Used by `ReCoverageMunicipality`.
Dimension column: `municipality_nos`.
Numeric columns: `REshare`, `REekWhKeep`, `ConsumptionkWh`.
"""
struct ReCoverageMunicipalityResponseAPI <: EnvironmentResponseAPI
    unit              :: String
    municipality_nos  :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end

function Base.:*(a::ReCoverageMunicipalityResponseAPI, b::ReCoverageMunicipalityResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ReCoverageMunicipalityResponseAPI(
        a.unit,
        vcat(a.municipality_nos, b.municipality_nos),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ReCoverageMunicipalityResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ReCoverageMunicipalityResponseAPI, i::Int)
    return (;
        municipality_no = r.municipality_nos[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end
