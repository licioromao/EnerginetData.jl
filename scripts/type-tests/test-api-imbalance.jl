# ============================================================
# Imbalance / 15-min activation dataset tests
# ============================================================

# These datasets are only available from ~2025, so use a separate date window.
const _imbalance_start = DateTime(2025, 11, 1, 0, 0)
const _imbalance_end   = DateTime(2025, 11, 8, 0, 0)

# ──────────────────────────────────────────────────────────────
# ImbalancePrice — DK1, 7-day window (PT15M → 4 records/hour)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_imbalance_start, _imbalance_end, ImbalancePrice(); zone="DK1")
@assert isa(d, ImbalancePriceResponseAPI) "ImbalancePrice: expected ImbalancePriceResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 * 4 "ImbalancePrice DK1: expected $(7*24*4) 15-min records, got $(length(d))"
@assert d.start_date <= d.end_date "ImbalancePrice DK1: dates reversed"
@assert d.resolution == Minute(15) "ImbalancePrice: expected Minute(15) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "ImbalancePrice: d[1] should return NamedTuple, got $(typeof(r1))"
@assert isequal(d[end], d[length(d)]) "ImbalancePrice: d[end] != d[length(d)]"

# EUR currency (default)
expected_cols_eur = Set([:SatisfiedDemand, :SpotPriceEUR, :DominatingDirection,
                         :aFRRUpMW, :aFRRDownMW,
                         :ImbalancePriceEUR, :aFRRVWAUpEUR, :aFRRVWADownEUR,
                         :mFRRMarginalPriceUpEUR, :mFRRMarginalPriceDownEUR])
@assert Set(keys(d.quantity)) == expected_cols_eur "ImbalancePrice EUR: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols_eur))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "ImbalancePrice: column $k has eltype $(eltype(v))"
end

# DKK currency
d_dkk = EnerginetData.get_data(_imbalance_start, _imbalance_end, ImbalancePrice(); zone="DK1", currency=:DKK)
expected_cols_dkk = Set([:SatisfiedDemand, :SpotPriceEUR, :DominatingDirection,
                          :aFRRUpMW, :aFRRDownMW,
                          :ImbalancePriceDKK, :aFRRVWAUpDKK, :aFRRVWADownDKK,
                          :mFRRMarginalPriceUpDKK, :mFRRMarginalPriceDownDKK])
@assert Set(keys(d_dkk.quantity)) == expected_cols_dkk "ImbalancePrice DKK: unexpected columns: $(symdiff(Set(keys(d_dkk.quantity)), expected_cols_dkk))"

# DK2 zone
d_dk2 = EnerginetData.get_data(_imbalance_start, _imbalance_end, ImbalancePrice(); zone="DK2")
@assert length(d_dk2) == 7 * 24 * 4 "ImbalancePrice DK2: expected $(7*24*4) records, got $(length(d_dk2))"

# ──────────────────────────────────────────────────────────────
# MfrrEnergyActivationMarket — DK1, 7-day window (PT15M)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_imbalance_start, _imbalance_end, MfrrEnergyActivationMarket(); zone="DK1")
@assert isa(d, MfrrEnergyActivationMarketResponseAPI) "MfrrEnergyActivationMarket: expected MfrrEnergyActivationMarketResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 * 4 "MfrrEnergyActivationMarket DK1: expected $(7*24*4) records, got $(length(d))"
@assert d.start_date <= d.end_date "MfrrEnergyActivationMarket: dates reversed"
@assert d.resolution == Minute(15) "MfrrEnergyActivationMarket: expected Minute(15) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "MfrrEnergyActivationMarket: d[1] should return NamedTuple"

expected_cols = Set([:mFRRSAUpReqMW, :mFRRSAUpEUR, :mFRRSADownReqMW, :mFRRSADownEUR,
                     :mFRRDAUpMW, :mFRRDAUpEUR, :mFRRDADownMW, :mFRRDADownEUR,
                     :TotalmFRRUpMW, :TotalmFRRDownMW,
                     :mFRROfferedUpMW, :mFRROfferedDownMW,
                     :mFRRLocalUpMW, :mFRRLocalDownMW,
                     :mFRRSpecialUpMW, :mFRRSpecialDownMW])
@assert Set(keys(d.quantity)) == expected_cols "MfrrEnergyActivationMarket: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "MfrrEnergyActivationMarket: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# CountertradeIntraday — no zone, 7-day window
# Note: values may all be zero in quiet periods — that is valid
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_imbalance_start, _imbalance_end, CountertradeIntraday())
@assert isa(d, CountertradeIntradayResponseAPI) "CountertradeIntraday: expected CountertradeIntradayResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "CountertradeIntraday: empty result over 7-day window"
@assert d.start_date <= d.end_date "CountertradeIntraday: dates reversed"
@assert d.resolution == Minute(15) "CountertradeIntraday: expected Minute(15) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "CountertradeIntraday: d[1] should return NamedTuple"
@assert hasproperty(r1, :Version) "CountertradeIntraday: d[1] missing Version field"
@assert hasproperty(r1, :PublicationDate) "CountertradeIntraday: d[1] missing PublicationDate field"

expected_cols = Set([:VolumeUpMW, :VolumeDownMW])
@assert Set(keys(d.quantity)) == expected_cols "CountertradeIntraday: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"
