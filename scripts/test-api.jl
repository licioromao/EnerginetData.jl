# ============================================================
# EnerginetData.jl — API test script
#
# Run sections interactively or all at once to validate
# that each dataset can be fetched and parsed correctly.
#
# Modelled after /Users/licro/.julia/dev/EntsoeData/scripts/test-api.jl
#
# Usage (REPL):
#   include("scripts/test-api.jl")
#
# Or run a single section by including the sub-file directly
# after setting the shared date range below.
# ============================================================

using EnerginetData
using Dates

# Shared date range used by most tests (7-day window to keep requests fast).
# NOTE: AfrrReservesNordic DK1/DK2 data starts 2024-10-01; use Nov 2024 as safe default.
const startDate₊ = DateTime(2024, 11, 1, 0, 0)
const endDate₊   = DateTime(2024, 11, 8, 0, 0)

# ─── Metadata / discovery (no dataset implementation needed) ─
include("type-tests/test-api-metadata.jl")

# ─── Ancillary services ──────────────────────────────────────
include("type-tests/test-api-ancillary-services.jl")

# ─── FCR / FFR ───────────────────────────────────────────────
include("type-tests/test-api-fcr.jl")

# ─── Imbalance / 15-min activation ───────────────────────────
include("type-tests/test-api-imbalance.jl")

# ─── Day-ahead prices / electricity market ───────────────────
include("type-tests/test-api-prices.jl")

# ─── Generation & production ─────────────────────────────────
include("type-tests/test-api-generation.jl")

# ─── Consumption ─────────────────────────────────────────────
include("type-tests/test-api-consumption.jl")

# ─── Environment ─────────────────────────────────────────────
include("type-tests/test-api-environment.jl")

# ─── Transmission / grid capacity ────────────────────────────
include("type-tests/test-api-transmission.jl")

# ─── Millisecond high-frequency (short window only!) ─────────
# WARNING: These datasets have a 3-month rolling retention window
include("type-tests/test-api-high-frequency.jl")

# ─── Gas ─────────────────────────────────────────────────────
include("type-tests/test-api-gas.jl")
