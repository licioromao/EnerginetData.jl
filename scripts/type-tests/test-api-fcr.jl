# ============================================================
# FCR / FFR dataset tests
# ============================================================

# ──────────────────────────────────────────────────────────────
# FcrDK1 — no zone filter, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, FcrDK1())
@assert isa(d, FcrDK1ResponseAPI) "FcrDK1: expected FcrDK1ResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "FcrDK1: expected $(7*24) hourly records, got $(length(d))"
@assert d.start_date <= d.end_date "FcrDK1: dates reversed"
@assert d.bidding_zone == "DK1" "FcrDK1: expected bidding_zone=DK1, got $(d.bidding_zone)"
@assert d.resolution == Hour(1) "FcrDK1: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "FcrDK1: d[1] should return NamedTuple, got $(typeof(r1))"
@assert isequal(d[end], d[length(d)]) "FcrDK1: d[end] != d[length(d)]"

expected_cols = Set([:FCRdomestic_MW, :FCRabroad_MW, :FCRcross_EUR, :FCRdk_EUR])
@assert Set(keys(d.quantity)) == expected_cols "FcrDK1 EUR: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "FcrDK1: column $k has eltype $(eltype(v))"
end

# DKK currency
d_dkk = EnerginetData.get_data(startDate₊, endDate₊, FcrDK1(); currency=:DKK)
expected_cols_dkk = Set([:FCRdomestic_MW, :FCRabroad_MW, :FCRcross_DKK, :FCRdk_DKK])
@assert Set(keys(d_dkk.quantity)) == expected_cols_dkk "FcrDK1 DKK: unexpected columns: $(symdiff(Set(keys(d_dkk.quantity)), expected_cols_dkk))"

# ──────────────────────────────────────────────────────────────
# FFRDK2 — no zone filter, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, FFRDK2())
@assert isa(d, FFRDK2ResponseAPI) "FFRDK2: expected FFRDK2ResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "FFRDK2: expected $(7*24) records, got $(length(d))"
@assert d.start_date <= d.end_date "FFRDK2: dates reversed"
@assert d.bidding_zone == "DK2" "FFRDK2: expected bidding_zone=DK2, got $(d.bidding_zone)"

r1 = d[1]
@assert isa(r1, NamedTuple) "FFRDK2: d[1] should return NamedTuple, got $(typeof(r1))"

expected_cols = Set([:FFR_DemandMW, :FFR_PurchasedMW, :FFR_PriceEUR])
@assert Set(keys(d.quantity)) == expected_cols "FFRDK2 EUR: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "FFRDK2: column $k has eltype $(eltype(v))"
end

# DKK currency
d_dkk = EnerginetData.get_data(startDate₊, endDate₊, FFRDK2(); currency=:DKK)
expected_cols_dkk = Set([:FFR_DemandMW, :FFR_PurchasedMW, :FFR_PriceDKK])
@assert Set(keys(d_dkk.quantity)) == expected_cols_dkk "FFRDK2 DKK: unexpected columns: $(symdiff(Set(keys(d_dkk.quantity)), expected_cols_dkk))"

# ──────────────────────────────────────────────────────────────
# FcrNdDK2 — zone="DK2", long-format (ProductName × AuctionType)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, FcrNdDK2(); zone="DK2")
@assert isa(d, FcrNdDK2ResponseAPI) "FcrNdDK2: expected FcrNdDK2ResponseAPI, got $(typeof(d))"
@assert length(d) > 7 * 24 "FcrNdDK2: expected more than $(7*24) records (multi-row per hour), got $(length(d))"
@assert d.start_date <= d.end_date "FcrNdDK2: dates reversed"

r1 = d[1]
@assert isa(r1, NamedTuple) "FcrNdDK2: d[1] should return NamedTuple, got $(typeof(r1))"
@assert hasproperty(r1, :ProductName) "FcrNdDK2: d[1] missing ProductName field"
@assert hasproperty(r1, :AuctionType) "FcrNdDK2: d[1] missing AuctionType field"

expected_num_cols = Set([:PurchasedVolumeLocal, :PurchasedVolumeTotal, :PriceTotalEUR])
@assert Set(keys(d.quantity)) == expected_num_cols "FcrNdDK2: unexpected numeric columns: $(symdiff(Set(keys(d.quantity)), expected_num_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "FcrNdDK2: column $k has eltype $(eltype(v))"
end
