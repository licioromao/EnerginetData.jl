########################################################
#   Gas dataset types
#   Physical gas, gas market, and gas storage
########################################################

# ── Dataset dispatch tags ────────────────────────────────────────────────────

struct EntryExitGasquality        <: PhysicalGasDatasetType end
struct GasComposition             <: PhysicalGasDatasetType end
struct GasCapacityUsage           <: PhysicalGasDatasetType end
struct GasSystemCommercialBalance <: GasMarketDatasetType   end
struct GasDailyBalancingPrice     <: GasMarketDatasetType   end
struct StorageCapacity            <: GasStorageDatasetType  end
struct StorageNomination          <: GasStorageDatasetType  end
struct StorageAvailablePct        <: GasStorageDatasetType  end

# ── Response structs ─────────────────────────────────────────────────────────

"""
Hourly entry/exit gas quality data by entry/exit point.
Dimension column: `entry_exit_points`.
Numeric columns: GCV, NCV, Wobbe index, density, station flow (10 cols).
"""
struct EntryExitGasqualityResponseAPI <: PhysicalGasResponseAPI
    unit              :: String
    entry_exit_points :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end

function Base.:*(a::EntryExitGasqualityResponseAPI, b::EntryExitGasqualityResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return EntryExitGasqualityResponseAPI(
        a.unit,
        vcat(a.entry_exit_points, b.entry_exit_points),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::EntryExitGasqualityResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::EntryExitGasqualityResponseAPI, i::Int)
    return (;
        entry_exit_point = r.entry_exit_points[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly gas composition data (national, no zone).
Numeric columns: Methane, Ethane, Propane, etc. (21 cols).
"""
struct GasCompositionResponseAPI <: PhysicalGasResponseAPI
    unit       :: String
    quantity   :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date :: DateTime
    end_date   :: DateTime
    resolution :: Period
end

function Base.:*(a::GasCompositionResponseAPI, b::GasCompositionResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GasCompositionResponseAPI(a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::GasCompositionResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GasCompositionResponseAPI, i::Int)
    return (; (k => v[i] for (k, v) in r.quantity)...)
end

"""
Daily gas capacity usage by entry/exit point (GasDay resolution).
Dimension columns: `descriptions`, `directions`, `eic_codes`.
Numeric columns: MarketableCapacityFirm/Interruptible, CapacityFirm/Interruptible,
  BookedFirm/Interruptible.
"""
struct GasCapacityUsageResponseAPI <: PhysicalGasResponseAPI
    unit         :: String
    descriptions :: Vector{Union{String, Missing}}
    directions   :: Vector{Union{String, Missing}}
    eic_codes    :: Vector{Union{String, Missing}}
    quantity     :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period
end

function Base.:*(a::GasCapacityUsageResponseAPI, b::GasCapacityUsageResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GasCapacityUsageResponseAPI(
        a.unit,
        vcat(a.descriptions, b.descriptions),
        vcat(a.directions, b.directions),
        vcat(a.eic_codes, b.eic_codes),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::GasCapacityUsageResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GasCapacityUsageResponseAPI, i::Int)
    return (;
        description = r.descriptions[i],
        direction   = r.directions[i],
        eic_code    = r.eic_codes[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Daily gas system commercial balance (GasDay resolution).
Dimension columns: `balance_types`, `product_codes`, `created_dates`.
Numeric columns: greenZoneMin, greenZoneMax, Balance.
"""
struct GasSystemCommercialBalanceResponseAPI <: GasMarketResponseAPI
    unit          :: String
    balance_types :: Vector{Union{String, Missing}}
    product_codes :: Vector{Union{String, Missing}}
    created_dates :: Vector{Union{String, Missing}}
    quantity      :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date    :: DateTime
    end_date      :: DateTime
    resolution    :: Period
end

function Base.:*(a::GasSystemCommercialBalanceResponseAPI, b::GasSystemCommercialBalanceResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GasSystemCommercialBalanceResponseAPI(
        a.unit,
        vcat(a.balance_types, b.balance_types),
        vcat(a.product_codes, b.product_codes),
        vcat(a.created_dates, b.created_dates),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::GasSystemCommercialBalanceResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GasSystemCommercialBalanceResponseAPI, i::Int)
    return (;
        balance_type = r.balance_types[i],
        product_code = r.product_codes[i],
        created_date = r.created_dates[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Daily gas balancing price data (GasDay resolution, no zone).
Numeric columns: EEX spot/within-day prices, exchange rate, sale/purchase/marginal prices.
"""
struct GasDailyBalancingPriceResponseAPI <: GasMarketResponseAPI
    unit       :: String
    quantity   :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date :: DateTime
    end_date   :: DateTime
    resolution :: Period
end

function Base.:*(a::GasDailyBalancingPriceResponseAPI, b::GasDailyBalancingPriceResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GasDailyBalancingPriceResponseAPI(a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::GasDailyBalancingPriceResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GasDailyBalancingPriceResponseAPI, i::Int)
    return (; (k => v[i] for (k, v) in r.quantity)...)
end

"""
Daily storage capacity data (GasDay resolution).
Numeric columns: volume and injection/withdrawal technical/reserved/available (12 cols).
"""
struct StorageCapacityResponseAPI <: GasStorageResponseAPI
    unit       :: String
    quantity   :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date :: DateTime
    end_date   :: DateTime
    resolution :: Period
end

function Base.:*(a::StorageCapacityResponseAPI, b::StorageCapacityResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return StorageCapacityResponseAPI(a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::StorageCapacityResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::StorageCapacityResponseAPI, i::Int)
    return (; (k => v[i] for (k, v) in r.quantity)...)
end

"""
Hourly storage nomination data (HourUTC resolution).
Numeric columns: NominationInjectionFirm/Interruptible, NominationWithdrawalFirm/Interruptible.
"""
struct StorageNominationResponseAPI <: GasStorageResponseAPI
    unit       :: String
    quantity   :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date :: DateTime
    end_date   :: DateTime
    resolution :: Period
end

function Base.:*(a::StorageNominationResponseAPI, b::StorageNominationResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return StorageNominationResponseAPI(a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::StorageNominationResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::StorageNominationResponseAPI, i::Int)
    return (; (k => v[i] for (k, v) in r.quantity)...)
end

"""
Daily storage available percentage (GasDay resolution).
Numeric columns: CapProcInjExpected, CapProcInjActual, CapProcWitExpected, CapProcWitActual.
"""
struct StorageAvailablePctResponseAPI <: GasStorageResponseAPI
    unit       :: String
    quantity   :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date :: DateTime
    end_date   :: DateTime
    resolution :: Period
end

function Base.:*(a::StorageAvailablePctResponseAPI, b::StorageAvailablePctResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return StorageAvailablePctResponseAPI(a.unit, merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::StorageAvailablePctResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::StorageAvailablePctResponseAPI, i::Int)
    return (; (k => v[i] for (k, v) in r.quantity)...)
end
