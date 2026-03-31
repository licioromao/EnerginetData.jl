# ============================================================
# Ancillary Services dataset tests
# ============================================================

# ──────────────────────────────────────────────────────────────
# AFRRCapacityMarket — DK1, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, AFRRCapacityMarket(); zone="DK1")

@assert isa(d, AFRRCapacityMarketResponseAPI) "AFRRCapacityMarket: expected AFRRCapacityMarketResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "AFRRCapacityMarket DK1: response is empty"
@assert d.start_date <= d.end_date "AFRRCapacityMarket DK1: start_date ($(d.start_date)) is after end_date ($(d.end_date))"
@assert length(d) == 7 * 24 "AFRRCapacityMarket DK1: expected $(7*24) hourly records, got $(length(d))"

# Indexing
r1 = d[1]
@assert isa(r1, NamedTuple) "AFRRCapacityMarket: d[1] should return a NamedTuple, got $(typeof(r1))"
@assert isequal(d[end], d[length(d)]) "AFRRCapacityMarket: d[end] != d[length(d)]"

# Bounds error
try
    d[0]
    @assert false "AFRRCapacityMarket: d[0] should throw BoundsError"
catch e
    @assert isa(e, BoundsError) "AFRRCapacityMarket: d[0] threw $(typeof(e)) instead of BoundsError"
end
try
    d[length(d) + 1]
    @assert false "AFRRCapacityMarket: d[length+1] should throw BoundsError"
catch e
    @assert isa(e, BoundsError) "AFRRCapacityMarket: d[length+1] threw $(typeof(e)) instead of BoundsError"
end

# All expected columns present
expected_cols = Set([:UpPriceEUR, :DownPriceEUR,
                     :UpDemandMW, :UpProcuredMW, :DownDemandMW, :DownProcuredMW])
@assert Set(keys(d.quantity)) == expected_cols "AFRRCapacityMarket: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

# Value types
for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "AFRRCapacityMarket: column $k has eltype $(eltype(v)), expected Union{Float64,Missing}"
end

# Resolution
@assert d.resolution == Hour(1) "AFRRCapacityMarket: expected resolution Hour(1), got $(d.resolution)"

# ──────────────────────────────────────────────────────────────
# AFRRCapacityMarket — DK2
# ──────────────────────────────────────────────────────────────

d_dk2 = EnerginetData.get_data(startDate₊, endDate₊, AFRRCapacityMarket(); zone="DK2")
@assert length(d_dk2) == 7 * 24 "AFRRCapacityMarket DK2: expected $(7*24) records, got $(length(d_dk2))"
@assert d_dk2.start_date <= d_dk2.end_date "AFRRCapacityMarket DK2: dates reversed"

# ──────────────────────────────────────────────────────────────
# AFRRCapacityMarket — Nordic zone (SE3)
# ──────────────────────────────────────────────────────────────

d_se = EnerginetData.get_data(startDate₊, endDate₊, AFRRCapacityMarket(); zone="SE3")
@assert length(d_se) > 0 "AFRRCapacityMarket SE3: response is empty"
@assert d_se.start_date <= d_se.end_date "AFRRCapacityMarket SE3: dates reversed"

# ──────────────────────────────────────────────────────────────
# AFRRCapacityMarket — long range (triggers Month(6) chunking)
# ──────────────────────────────────────────────────────────────

d_long = EnerginetData.get_data(DateTime(2024,10,1), DateTime(2025,4,1), AFRRCapacityMarket(); zone="DK1")
@assert d_long.start_date <= d_long.end_date "AFRRCapacityMarket chunked: start_date after end_date"
@assert length(d_long) > 0 "AFRRCapacityMarket chunked: empty result over multi-month range"

# ──────────────────────────────────────────────────────────────
# FFRDemandDK2 — no zone filter, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, FFRDemandDK2())
@assert isa(d, FFRDemandDK2ResponseAPI) "FFRDemandDK2: expected FFRDemandDK2ResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "FFRDemandDK2: expected $(7*24) hourly records, got $(length(d))"
@assert d.start_date <= d.end_date "FFRDemandDK2: dates reversed"
@assert d.resolution == Hour(1) "FFRDemandDK2: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "FFRDemandDK2: d[1] should return NamedTuple, got $(typeof(r1))"

expected_cols = Set([:ffrupdemandd0, :ffrupdemandd1, :ffrupdemandd2, :ffrupdemandd3,
                     :ffrupdemandd4, :ffrupdemandd5, :ffrupdemandd6, :ffrupdemandd7])
@assert Set(keys(d.quantity)) == expected_cols "FFRDemandDK2: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "FFRDemandDK2: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# InertiaNordicSyncharea — no zone filter, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, InertiaNordicSyncharea())
@assert isa(d, InertiaNordicSynchareaResponseAPI) "InertiaNordicSyncharea: expected InertiaNordicSynchareaResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "InertiaNordicSyncharea: expected $(7*24) hourly records, got $(length(d))"
@assert d.start_date <= d.end_date "InertiaNordicSyncharea: dates reversed"
@assert d.resolution == Hour(1) "InertiaNordicSyncharea: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "InertiaNordicSyncharea: d[1] should return NamedTuple, got $(typeof(r1))"

expected_cols = Set([:InertiaNordicGWs, :InertiaDK2GWs, :InertiaNOGWs, :InertiaSEGWs, :InertiaFIGWs])
@assert Set(keys(d.quantity)) == expected_cols "InertiaNordicSyncharea: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "InertiaNordicSyncharea: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# mFRRCapacityMarket — DK1, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, mFRRCapacityMarket(); zone="DK1")
@assert isa(d, mFRRCapacityMarketResponseAPI) "mFRRCapacityMarket: expected mFRRCapacityMarketResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "mFRRCapacityMarket DK1: expected $(7*24) records, got $(length(d))"
@assert d.start_date <= d.end_date "mFRRCapacityMarket DK1: dates reversed"
r1 = d[1]
@assert isa(r1, NamedTuple) "mFRRCapacityMarket: d[1] should return NamedTuple, got $(typeof(r1))"
for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "mFRRCapacityMarket: column $k has eltype $(eltype(v))"
end
@assert d.resolution == Hour(1) "mFRRCapacityMarket: expected Hour(1) resolution"

# DK2 zone
d_dk2_mfrr = EnerginetData.get_data(startDate₊, endDate₊, mFRRCapacityMarket(); zone="DK2")
@assert length(d_dk2_mfrr) == 7 * 24 "mFRRCapacityMarket DK2: expected $(7*24) records, got $(length(d_dk2_mfrr))"

# ──────────────────────────────────────────────────────────────
# MfrrCapacityMarketExtra — DK1
# Note: may return empty if no extra auctions occurred in the test window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, MfrrCapacityMarketExtra(); zone="DK1")
@assert isa(d, MfrrCapacityMarketExtraResponseAPI) "MfrrCapacityMarketExtra: expected MfrrCapacityMarketExtraResponseAPI, got $(typeof(d))"
@assert d.start_date <= d.end_date "MfrrCapacityMarketExtra: dates reversed"
# length may be 0 if no extra auctions in this window — that is valid
if length(d) > 0
    r1 = d[1]
    @assert isa(r1, NamedTuple) "MfrrCapacityMarketExtra: d[1] should return NamedTuple"
    for (k, v) in d.quantity
        @assert eltype(v) == Union{Float64, Missing} "MfrrCapacityMarketExtra: column $k has eltype $(eltype(v))"
    end
end
