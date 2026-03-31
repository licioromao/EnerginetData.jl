# ============================================================
# Renewable Energy / Generation dataset tests
# ============================================================

# ──────────────────────────────────────────────────────────────
# GenerationProdTypeExchange — DK1, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, GenerationProdTypeExchange(); zone="DK1")
@assert isa(d, GenerationProdTypeExchangeResponseAPI) "GenerationProdTypeExchange: expected GenerationProdTypeExchangeResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "GenerationProdTypeExchange DK1: expected $(7*24) records, got $(length(d))"
@assert d.start_date <= d.end_date "GenerationProdTypeExchange: dates reversed"
@assert d.resolution == Hour(1) "GenerationProdTypeExchange: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "GenerationProdTypeExchange: d[1] should return NamedTuple, got $(typeof(r1))"
@assert hasproperty(r1, :Version) "GenerationProdTypeExchange: d[1] missing Version field"

expected_cols = Set([:GrossCon, :OffshoreWindPower, :OnshoreWindPower, :HydroPower, :SolarPower,
                     :SolarPowerSelfCon, :Biomass, :Biogas, :Waste, :FossilGas, :FossilOil,
                     :FossilHardCoal, :ExchangeGreatBelt, :ExchangeGermany, :ExchangeSweden,
                     :ExchangeNorway, :ExchangeNetherlands, :ExchangeGreatBritain, :CO2PerkWh])
@assert Set(keys(d.quantity)) == expected_cols "GenerationProdTypeExchange: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "GenerationProdTypeExchange: column $k has eltype $(eltype(v))"
end

# DK2 zone
d_dk2 = EnerginetData.get_data(startDate₊, endDate₊, GenerationProdTypeExchange(); zone="DK2")
@assert length(d_dk2) == 7 * 24 "GenerationProdTypeExchange DK2: expected $(7*24) records, got $(length(d_dk2))"

# ──────────────────────────────────────────────────────────────
# ProductionConsumptionSettlement — DK1, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, ProductionConsumptionSettlement(); zone="DK1")
@assert isa(d, ProductionConsumptionSettlementResponseAPI) "ProductionConsumptionSettlement: expected ProductionConsumptionSettlementResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 "ProductionConsumptionSettlement DK1: expected $(7*24) records, got $(length(d))"
@assert d.start_date <= d.end_date "ProductionConsumptionSettlement: dates reversed"
@assert d.resolution == Hour(1) "ProductionConsumptionSettlement: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "ProductionConsumptionSettlement: d[1] should return NamedTuple"

expected_cols = Set([:CentralPowerMWh, :LocalPowerMWh, :CommercialPowerMWh, :LocalPowerSelfConMWh,
                     :OffshoreWindLt100MW_MWh, :OffshoreWindGe100MW_MWh,
                     :OnshoreWindLt50kW_MWh, :OnshoreWindGe50kW_MWh,
                     :HydroPowerMWh, :SolarPowerLt10kW_MWh, :SolarPowerGe10Lt40kW_MWh,
                     :SolarPowerGe40kW_MWh, :SolarPowerSelfConMWh, :UnknownProdMWh,
                     :ExchangeNO_MWh, :ExchangeSE_MWh, :ExchangeGE_MWh, :ExchangeNL_MWh,
                     :ExchangeGB_MWh, :ExchangeGreatBelt_MWh, :GrossConsumptionMWh,
                     :GridLossTransmissionMWh, :GridLossInterconnectorsMWh,
                     :GridLossDistributionMWh, :PowerToHeatMWh])
@assert Set(keys(d.quantity)) == expected_cols "ProductionConsumptionSettlement: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "ProductionConsumptionSettlement: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# ProductionRegionHour — Region Nordjylland, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, ProductionRegionHour(); zone="Region Nordjylland")
@assert isa(d, ProductionRegionHourResponseAPI) "ProductionRegionHour: expected ProductionRegionHourResponseAPI, got $(typeof(d))"
@assert length(d) > 7 * 24 "ProductionRegionHour: expected more than $(7*24) records (multi-row per hour), got $(length(d))"
@assert d.start_date <= d.end_date "ProductionRegionHour: dates reversed"
@assert d.resolution == Hour(1) "ProductionRegionHour: expected Hour(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "ProductionRegionHour: d[1] should return NamedTuple"
@assert hasproperty(r1, :RegionName)      "ProductionRegionHour: d[1] missing RegionName field"
@assert hasproperty(r1, :ProductionType2) "ProductionRegionHour: d[1] missing ProductionType2 field"
@assert hasproperty(r1, :ProductionType3) "ProductionRegionHour: d[1] missing ProductionType3 field"
@assert hasproperty(r1, :Production_kWh) "ProductionRegionHour: d[1] missing Production_kWh field"

expected_cols = Set([:Production_kWh])
@assert Set(keys(d.quantity)) == expected_cols "ProductionRegionHour: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

# ──────────────────────────────────────────────────────────────
# Forecasts5Min — DK1, 7-day window (PT5M, 3 ForecastType rows each)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(startDate₊, endDate₊, Forecasts5Min(); zone="DK1")
@assert isa(d, Forecasts5MinResponseAPI) "Forecasts5Min: expected Forecasts5MinResponseAPI, got $(typeof(d))"
@assert length(d) == 7 * 24 * 12 * 3 "Forecasts5Min DK1: expected $(7*24*12*3) records (3 types × 5-min), got $(length(d))"
@assert d.start_date <= d.end_date "Forecasts5Min: dates reversed"
@assert d.resolution == Minute(5) "Forecasts5Min: expected Minute(5) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "Forecasts5Min: d[1] should return NamedTuple"
@assert hasproperty(r1, :ForecastType) "Forecasts5Min: d[1] missing ForecastType field"

expected_cols = Set([:ForecastDayAhead, :Forecast5Hour, :Forecast1Hour, :ForecastCurrent])
@assert Set(keys(d.quantity)) == expected_cols "Forecasts5Min: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "Forecasts5Min: column $k has eltype $(eltype(v))"
end

# ──────────────────────────────────────────────────────────────
# PowerSystemRightNow — no zone, 1-hour window (PT1M, rolling window)
# Use a short window to keep request fast.
# ──────────────────────────────────────────────────────────────

const _psrn_start = DateTime(2025, 11, 1, 12, 0)
const _psrn_end   = DateTime(2025, 11, 1, 13, 0)

d = EnerginetData.get_data(_psrn_start, _psrn_end, PowerSystemRightNow())
@assert isa(d, PowerSystemRightNowResponseAPI) "PowerSystemRightNow: expected PowerSystemRightNowResponseAPI, got $(typeof(d))"
@assert length(d) > 0 "PowerSystemRightNow: response is empty"
@assert d.start_date <= d.end_date "PowerSystemRightNow: dates reversed"
@assert d.resolution == Minute(1) "PowerSystemRightNow: expected Minute(1) resolution"

r1 = d[1]
@assert isa(r1, NamedTuple) "PowerSystemRightNow: d[1] should return NamedTuple"

expected_cols = Set([:CO2Emission, :ProductionGe100MW, :ProductionLt100MW, :SolarPower,
                     :OffshoreWindPower, :OnshoreWindPower, :Exchange_Sum,
                     :Exchange_DK1_DE, :Exchange_DK1_NL, :Exchange_DK1_GB,
                     :Exchange_DK1_NO, :Exchange_DK1_SE, :Exchange_DK1_DK2,
                     :Exchange_DK2_DE, :Exchange_DK2_SE, :Exchange_Bornholm_SE,
                     :aFRR_ActivatedDK1, :aFRR_ActivatedDK2,
                     :mFRR_ActivatedDK1, :mFRR_ActivatedDK2,
                     :ImbalanceDK1, :ImbalanceDK2])
@assert Set(keys(d.quantity)) == expected_cols "PowerSystemRightNow: unexpected columns: $(symdiff(Set(keys(d.quantity)), expected_cols))"

for (k, v) in d.quantity
    @assert eltype(v) == Union{Float64, Missing} "PowerSystemRightNow: column $k has eltype $(eltype(v))"
end
