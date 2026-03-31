# ============================================================
# Electricity Consumption dataset tests
# ============================================================

const _con_start = DateTime(2024, 11, 1, 0, 0)
const _con_end   = DateTime(2024, 11, 8, 0, 0)

# ──────────────────────────────────────────────────────────────
# ConsumptionGridAreaHour — DK1, 7-day window (PT1H, multi-row per hour)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_con_start, _con_end, ConsumptionGridAreaHour(); zone="DK1")
@assert isa(d, ConsumptionGridAreaHourResponseAPI) "ConsumptionGridAreaHour: wrong type $(typeof(d))"
@assert length(d) > 7 * 24 "ConsumptionGridAreaHour: expected multiple grid areas per hour"
@assert d.start_date <= d.end_date "ConsumptionGridAreaHour: dates reversed"
@assert d.resolution == Hour(1) "ConsumptionGridAreaHour: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConsumptionGridAreaHour: d[1] should return NamedTuple"
@assert hasproperty(r1, :grid_area)      "ConsumptionGridAreaHour: d[1] missing grid_area"
@assert hasproperty(r1, :company_name)   "ConsumptionGridAreaHour: d[1] missing company_name"
@assert hasproperty(r1, :ConsumptionkWh) "ConsumptionGridAreaHour: d[1] missing ConsumptionkWh"
@assert Set(keys(d.quantity)) == Set([:ConsumptionkWh]) "ConsumptionGridAreaHour: unexpected columns"

# ──────────────────────────────────────────────────────────────
# ConsumptionConsumerCategoryHour — Region Hovedstaden, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_con_start, _con_end, ConsumptionConsumerCategoryHour(); zone="Region Hovedstaden")
@assert isa(d, ConsumptionConsumerCategoryHourResponseAPI) "ConsumptionConsumerCategoryHour: wrong type"
@assert length(d) > 7 * 24 "ConsumptionConsumerCategoryHour: expected multiple categories per hour"
@assert d.start_date <= d.end_date "ConsumptionConsumerCategoryHour: dates reversed"
@assert d.resolution == Hour(1) "ConsumptionConsumerCategoryHour: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConsumptionConsumerCategoryHour: d[1] should return NamedTuple"
@assert hasproperty(r1, :region_name)    "ConsumptionConsumerCategoryHour: missing region_name"
@assert hasproperty(r1, :consumer_cat3)  "ConsumptionConsumerCategoryHour: missing consumer_cat3"
@assert hasproperty(r1, :ConsumptionkWh) "ConsumptionConsumerCategoryHour: missing ConsumptionkWh"

# ──────────────────────────────────────────────────────────────
# ConsumptionConsumerCategoryMonth — Region Hovedstaden, 6-month window
# ──────────────────────────────────────────────────────────────

const _con_month_start = DateTime(2024, 1, 1, 0, 0)
const _con_month_end   = DateTime(2024, 7, 1, 0, 0)

d = EnerginetData.get_data(_con_month_start, _con_month_end, ConsumptionConsumerCategoryMonth(); zone="Region Hovedstaden")
@assert isa(d, ConsumptionConsumerCategoryMonthResponseAPI) "ConsumptionConsumerCategoryMonth: wrong type"
@assert length(d) > 0 "ConsumptionConsumerCategoryMonth: response is empty"
@assert d.start_date <= d.end_date "ConsumptionConsumerCategoryMonth: dates reversed"
@assert d.resolution == Month(1) "ConsumptionConsumerCategoryMonth: expected Month(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConsumptionConsumerCategoryMonth: d[1] should return NamedTuple"
@assert hasproperty(r1, :Consumption_MWh) "ConsumptionConsumerCategoryMonth: missing Consumption_MWh"

# ──────────────────────────────────────────────────────────────
# PrivateConsumptionHeatingHour — København, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_con_start, _con_end, PrivateConsumptionHeatingHour(); zone="København")
@assert isa(d, PrivateConsumptionHeatingHourResponseAPI) "PrivateConsumptionHeatingHour: wrong type"
@assert length(d) > 7 * 24 "PrivateConsumptionHeatingHour: expected multiple categories per hour"
@assert d.start_date <= d.end_date "PrivateConsumptionHeatingHour: dates reversed"
@assert d.resolution == Hour(1) "PrivateConsumptionHeatingHour: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "PrivateConsumptionHeatingHour: d[1] should return NamedTuple"
@assert hasproperty(r1, :municipality_code) "PrivateConsumptionHeatingHour: missing municipality_code"
@assert hasproperty(r1, :housing_category)  "PrivateConsumptionHeatingHour: missing housing_category"
@assert hasproperty(r1, :ConsumptionkWh)    "PrivateConsumptionHeatingHour: missing ConsumptionkWh"

# ──────────────────────────────────────────────────────────────
# PrivateConsumptionHeatingMonth — København, 6-month window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_con_month_start, _con_month_end, PrivateConsumptionHeatingMonth(); zone="København")
@assert isa(d, PrivateConsumptionHeatingMonthResponseAPI) "PrivateConsumptionHeatingMonth: wrong type"
@assert length(d) > 0 "PrivateConsumptionHeatingMonth: response is empty"
@assert d.start_date <= d.end_date "PrivateConsumptionHeatingMonth: dates reversed"
@assert d.resolution == Month(1) "PrivateConsumptionHeatingMonth: expected Month(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "PrivateConsumptionHeatingMonth: d[1] should return NamedTuple"
@assert hasproperty(r1, :ConsumptionkWh) "PrivateConsumptionHeatingMonth: missing ConsumptionkWh"

# ──────────────────────────────────────────────────────────────
# PrivateConsumptionHeatingNationalHour — no zone, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_con_start, _con_end, PrivateConsumptionHeatingNationalHour())
@assert isa(d, PrivateConsumptionHeatingNationalHourResponseAPI) "PrivateConsumptionHeatingNationalHour: wrong type"
@assert length(d) > 7 * 24 "PrivateConsumptionHeatingNationalHour: expected multiple categories per hour"
@assert d.start_date <= d.end_date "PrivateConsumptionHeatingNationalHour: dates reversed"
@assert d.resolution == Hour(1) "PrivateConsumptionHeatingNationalHour: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "PrivateConsumptionHeatingNationalHour: d[1] should return NamedTuple"
@assert hasproperty(r1, :housing_category) "PrivateConsumptionHeatingNationalHour: missing housing_category"
@assert hasproperty(r1, :ConsumptionkWh)   "PrivateConsumptionHeatingNationalHour: missing ConsumptionkWh"

# ──────────────────────────────────────────────────────────────
# ConsumptionDK3619IndustryHour — no zone, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_con_start, _con_end, ConsumptionDK3619IndustryHour())
@assert isa(d, ConsumptionDK3619IndustryHourResponseAPI) "ConsumptionDK3619IndustryHour: wrong type"
@assert length(d) > 7 * 24 "ConsumptionDK3619IndustryHour: expected multiple industry codes per hour"
@assert d.start_date <= d.end_date "ConsumptionDK3619IndustryHour: dates reversed"
@assert d.resolution == Hour(1) "ConsumptionDK3619IndustryHour: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConsumptionDK3619IndustryHour: d[1] should return NamedTuple"
@assert hasproperty(r1, :dk36_code)       "ConsumptionDK3619IndustryHour: missing dk36_code"
@assert hasproperty(r1, :dk19_code)       "ConsumptionDK3619IndustryHour: missing dk19_code"
@assert hasproperty(r1, :Consumption_MWh) "ConsumptionDK3619IndustryHour: missing Consumption_MWh"

# ──────────────────────────────────────────────────────────────
# ConsumptionDK10IndustryYear — Region Hovedstaden, 3-year window
# ──────────────────────────────────────────────────────────────

const _con_year_start = DateTime(2022, 1, 1, 0, 0)
const _con_year_end   = DateTime(2025, 1, 1, 0, 0)

d = EnerginetData.get_data(_con_year_start, _con_year_end, ConsumptionDK10IndustryYear(); zone="Region Hovedstaden")
@assert isa(d, ConsumptionDK10IndustryYearResponseAPI) "ConsumptionDK10IndustryYear: wrong type"
@assert length(d) > 0 "ConsumptionDK10IndustryYear: response is empty"
@assert d.start_date <= d.end_date "ConsumptionDK10IndustryYear: dates reversed"
@assert d.resolution == Year(1) "ConsumptionDK10IndustryYear: expected Year(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConsumptionDK10IndustryYear: d[1] should return NamedTuple"
@assert hasproperty(r1, :region_name)    "ConsumptionDK10IndustryYear: missing region_name"
@assert hasproperty(r1, :dk10_code)      "ConsumptionDK10IndustryYear: missing dk10_code"
@assert hasproperty(r1, :ConsumptionkWh) "ConsumptionDK10IndustryYear: missing ConsumptionkWh"
