# ============================================================
# High-frequency aFRR dataset tests (sub-second, rolling 3-month window)
# Use a short 1-hour window to keep record counts manageable.
# ============================================================

const _hf_start = DateTime(2026, 3, 30, 12, 0)
const _hf_end   = DateTime(2026, 3, 30, 13, 0)

# ──────────────────────────────────────────────────────────────
# AfrrEnergyActivation — DK1, 1-hour window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_hf_start, _hf_end, AfrrEnergyActivation(); zone="DK1")
@assert isa(d, AfrrEnergyActivationResponseAPI) "AfrrEnergyActivation: expected AfrrEnergyActivationResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "AfrrEnergyActivation DK1: response is empty"
@assert d.start_date <= d.end_date "AfrrEnergyActivation: start_date after end_date"

r1 = d[1]
@assert isa(r1, NamedTuple) "AfrrEnergyActivation: d[1] should return NamedTuple, got $(typeof(r1))"

expected_cols = Set([:aFRR_Activated, :aFRR_ActivatedEUR])
@assert Set(keys(d.quantity)) == expected_cols "AfrrEnergyActivation: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "AfrrEnergyActivation: column $k has eltype $(eltype(v))"
end

# Bounds errors
try
    d[0]
    @assert false "AfrrEnergyActivation: d[0] should throw BoundsError"
catch e
    @assert isa(e, BoundsError) "AfrrEnergyActivation: d[0] threw $(typeof(e)) instead of BoundsError"
end

# DK2 zone
d_dk2 = EnerginetData.get_data(_hf_start, _hf_end, AfrrEnergyActivation(); zone="DK2")
@assert length(d_dk2) > 0 "AfrrEnergyActivation DK2: response is empty"

# ──────────────────────────────────────────────────────────────
# AfrrLfcActivationLimits — DK1, 1-hour window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_hf_start, _hf_end, AfrrLfcActivationLimits(); zone="DK1")
@assert isa(d, AfrrLfcActivationLimitsResponseAPI) "AfrrLfcActivationLimits: expected AfrrLfcActivationLimitsResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "AfrrLfcActivationLimits DK1: response is empty"
@assert d.start_date <= d.end_date "AfrrLfcActivationLimits: start_date after end_date"

r1 = d[1]
@assert isa(r1, NamedTuple) "AfrrLfcActivationLimits: d[1] should return NamedTuple"

expected_cols = Set([:LimitUp, :LimitDown])
@assert Set(keys(d.quantity)) == expected_cols "AfrrLfcActivationLimits: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "AfrrLfcActivationLimits: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# AfrrPicassoCorrections — DK1, 1-hour window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_hf_start, _hf_end, AfrrPicassoCorrections(); zone="DK1")
@assert isa(d, AfrrPicassoCorrectionsResponseAPI) "AfrrPicassoCorrections: expected AfrrPicassoCorrectionsResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "AfrrPicassoCorrections DK1: response is empty"
@assert d.start_date <= d.end_date "AfrrPicassoCorrections: start_date after end_date"

r1 = d[1]
@assert isa(r1, NamedTuple) "AfrrPicassoCorrections: d[1] should return NamedTuple"

expected_cols = Set([:Correction, :PriceUpEUR, :PriceDownEUR])
@assert Set(keys(d.quantity)) == expected_cols "AfrrPicassoCorrections: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "AfrrPicassoCorrections: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# AfrrBorderATC — no zone filter, 1-hour window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_hf_start, _hf_end, AfrrBorderATC())
@assert isa(d, AfrrBorderATCResponseAPI) "AfrrBorderATC: expected AfrrBorderATCResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "AfrrBorderATC: response is empty"
@assert d.start_date <= d.end_date "AfrrBorderATC: start_date after end_date"

r1 = d[1]
@assert isa(r1, NamedTuple) "AfrrBorderATC: d[1] should return NamedTuple"
@assert hasproperty(r1, :Direction)  "AfrrBorderATC: d[1] missing Direction field"
@assert hasproperty(r1, :BorderEIC)  "AfrrBorderATC: d[1] missing BorderEIC field"
@assert hasproperty(r1, :BorderName) "AfrrBorderATC: d[1] missing BorderName field"
@assert hasproperty(r1, :Source)     "AfrrBorderATC: d[1] missing Source field"
@assert hasproperty(r1, :Limit)      "AfrrBorderATC: d[1] missing Limit field"

expected_cols = Set([:Limit])
@assert Set(keys(d.quantity)) == expected_cols "AfrrBorderATC: unexpected quantity columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"
