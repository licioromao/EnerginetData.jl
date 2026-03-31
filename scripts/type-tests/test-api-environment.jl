# ============================================================
# Environment & Declaration dataset tests
# ============================================================

const _env_start = DateTime(2024, 11, 1, 0, 0)
const _env_end   = DateTime(2024, 11, 8, 0, 0)

# ──────────────────────────────────────────────────────────────
# CO2Emis / CO2EmisProg — DK1, 7-day window (PT5M)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, CO2Emis(); zone="DK1")
@assert isa(d, CO2EmisResponseAPI) "CO2Emis: wrong type $(typeof(d))"
@assert length(d) == 7 * 24 * 12 "CO2Emis: expected $(7*24*12) 5-min records, got $(length(d))"
@assert d.start_date <= d.end_date "CO2Emis: dates reversed"
@assert d.resolution == Minute(5) "CO2Emis: expected Minute(5)"
@assert Set(keys(d.quantity)) == Set([:CO2Emission]) "CO2Emis: unexpected columns"

d = EnerginetData.get_data(_env_start, _env_end, CO2EmisProg(); zone="DK1")
@assert isa(d, CO2EmisResponseAPI) "CO2EmisProg: wrong type"
@assert length(d) == 7 * 24 * 12 "CO2EmisProg: expected $(7*24*12) records, got $(length(d))"

# ──────────────────────────────────────────────────────────────
# ConsumptionCoverageLocationBased — DK1, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, ConsumptionCoverageLocationBased(); zone="DK1")
@assert isa(d, ConsumptionCoverageResponseAPI) "ConsumptionCoverageLocationBased: wrong type"
@assert length(d) > 7 * 24 "ConsumptionCoverageLocationBased: expected multiple connected areas per hour"
@assert d.start_date <= d.end_date "ConsumptionCoverageLocationBased: dates reversed"
@assert d.resolution == Hour(1) "ConsumptionCoverageLocationBased: expected Hour(1)"

r1 = d[1]
@assert isa(r1, NamedTuple) "ConsumptionCoverageLocationBased: d[1] should return NamedTuple"
@assert hasproperty(r1, :connected_area) "ConsumptionCoverageLocationBased: missing connected_area"
@assert hasproperty(r1, :SharePPM) "ConsumptionCoverageLocationBased: missing SharePPM"

# ──────────────────────────────────────────────────────────────
# ConsumptionCoverageNationalDecl — no zone, 7-day window
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, ConsumptionCoverageNationalDecl())
@assert isa(d, ConsumptionCoverageNationalResponseAPI) "ConsumptionCoverageNationalDecl: wrong type"
@assert length(d) > 7 * 24 "ConsumptionCoverageNationalDecl: expected multiple connected areas"
@assert d.start_date <= d.end_date "ConsumptionCoverageNationalDecl: dates reversed"

# ──────────────────────────────────────────────────────────────
# DeclarationGridEmission — DK1, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, DeclarationGridEmission(); zone="DK1")
@assert isa(d, DeclarationEmissionResponseAPI) "DeclarationGridEmission: wrong type"
@assert length(d) >= 7 * 24 "DeclarationGridEmission: expected at least $(7*24) records, got $(length(d))"
@assert d.start_date <= d.end_date "DeclarationGridEmission: dates reversed"
@assert d.resolution == Hour(1)

r1 = d[1]
@assert hasproperty(r1, :version) "DeclarationGridEmission: missing version"
@assert hasproperty(r1, :CO2PerkWh) "DeclarationGridEmission: missing CO2PerkWh"

# DeclarationGridEmissionVer
d = EnerginetData.get_data(_env_start, _env_end, DeclarationGridEmissionVer(); zone="DK1")
@assert isa(d, DeclarationEmissionResponseAPI) "DeclarationGridEmissionVer: wrong type"
@assert length(d) > 0 "DeclarationGridEmissionVer: empty"

# ──────────────────────────────────────────────────────────────
# DeclarationGridmix — DK1, 7-day window (PT1H, multi-row per hour)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, DeclarationGridmix(); zone="DK1")
@assert isa(d, DeclarationGridmixResponseAPI) "DeclarationGridmix: wrong type"
@assert length(d) > 7 * 24 "DeclarationGridmix: expected multiple rows per hour"
@assert d.start_date <= d.end_date "DeclarationGridmix: dates reversed"

r1 = d[1]
@assert hasproperty(r1, :connected_area)  "DeclarationGridmix: missing connected_area"
@assert hasproperty(r1, :report_grp_code) "DeclarationGridmix: missing report_grp_code"
@assert hasproperty(r1, :SharePPM)        "DeclarationGridmix: missing SharePPM"

# ──────────────────────────────────────────────────────────────
# DeclarationProduction — DK1, 7-day window (PT1H, multi-row per hour)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, DeclarationProduction(); zone="DK1")
@assert isa(d, DeclarationProductionResponseAPI) "DeclarationProduction: wrong type"
@assert length(d) > 7 * 24 "DeclarationProduction: expected multiple rows per hour"
@assert d.start_date <= d.end_date "DeclarationProduction: dates reversed"

r1 = d[1]
@assert hasproperty(r1, :prod_type)     "DeclarationProduction: missing prod_type"
@assert hasproperty(r1, :Production_MWh) "DeclarationProduction: missing Production_MWh"

# ──────────────────────────────────────────────────────────────
# DeclarationImport — no zone, annual data
# ──────────────────────────────────────────────────────────────

const _env_year_start = DateTime(2025, 1, 1, 0, 0)
const _env_year_end   = DateTime(2031, 1, 1, 0, 0)

d = EnerginetData.get_data(_env_year_start, _env_year_end, DeclarationImport())
@assert isa(d, DeclarationImportResponseAPI) "DeclarationImport: wrong type"
@assert length(d) > 0 "DeclarationImport: empty"
@assert d.resolution == Year(1) "DeclarationImport: expected Year(1)"

r1 = d[1]
@assert hasproperty(r1, :connected_area) "DeclarationImport: missing connected_area"
@assert hasproperty(r1, :CO2PerkWh)      "DeclarationImport: missing CO2PerkWh"

# ──────────────────────────────────────────────────────────────
# ProductionTypesImport — DK1, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, ProductionTypesImport(); zone="DK1")
@assert isa(d, ProductionTypesImportResponseAPI) "ProductionTypesImport: wrong type"
@assert length(d) > 7 * 24 "ProductionTypesImport: expected multiple rows per hour"
@assert d.start_date <= d.end_date "ProductionTypesImport: dates reversed"

r1 = d[1]
@assert hasproperty(r1, :report_code) "ProductionTypesImport: missing report_code"
@assert hasproperty(r1, :ShareGrid)   "ProductionTypesImport: missing ShareGrid"

# ──────────────────────────────────────────────────────────────
# ReCoverageMunicipality — no zone, 7-day window (PT1H)
# ──────────────────────────────────────────────────────────────

d = EnerginetData.get_data(_env_start, _env_end, ReCoverageMunicipality())
@assert isa(d, ReCoverageMunicipalityResponseAPI) "ReCoverageMunicipality: wrong type"
@assert length(d) > 7 * 24 "ReCoverageMunicipality: expected multiple municipalities per hour"
@assert d.start_date <= d.end_date "ReCoverageMunicipality: dates reversed"

r1 = d[1]
@assert hasproperty(r1, :municipality_no) "ReCoverageMunicipality: missing municipality_no"
@assert hasproperty(r1, :REshare)         "ReCoverageMunicipality: missing REshare"
