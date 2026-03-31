# ============================================================
# Ancillary Services dataset types
#
# Datasets covered:
#   AFRRCapacityMarket    — aFRR capacity market (Nordic)
#   mFRRCapacityMarket    — mFRR capacity market
#   MfrrCapacityMarketExtra — mFRR extra auctions
#   FcrDK1                — Frequency Containment Reserve, DK1
#   FFRDK2                — Fast Frequency Reserve, DK2
#   FcrNdDK2              — FCR Nordic Design, DK2/SE zones (long-format)
# ============================================================

# ── aFRR ────────────────────────────────────────────────────

struct AFRRCapacityMarket <: AncillaryServicesDatasetType end

struct AFRRCapacityMarketResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function AFRRCapacityMarketResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have the same length; got lengths: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::AFRRCapacityMarketResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::AFRRCapacityMarketResponseAPI) = length(r)

function Base.getindex(r::AFRRCapacityMarketResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── mFRR ────────────────────────────────────────────────────

struct mFRRCapacityMarket <: AncillaryServicesDatasetType end
struct MfrrCapacityMarketExtra <: AncillaryServicesDatasetType end

struct mFRRCapacityMarketResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function mFRRCapacityMarketResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have the same length; got lengths: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::mFRRCapacityMarketResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::mFRRCapacityMarketResponseAPI) = length(r)

function Base.getindex(r::mFRRCapacityMarketResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct MfrrCapacityMarketExtraResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function MfrrCapacityMarketExtraResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have the same length; got lengths: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::MfrrCapacityMarketExtraResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::MfrrCapacityMarketExtraResponseAPI) = length(r)

function Base.getindex(r::MfrrCapacityMarketExtraResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── FCR / FFR ────────────────────────────────────────────────

struct FcrDK1 <: AncillaryServicesDatasetType end

struct FcrDK1ResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function FcrDK1ResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::FcrDK1ResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::FcrDK1ResponseAPI) = length(r)

function Base.getindex(r::FcrDK1ResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct FFRDK2 <: AncillaryServicesDatasetType end

struct FFRDK2ResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function FFRDK2ResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::FFRDK2ResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::FFRDK2ResponseAPI) = length(r)

function Base.getindex(r::FFRDK2ResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct FcrNdDK2 <: AncillaryServicesDatasetType end

"""
    FcrNdDK2ResponseAPI

Long-format response for the FcrNdDK2 dataset (FCR Nordic Design).
Multiple rows per hour: one per `ProductName` × `AuctionType` combination.
"""
struct FcrNdDK2ResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone  :: String
    unit          :: String
    product_names :: Vector{Union{String, Missing}}
    auction_types :: Vector{Union{String, Missing}}
    quantity      :: Dict{Symbol, Vector}
    start_date    :: DateTime
    end_date      :: DateTime
    resolution    :: Period

    function FcrNdDK2ResponseAPI(bidding_zone, unit, product_names, auction_types, quantity,
                                  start_date, end_date, resolution)
        n = length(product_names)
        length(auction_types) == n ||
            error("auction_types length ($(length(auction_types))) ≠ product_names length ($n)")
        lengths = unique(length(v) for v in values(quantity))
        (isempty(lengths) || (length(lengths) == 1 && first(lengths) == n)) ||
            error("quantity vector lengths do not match product_names length $n; got: $lengths")
        new(bidding_zone, unit, product_names, auction_types, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::FcrNdDK2ResponseAPI)    = length(r.product_names)
Base.lastindex(r::FcrNdDK2ResponseAPI) = length(r)

function Base.getindex(r::FcrNdDK2ResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    qty = NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
    return merge((ProductName=r.product_names[i], AuctionType=r.auction_types[i]), qty)
end

# ── FFR Demand / Inertia ────────────────────────────────────

struct FFRDemandDK2 <: AncillaryServicesDatasetType end

"""
    FFRDemandDK2ResponseAPI

Response type for the FFRDemandDK2 dataset (FFR-up demand forecasts, DK2).
No zone filter. Columns represent day-ahead demand horizons D+0 through D+7.

# Fields
- `quantity`: Dict with keys
    `:ffrupdemandd0`, `:ffrupdemandd1`, ..., `:ffrupdemandd7`.
- `resolution`: `Hour(1)`.
"""
struct FFRDemandDK2ResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function FFRDemandDK2ResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::FFRDemandDK2ResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::FFRDemandDK2ResponseAPI) = length(r)

function Base.getindex(r::FFRDemandDK2ResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct InertiaNordicSyncharea <: AncillaryServicesDatasetType end

"""
    InertiaNordicSynchareaResponseAPI

Response type for the InertiaNordicSyncharea dataset (hourly inertia, Nordic synchronous area).
No zone filter. Values in GW·s broken down by region.

# Fields
- `quantity`: Dict with keys
    `:InertiaNordicGWs`, `:InertiaDK2GWs`, `:InertiaNOGWs`, `:InertiaSEGWs`, `:InertiaFIGWs`.
- `resolution`: `Hour(1)`.
"""
struct InertiaNordicSynchareaResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function InertiaNordicSynchareaResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::InertiaNordicSynchareaResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::InertiaNordicSynchareaResponseAPI) = length(r)

function Base.getindex(r::InertiaNordicSynchareaResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── Imbalance / 15-min activation ───────────────────────────

struct ImbalancePrice <: AncillaryServicesDatasetType end

"""
    ImbalancePriceResponseAPI

Response type for the ImbalancePrice dataset (15-min imbalance settlement prices).

# Fields
- `quantity`: Dict with keys (EUR currency):
    `:SatisfiedDemand`, `:ImbalancePriceEUR`, `:SpotPriceEUR`, `:DominatingDirection`,
    `:aFRRUpMW`, `:aFRRDownMW`, `:aFRRVWAUpEUR`, `:aFRRVWADownEUR`,
    `:mFRRMarginalPriceUpEUR`, `:mFRRMarginalPriceDownEUR`
  (DKK currency swaps EUR price columns for DKK equivalents.)
- `resolution`: `Minute(15)`.
"""
struct ImbalancePriceResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function ImbalancePriceResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::ImbalancePriceResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::ImbalancePriceResponseAPI) = length(r)

function Base.getindex(r::ImbalancePriceResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct MfrrEnergyActivationMarket <: AncillaryServicesDatasetType end

"""
    MfrrEnergyActivationMarketResponseAPI

Response type for the MfrrEnergyActivationMarket dataset (mFRR 15-min activation volumes and prices).
Many columns are nullable when no activation or demand occurred in that interval.

# Fields
- `quantity`: Dict with keys:
    `:mFRRSAUpReqMW`, `:mFRRSAUpEUR`, `:mFRRSADownReqMW`, `:mFRRSADownEUR`,
    `:mFRRDAUpMW`, `:mFRRDAUpEUR`, `:mFRRDADownMW`, `:mFRRDADownEUR`,
    `:TotalmFRRUpMW`, `:TotalmFRRDownMW`,
    `:mFRROfferedUpMW`, `:mFRROfferedDownMW`,
    `:mFRRLocalUpMW`, `:mFRRLocalDownMW`,
    `:mFRRSpecialUpMW`, `:mFRRSpecialDownMW`
- `resolution`: `Minute(15)`.
"""
struct MfrrEnergyActivationMarketResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function MfrrEnergyActivationMarketResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::MfrrEnergyActivationMarketResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::MfrrEnergyActivationMarketResponseAPI) = length(r)

function Base.getindex(r::MfrrEnergyActivationMarketResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

# ── High-frequency aFRR (sub-second, rolling 3-month window) ──

struct AfrrEnergyActivation <: AncillaryServicesDatasetType end

struct AfrrEnergyActivationResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function AfrrEnergyActivationResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::AfrrEnergyActivationResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::AfrrEnergyActivationResponseAPI) = length(r)

function Base.getindex(r::AfrrEnergyActivationResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct AfrrLfcActivationLimits <: AncillaryServicesDatasetType end

struct AfrrLfcActivationLimitsResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function AfrrLfcActivationLimitsResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::AfrrLfcActivationLimitsResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::AfrrLfcActivationLimitsResponseAPI) = length(r)

function Base.getindex(r::AfrrLfcActivationLimitsResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct AfrrPicassoCorrections <: AncillaryServicesDatasetType end

struct AfrrPicassoCorrectionsResponseAPI <: AncillaryServicesResponseAPI
    bidding_zone :: String
    unit         :: String
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function AfrrPicassoCorrectionsResponseAPI(bidding_zone, unit, quantity, start_date, end_date, resolution)
        lengths = unique(length(v) for v in values(quantity))
        length(lengths) > 1 && error("All quantity vectors must have equal length; got: $lengths")
        new(bidding_zone, unit, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::AfrrPicassoCorrectionsResponseAPI)    = isempty(r.quantity) ? 0 : length(first(values(r.quantity)))
Base.lastindex(r::AfrrPicassoCorrectionsResponseAPI) = length(r)

function Base.getindex(r::AfrrPicassoCorrectionsResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    return NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
end

struct AfrrBorderATC <: AncillaryServicesDatasetType end

"""
    AfrrBorderATCResponseAPI

Long-format response for the AfrrBorderAvailableTransferCapacity dataset.
Multiple rows per timestamp: one per border × direction combination.

# Fields
- `directions`: Import/Export direction per row.
- `border_eics`: EIC code of the border.
- `border_names`: Human-readable border name (e.g. "DK2-DE").
- `sources`: Data source (e.g. "Picasso").
- `quantity`: Dict with key `:Limit` (available transfer capacity in MW).
"""
struct AfrrBorderATCResponseAPI <: AncillaryServicesResponseAPI
    unit         :: String
    directions   :: Vector{Union{String, Missing}}
    border_eics  :: Vector{Union{String, Missing}}
    border_names :: Vector{Union{String, Missing}}
    sources      :: Vector{Union{String, Missing}}
    quantity     :: Dict{Symbol, Vector}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period

    function AfrrBorderATCResponseAPI(unit, directions, border_eics, border_names, sources,
                                       quantity, start_date, end_date, resolution)
        n = length(directions)
        length(border_eics)  == n || error("border_eics length ≠ $n")
        length(border_names) == n || error("border_names length ≠ $n")
        length(sources)      == n || error("sources length ≠ $n")
        lengths = unique(length(v) for v in values(quantity))
        (isempty(lengths) || (length(lengths) == 1 && first(lengths) == n)) ||
            error("quantity lengths do not match row count $n; got: $lengths")
        new(unit, directions, border_eics, border_names, sources, quantity, start_date, end_date, resolution)
    end
end

Base.length(r::AfrrBorderATCResponseAPI)    = length(r.directions)
Base.lastindex(r::AfrrBorderATCResponseAPI) = length(r)

function Base.getindex(r::AfrrBorderATCResponseAPI, i::Int)
    @boundscheck 1 <= i <= length(r) || throw(BoundsError(r, i))
    qty = NamedTuple{Tuple(keys(r.quantity))}(v[i] for v in values(r.quantity))
    return merge((Direction=r.directions[i], BorderEIC=r.border_eics[i],
                  BorderName=r.border_names[i], Source=r.sources[i]), qty)
end

function Base.:*(a::AfrrBorderATCResponseAPI, b::AfrrBorderATCResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return AfrrBorderATCResponseAPI(
        a.unit,
        vcat(a.directions, b.directions),
        vcat(a.border_eics, b.border_eics),
        vcat(a.border_names, b.border_names),
        vcat(a.sources, b.sources),
        merged_qty,
        a.start_date, b.end_date, a.resolution,
    )
end

# FcrNdDK2ResponseAPI has extra fields — needs its own merge method
function Base.:*(a::FcrNdDK2ResponseAPI, b::FcrNdDK2ResponseAPI)
    merged_qty = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return FcrNdDK2ResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.product_names, b.product_names),
        vcat(a.auction_types, b.auction_types),
        merged_qty,
        a.start_date, b.end_date, a.resolution,
    )
end
