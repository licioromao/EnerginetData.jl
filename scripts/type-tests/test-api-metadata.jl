# ============================================================
# Metadata and discovery function tests
# No dataset implementation required — always active.
# ============================================================

# ──────────────────────────────────────────────────────────────
# list_datasets
# ──────────────────────────────────────────────────────────────

ds = EnerginetData.list_datasets()
@assert length(ds) > 40 "list_datasets: expected >40 active datasets, got $(length(ds))"
@assert !any(d -> occursin(r"discontinued"i, get(d, "title", "")), ds) "list_datasets: includes discontinued datasets by default"

ds_all = EnerginetData.list_datasets(include_discontinued=true)
@assert length(ds_all) > length(ds) "list_datasets(include_discontinued=true) should return more datasets than the default"

# ──────────────────────────────────────────────────────────────
# get_metadata
# ──────────────────────────────────────────────────────────────

meta = EnerginetData.get_metadata("AfrrReservesNordic")
@assert get(meta, "datasetName", "") == "AfrrReservesNordic" "get_metadata: wrong datasetName field"
@assert haskey(meta, "columns") "get_metadata: missing 'columns' field in response"
