# ============================================================
# Gas dataset tests
# ============================================================

const _gas_start = DateTime(2024, 1, 1, 0, 0)
const _gas_end   = DateTime(2024, 1, 8, 0, 0)

# ──────────────────────────────────────────────────────────────
# EntryExitGasquality — hourly, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, EntryExitGasquality())
@assert isa(d, EntryExitGasqualityResponseAPI) "EntryExitGasquality: wrong type $(typeof(d))"
@assert length(d) > 0 "EntryExitGasquality: empty"
@assert d.resolution == Hour(1) "EntryExitGasquality: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "EntryExitGasquality: d[1] should return NamedTuple"
@assert hasproperty(r1, :entry_exit_point)      "EntryExitGasquality: missing entry_exit_point"
@assert hasproperty(r1, :GrossCalorificValueMJ)  "EntryExitGasquality: missing GrossCalorificValueMJ"

# ──────────────────────────────────────────────────────────────
# GasComposition — hourly, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, GasComposition())
@assert isa(d, GasCompositionResponseAPI) "GasComposition: wrong type $(typeof(d))"
@assert length(d) > 0 "GasComposition: empty"
@assert d.resolution == Hour(1) "GasComposition: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "GasComposition: d[1] should return NamedTuple"
@assert hasproperty(r1, :Methane)       "GasComposition: missing Methane"
@assert hasproperty(r1, :CarbonDioxide) "GasComposition: missing CarbonDioxide"

# ──────────────────────────────────────────────────────────────
# GasCapacityUsage — daily (GasDay), 7-day window, multiple rows/day
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, GasCapacityUsage())
@assert isa(d, GasCapacityUsageResponseAPI) "GasCapacityUsage: wrong type $(typeof(d))"
@assert length(d) > 0 "GasCapacityUsage: empty"
@assert d.resolution == Day(1) "GasCapacityUsage: expected Day(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "GasCapacityUsage: d[1] should return NamedTuple"
@assert hasproperty(r1, :description)   "GasCapacityUsage: missing description"
@assert hasproperty(r1, :direction)     "GasCapacityUsage: missing direction"
@assert hasproperty(r1, :eic_code)      "GasCapacityUsage: missing eic_code"
@assert hasproperty(r1, :CapacityFirm)  "GasCapacityUsage: missing CapacityFirm"

# ──────────────────────────────────────────────────────────────
# GasSystemCommercialBalance — daily (GasDay), 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, GasSystemCommercialBalance())
@assert isa(d, GasSystemCommercialBalanceResponseAPI) "GasSystemCommercialBalance: wrong type"
@assert length(d) > 0 "GasSystemCommercialBalance: empty"
@assert d.resolution == Day(1) "GasSystemCommercialBalance: expected Day(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "GasSystemCommercialBalance: d[1] should return NamedTuple"
@assert hasproperty(r1, :balance_type) "GasSystemCommercialBalance: missing balance_type"
@assert hasproperty(r1, :Balance)      "GasSystemCommercialBalance: missing Balance"

# ──────────────────────────────────────────────────────────────
# GasDailyBalancingPrice — daily (GasDay), 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, GasDailyBalancingPrice())
@assert isa(d, GasDailyBalancingPriceResponseAPI) "GasDailyBalancingPrice: wrong type"
@assert length(d) > 0 "GasDailyBalancingPrice: empty"
@assert d.resolution == Day(1) "GasDailyBalancingPrice: expected Day(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "GasDailyBalancingPrice: d[1] should return NamedTuple"
@assert hasproperty(r1, :EEXSpotIndexEUR_MWh) "GasDailyBalancingPrice: missing EEXSpotIndexEUR_MWh"
@assert hasproperty(r1, :SalesPriceDKK_kWh)   "GasDailyBalancingPrice: missing SalesPriceDKK_kWh"

# ──────────────────────────────────────────────────────────────
# StorageCapacity — daily (GasDay), 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, StorageCapacity())
@assert isa(d, StorageCapacityResponseAPI) "StorageCapacity: wrong type"
@assert length(d) > 0 "StorageCapacity: empty"
@assert d.resolution == Day(1) "StorageCapacity: expected Day(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "StorageCapacity: d[1] should return NamedTuple"
@assert hasproperty(r1, :CapacityVolumeTechnical)    "StorageCapacity: missing CapacityVolumeTechnical"
@assert hasproperty(r1, :CapacityInjectionAvailable) "StorageCapacity: missing CapacityInjectionAvailable"

# ──────────────────────────────────────────────────────────────
# StorageNomination — hourly, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, StorageNomination())
@assert isa(d, StorageNominationResponseAPI) "StorageNomination: wrong type"
@assert length(d) > 0 "StorageNomination: empty"
@assert d.resolution == Hour(1) "StorageNomination: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "StorageNomination: d[1] should return NamedTuple"
@assert hasproperty(r1, :NominationInjectionFirm)  "StorageNomination: missing NominationInjectionFirm"
@assert hasproperty(r1, :NominationWithdrawalFirm) "StorageNomination: missing NominationWithdrawalFirm"

# ──────────────────────────────────────────────────────────────
# StorageAvailablePct — daily (GasDay), 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_gas_start, _gas_end, StorageAvailablePct())
@assert isa(d, StorageAvailablePctResponseAPI) "StorageAvailablePct: wrong type"
@assert length(d) > 0 "StorageAvailablePct: empty"
@assert d.resolution == Day(1) "StorageAvailablePct: expected Day(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "StorageAvailablePct: d[1] should return NamedTuple"
@assert hasproperty(r1, :CapProcInjExpected) "StorageAvailablePct: missing CapProcInjExpected"
@assert hasproperty(r1, :CapProcWitActual)   "StorageAvailablePct: missing CapProcWitActual"
