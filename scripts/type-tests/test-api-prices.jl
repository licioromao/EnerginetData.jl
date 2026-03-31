# ============================================================
# Electricity market dataset tests
# ============================================================

# DayAheadPrices data only available from 2025-10-01
const _em_start = DateTime(2025, 11, 1, 0, 0)
const _em_end   = DateTime(2025, 11, 8, 0, 0)

# ──────────────────────────────────────────────────────────────
# DayAheadPrices — DK1, 7-day window (PT15M → 4 records/hour)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_em_start, _em_end, DayAheadPrices(); zone="DK1")
@assert isa(d, DayAheadPricesResponseAPI) "DayAheadPrices: expected DayAheadPricesResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 * 4 "DayAheadPrices DK1: expected $(7*24*4) 15-min records, got $(length(d))"
@assert d.start_date <= d.end_date "DayAheadPrices: dates reversed"
@assert d.resolution == Minute(15) "DayAheadPrices: expected Minute(15) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "DayAheadPrices: d[1] should return NamedTuple, got $(typeof(r1))"
@assert isequal(d[end], d[length(d)]) "DayAheadPrices: d[end] != d[length(d)]"

expected_cols = Set([:DayAheadPriceEUR])
@assert Set(keys(d.quantity)) == expected_cols "DayAheadPrices EUR: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "DayAheadPrices: column $k has eltype $(eltype(v))"
end

# DKK currency
d_dkk = EnerginetData.get_data(_em_start, _em_end, DayAheadPrices(); zone="DK1", currency=:DKK)
expected_cols_dkk = Set([:DayAheadPriceDKK])
@assert Set(keys(d_dkk.quantity)) == expected_cols_dkk "DayAheadPrices DKK: unexpected columns: $(symdiff(Set(keys(d_dkk.quantity)), expected_cols_dkk))"

# DK2 zone
d_dk2 = EnerginetData.get_data(_em_start, _em_end, DayAheadPrices(); zone="DK2")
@assert length(d_dk2) == 7 * 24 * 4 "DayAheadPrices DK2: expected $(7*24*4) records, got $(length(d_dk2))"

# ──────────────────────────────────────────────────────────────
# ForeignExchange — DK1, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, ForeignExchange(); zone="DK1")
@assert isa(d, ForeignExchangeResponseAPI) "ForeignExchange: expected ForeignExchangeResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "ForeignExchange DK1: expected $(7*24) hourly records, got $(length(d))"
@assert d.start_date <= d.end_date "ForeignExchange: dates reversed"
@assert d.resolution == Hour(1) "ForeignExchange: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "ForeignExchange: d[1] should return NamedTuple, got $(typeof(r1))"

expected_cols = Set([:ExchangeImportSE_MWh, :ExchangeExportSE_MWh,
                     :ExchangeImportGE_MWh, :ExchangeExportGE_MWh,
                     :ExchangeImportNL_MWh, :ExchangeExportNL_MWh,
                     :ExchangeImportNO_MWh, :ExchangeExportNO_MWh,
                     :ExchangeImportGB_MWh, :ExchangeExportGB_MWh])
@assert Set(keys(d.quantity)) == expected_cols "ForeignExchange: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "ForeignExchange: column $k has eltype $(eltype(v))"
end

# DK2 zone
d_dk2 = EnerginetData.get_data(startDate₊, endDate₊, ForeignExchange(); zone="DK2")
@assert length(d_dk2) == 7 * 24 "ForeignExchange DK2: expected $(7*24) records, got $(length(d_dk2))"

# ──────────────────────────────────────────────────────────────
# ElectricityProdex5Min — DK1, 7-day window (PT5M → 12 records/hour)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, ElectricityProdex5Min(); zone="DK1")
@assert isa(d, ElectricityProdex5MinResponseAPI) "ElectricityProdex5Min: expected ElectricityProdex5MinResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 * 12 "ElectricityProdex5Min DK1: expected $(7*24*12) 5-min records, got $(length(d))"
@assert d.start_date <= d.end_date "ElectricityProdex5Min: dates reversed"
@assert d.resolution == Minute(5) "ElectricityProdex5Min: expected Minute(5) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "ElectricityProdex5Min: d[1] should return NamedTuple, got $(typeof(r1))"

expected_cols = Set([:ProductionLt100MW, :ProductionGe100MW,
                     :OffshoreWindPower, :OnshoreWindPower, :SolarPower,
                     :ExchangeGreatBelt, :ExchangeGermany, :ExchangeNetherlands,
                     :ExchangeGreatBritain, :ExchangeNorway, :ExchangeSweden, :BornholmSE4])
@assert Set(keys(d.quantity)) == expected_cols "ElectricityProdex5Min: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "ElectricityProdex5Min: column $k has eltype $(eltype(v))"
end

# DK2 zone
d_dk2 = EnerginetData.get_data(startDate₊, endDate₊, ElectricityProdex5Min(); zone="DK2")
@assert length(d_dk2) == 7 * 24 * 12 "ElectricityProdex5Min DK2: expected $(7*24*12) records, got $(length(d_dk2))"
