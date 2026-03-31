# ============================================================
# Transmission / Grid dataset tests
# ============================================================

# ──────────────────────────────────────────────────────────────
# GridCapacityMapDSO — monthly, no zone, 1-year window
# ──────────────────────────────────────────────────────────────

const _tx_cap_start = DateTime(2024, 1, 1, 0, 0)
const _tx_cap_end   = DateTime(2025, 1, 1, 0, 0)

d = EnerginetData.get_data(_tx_cap_start, _tx_cap_end, GridCapacityMapDSO())
@assert isa(d, GridCapacityMapDSOResponseAPI) "GridCapacityMapDSO: wrong type $(typeof(d))"
@assert length(d) > 0 "GridCapacityMapDSO: empty"
@assert d.resolution == Month(1) "GridCapacityMapDSO: expected Month(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "GridCapacityMapDSO: d[1] should return NamedTuple"
@assert hasproperty(r1, :dso_abbreviation) "GridCapacityMapDSO: missing dso_abbreviation"
@assert hasproperty(r1, :voltage_level)    "GridCapacityMapDSO: missing voltage_level"
@assert hasproperty(r1, :available_capacity_MW_DSO_station_with_TSO_transformer) "GridCapacityMapDSO: missing capacity col"

# ──────────────────────────────────────────────────────────────
# GridCapacityMapTSO — monthly, no zone, 1-year window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_tx_cap_start, _tx_cap_end, GridCapacityMapTSO())
@assert isa(d, GridCapacityMapTSOResponseAPI) "GridCapacityMapTSO: wrong type"
@assert length(d) > 0 "GridCapacityMapTSO: empty"
@assert d.resolution == Month(1) "GridCapacityMapTSO: expected Month(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "GridCapacityMapTSO: d[1] should return NamedTuple"
@assert hasproperty(r1, :tso_abbreviation)  "GridCapacityMapTSO: missing tso_abbreviation"
@assert hasproperty(r1, :grid_precondition) "GridCapacityMapTSO: missing grid_precondition"
@assert hasproperty(r1, :available_capacity_MW) "GridCapacityMapTSO: missing available_capacity_MW"

# ──────────────────────────────────────────────────────────────
# ConnectionPointsInGrid — static (dates ignored)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(DateTime(2020,1,1), DateTime(2025,1,1), ConnectionPointsInGrid())
@assert isa(d, ConnectionPointsInGridResponseAPI) "ConnectionPointsInGrid: wrong type"
@assert length(d) > 0 "ConnectionPointsInGrid: empty"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConnectionPointsInGrid: d[1] should return NamedTuple"
@assert hasproperty(r1, :code)             "ConnectionPointsInGrid: missing code"
@assert hasproperty(r1, :municipality_no)  "ConnectionPointsInGrid: missing municipality_no"
@assert hasproperty(r1, :ConnectionPointLatitude)  "ConnectionPointsInGrid: missing latitude"
@assert hasproperty(r1, :ConnectionPointLongitude) "ConnectionPointsInGrid: missing longitude"

# ──────────────────────────────────────────────────────────────
# Transmissionlines — DK1, 7-day window (PT1H, data up to Oct 2024)
# ──────────────────────────────────────────────────────────────

const _tx_start = DateTime(2024, 10, 1, 0, 0)
const _tx_end   = DateTime(2024, 10, 8, 0, 0)

d = EnerginetData.get_data(_tx_start, _tx_end, Transmissionlines(); zone="DK1")
@assert isa(d, TransmissionlinesResponseAPI) "Transmissionlines: wrong type"
@assert length(d) > 7 * 24 "Transmissionlines: expected multiple connected areas per hour"
@assert d.start_date <= d.end_date "Transmissionlines: dates reversed"
@assert d.resolution == Hour(1) "Transmissionlines: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "Transmissionlines: d[1] should return NamedTuple"
@assert hasproperty(r1, :connected_area) "Transmissionlines: missing connected_area"
@assert hasproperty(r1, :ImportCapacity) "Transmissionlines: missing ImportCapacity"
@assert hasproperty(r1, :HomePriceEUR)   "Transmissionlines: missing HomePriceEUR"
