# ============================================================
# System / real-time dataset tests (Phase 6)
# High row counts — keep date windows small.
# ============================================================

# ──────────────────────────────────────────────────────────────
# CO2Emis — DK1, 1-day window (PT5M → 12 records/hour)
# ──────────────────────────────────────────────────────────────

# const startDate_sys₊ = DateTime(2024, 1, 1, 0, 0)
# const endDate_sys₊   = DateTime(2024, 1, 2, 0, 0)   # 1 day only

# d = EnerginetData.get_data(startDate_sys₊, endDate_sys₊, CO2Emis(); zone="DK1")
# @assert isa(d, CO2EmisResponseAPI) "CO2Emis: expected CO2EmisResponseAPI, got $(typeof(d))"
# @assert length(d) == 24 * 12 "CO2Emis DK1: expected $(24*12) 5-min records, got $(length(d))"
# @assert d.start_date <= d.end_date "CO2Emis: dates reversed"
# @assert d.resolution == Minute(5) "CO2Emis: expected Minute(5) resolution"

# ──────────────────────────────────────────────────────────────
# CO2EmisProg — DK1, 1-day window (PT5M, forward-looking)
# ──────────────────────────────────────────────────────────────

# d = EnerginetData.get_data(startDate_sys₊, endDate_sys₊, CO2EmisProg(); zone="DK1")
# @assert isa(d, CO2EmisProgResponseAPI) "CO2EmisProg: expected CO2EmisProgResponseAPI, got $(typeof(d))"
# @assert length(d) == 24 * 12 "CO2EmisProg DK1: expected $(24*12) records, got $(length(d))"
# @assert d.start_date <= d.end_date "CO2EmisProg: dates reversed"

# ──────────────────────────────────────────────────────────────
# PowerSystemRightNow — no zone, 1-hour window (PT1M)
# WARNING: Very high row count. Keep window to 1 hour max.
# ──────────────────────────────────────────────────────────────

# const startDate_psrn₊ = DateTime(2024, 1, 1, 0, 0)
# const endDate_psrn₊   = DateTime(2024, 1, 1, 1, 0)   # 1 hour

# d = EnerginetData.get_data(startDate_psrn₊, endDate_psrn₊, PowerSystemRightNow())
# @assert isa(d, PowerSystemRightNowResponseAPI) "PowerSystemRightNow: wrong type"
# @assert length(d) == 60 "PowerSystemRightNow: expected 60 minute records, got $(length(d))"
# @assert d.start_date <= d.end_date "PowerSystemRightNow: dates reversed"
# @assert d.resolution == Minute(1) "PowerSystemRightNow: expected Minute(1) resolution"

# ──────────────────────────────────────────────────────────────
# InertiaNordicSyncharea — no zone, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

# d = EnerginetData.get_data(startDate₊, endDate₊, InertiaNordicSyncharea())
# @assert isa(d, InertiaNordicSynchareaResponseAPI) "InertiaNordicSyncharea: wrong type"
# @assert length(d) == 7 * 24 "InertiaNordicSyncharea: expected $(7*24) records, got $(length(d))"
# @assert d.start_date <= d.end_date "InertiaNordicSyncharea: dates reversed"
# expected_cols = Set([:Inertia_Nordic_GWs, Symbol("Inertia DK2, GWs"),
#                      :Inertia_NO_GWs, :Inertia_SE_GWs, :Inertia_FI_GWs])
# @assert Set(keys(d.quantity)) == expected_cols "InertiaNordicSyncharea: unexpected columns"
