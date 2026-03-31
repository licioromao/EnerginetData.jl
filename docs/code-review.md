# EnerginetData.jl — Code Review & Improvement Recommendations

> Reviewed 2026-03-31. Covers all source files and test scripts.

---

## 1. Executive Summary

The package is well-structured and functionally complete, with a clean public API and consistent
use of Julia multiple dispatch. The most significant issues are not bugs but **scale problems**:
the codebase grew by copy-paste repetition, and the resulting ~2,200-line parser file and
~1,200 lines of data-type boilerplate make the package hard to maintain and extend.

The issues below are grouped by impact, from highest to lowest.

---

## 2. File Naming Convention

**Severity: medium | Files: all of `src/`**

All source files use hyphens as word separators, which is non-standard in Julia. The Julia
community convention (followed by the standard library and most registered packages) is
`snake_case` with underscores:

| Current name | Recommended name |
|---|---|
| `data-set-types.jl` | `dataset_types.jl` |
| `data-set-aux-func.jl` | `dataset_aux.jl` |
| `package-aux-funcs-and-dics.jl` | `registry.jl` or `dicts.jl` |
| `call-data-sets.jl` | `api.jl` or `public_api.jl` |
| `set-api.jl` | `http_client.jl` |

This is purely cosmetic and has no impact on runtime behaviour, but it does affect how the
package appears to contributors familiar with Julia conventions. Renaming is a one-time effort
that also simplifies `include()` calls.

---

## 3. Extreme Boilerplate in Response Type Definitions

**Severity: high | Files: all `src/data-types/*.jl`**

The package defines roughly 50 `ResponseAPI` structs across eight files. Every struct follows
the same four-part pattern:

1. A `struct` definition with fields
2. A `Base.:*` merge overload that `vcat`s each field
3. A `Base.length` that delegates to `first(values(r.quantity))`
4. A `Base.getindex` that builds a `NamedTuple` by splatting

Each repetition is about 15–30 lines of near-identical code. Across all files this amounts to
roughly 600–800 lines that carry no information beyond the field list itself.

**Example of the repeated pattern** (appears ~50 times in different files):

```julia
# This 4-part pattern repeats for every single struct:
struct GridCapacityMapDSOResponseAPI <: TransmissionResponseAPI
    unit              :: String
    dso_abbreviations :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end

function Base.:*(a::GridCapacityMapDSOResponseAPI, b::GridCapacityMapDSOResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return GridCapacityMapDSOResponseAPI(a.unit, vcat(a.dso_abbreviations, b.dso_abbreviations),
        merged, a.start_date, b.end_date, a.resolution)
end

function Base.length(r::GridCapacityMapDSOResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::GridCapacityMapDSOResponseAPI, i::Int)
    return (; dso_abbreviation = r.dso_abbreviations[i],
               (k => v[i] for (k, v) in r.quantity)...)
end
```

**What to do instead:** A macro that accepts the struct definition and auto-generates the
boilerplate methods would collapse each 30-line block to 8–10 lines. The struct definition and
field names are the only information that actually varies:

```julia
# Hypothetical macro — generates length, getindex, Base.:* automatically
@response_type struct GridCapacityMapDSOResponseAPI <: TransmissionResponseAPI
    unit              :: String
    dso_abbreviations :: Vector{Union{String, Missing}}
    quantity          :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date        :: DateTime
    end_date          :: DateTime
    resolution        :: Period
end
```

A macro is the standard Julia approach for this kind of systematic code generation. See
`Base.@kwdef` in the standard library as a model for how such a macro works.

**Additional missing interface methods:** None of the 50 structs implement `Base.iterate`,
`Base.firstindex`, or `Base.eachindex`. Without `iterate`, constructs like
`for row in response` only work because Julia falls back to index-based iteration via
`getindex` + `length`. Implementing `iterate` properly makes the contract explicit and
enables use with any function that accepts an iterable.

---

## 4. Massive Repetition in `data-set-aux-func.jl`

**Severity: high | File: `src/data-set-aux-func.jl` (~2,200 lines)**

This file has two kinds of repetition, each of which could be eliminated with a data-driven
approach already partially present in the codebase.

### 4.1 `_prepare_api` dispatch overloads

There are approximately 60 three-line overloads of `_prepare_api`, each of which does nothing
but delegate to one of two helpers (`_prepare_api_pricezone` or `_prepare_api_nozone`):

```julia
function _prepare_api(start, stop, zone, dt::AFRRCapacityMarket; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::mFRRCapacityMarket; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

# ... 58 more identical blocks ...
```

The codebase already has a `_dict_dataset_name` dictionary that maps dataset types to API
names. A `_dict_api_style` dictionary would collapse all 60 overloads into a single
data-driven dispatch function. Adding a new dataset would then require only adding one line to
the dict rather than writing a new function.

The `@eval` macro is already used in two places (for Declaration dataset groups) as an
acknowledgement that the repetition is excessive — but a dict-based approach is more
transparent and easier to navigate in an IDE.

### 4.2 `_get_data` parser functions

There are approximately 55 `_get_data` overloads, each one following an identical
allocate-loop-return structure. The only things that differ between them are the column names,
the time key (`"HourUTC"`, `"GasDay"`, etc.), and the result type. A shared helper that
accepts these parameters as arguments would eliminate the structural repetition while keeping
each dataset's metadata in one readable declaration:

```julia
# Current: 25 lines per dataset, 55 datasets = ~1,375 lines
# Proposed: one shared parser + a metadata table
function _parse_records(records, num_cols, time_key, empty_result)
    n = length(records)
    n == 0 && return empty_result
    quantity = Dict(k => Vector{Union{Float64,Missing}}(undef, n) for k in num_cols)
    for (i, r) in enumerate(records)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end
    start_dt = _parse_datetime(string(records[end][time_key]))
    end_dt   = _parse_datetime(string(records[1][time_key]))
    return quantity, start_dt, end_dt
end
```

---

## 5. Missing Constructor Validation in Later Files

**Severity: medium | Files: `consumption.jl`, `environment.jl`, `municipality.jl`,
`transmission.jl`, `gas.jl`**

The earlier files (`ancillary-services.jl`, `generation.jl`) include an inner constructor
that checks all quantity vectors have the same length before allowing a struct to be created.
This makes it impossible to accidentally construct a response with mismatched field lengths:

```julia
# From ancillary-services.jl — validation present:
function AFRRCapacityMarketResponseAPI(bz, unit, qty, s, e, res)
    lengths = unique(length(v) for v in values(qty))
    length(lengths) > 1 && error("All quantity vectors must have equal length")
    new(bz, unit, qty, s, e, res)
end
```

The later files (added in subsequent implementation phases) omit this constructor entirely.
The risk is low in practice because `_get_data` always builds the struct correctly, but the
absence of validation means a programming error in a parser would produce a silently malformed
object rather than an immediate, clear error.

The fix is to add the same inner constructor to the ~30 structs that currently lack it, or
better, to handle it centrally inside the `@response_type` macro described in section 3.

---

## 6. Test Infrastructure

**Severity: medium | Files: `scripts/type-tests/*.jl`**

### 6.1 Using `@assert` instead of the standard `Test` stdlib

All test files use bare `@assert` statements. This works for interactive use but has several
practical limitations:

- **Execution stops on the first failure.** A single broken assertion aborts the whole script,
  so you never see how many other things also failed.
- **`Pkg.test()` does not run these files.** The tests live in `scripts/`, not `test/`, and
  do not use `Test.@testset`. Any CI pipeline that calls `Pkg.test()` will report success even
  if every test is broken.
- **No structured output.** There is no summary of passes and failures.

The standard pattern in Julia packages is:

```julia
# test/runtests.jl
using Test, EnerginetData, Dates

@testset "EnerginetData" begin
    include("type-tests/test_ancillary_services.jl")
    include("type-tests/test_generation.jl")
    # ...
end
```

```julia
# test/type-tests/test_ancillary_services.jl
@testset "AFRRCapacityMarket" begin
    d = get_data(DateTime(2024,11,1), DateTime(2024,11,8), AFRRCapacityMarket(); zone="DK1")
    @test d isa AFRRCapacityMarketResponseAPI
    @test length(d) > 0
    @test d.start_date <= d.end_date
end
```

### 6.2 Global variable reuse between tests

Each test file repeatedly assigns to the same module-level variable `d`. If a test early in
the file fails and leaves `d` in a partially-constructed state, later assertions on `d` may
produce confusing errors. Using `@testset` blocks naturally scopes `d` to each test section.

### 6.3 Hard-coded dates that go stale

Several test files use hard-coded `DateTime` constants with no documentation explaining why
those specific dates were chosen. For rolling-window datasets (high-frequency AFRR data) the
current test window may already be outside the 3-month retention period. A comment explaining
the constraint — and ideally a calculation from `now()` for rolling-window tests — would make
it clear to a future reader why each window was chosen.

---

## 7. Incorrect Docstring in `data-set-types.jl`

**Severity: low but misleading | File: `src/data-set-types.jl`**

The docstring for `EnerginetResponse` describes its `data` field as
`data::Dict{Symbol, Vector}`, but the actual field is `data::DataFrame`. This has been wrong
since the type was defined and will mislead anyone reading the documentation:

```julia
# Docstring says:
# - `data::Dict{Symbol, Vector}`: Parsed records.

# Actual struct field:
struct EnerginetResponse{T<:DatasetType} <: ResponseAPI
    data :: DataFrame   # ← not a Dict
end
```

This is a one-line fix.

---

## 8. `_readjust_data!` Has a Misleading Name

**Severity: low | File: `src/call-data-sets.jl`**

By Julia convention, a function whose name ends in `!` mutates one of its arguments. The
function `_readjust_data!` creates and returns a *new* `EnerginetResponse` rather than
modifying the one it receives. It should be named without the `!` suffix
(e.g., `_trim_to_range`).

---

## 9. `quantity` Field Is Untyped in Older Files

**Severity: low | Files: `ancillary-services.jl`, `electricity-market.jl`, `generation.jl`**

In the earlier data-type files the `quantity` field is declared as `Dict{Symbol, Vector}`
without specifying the element type of the vector. The newer files (consumption, environment,
gas, etc.) correctly use `Dict{Symbol, Vector{Union{Float64, Missing}}}`. The older files
should be updated for consistency so that all response types have the same level of type
specificity.

---

## 10. Large Dispatch Dictionaries Are Hard to Navigate

**Severity: low | File: `src/package-aux-funcs-and-dics.jl`**

The three main dispatch dictionaries (`_dict_break_calls`, `_dict_dataset_name`,
`_dict_response_type`) each contain 60+ entries with no internal grouping. A reader looking
for gas datasets must scan the entire dict. Grouping entries by category with section comments
(matching the categories used in `data-types/`) would make the file much easier to navigate
and would make it obvious when a new dataset has been added to one dict but not another.

---

## 11. Summary Table

| # | Issue | Severity | File(s) |
|---|---|---|---|
| 3 | ~800 lines of struct boilerplate repeated 50 times | High | `data-types/*.jl` |
| 4 | ~60 trivial `_prepare_api` overloads + ~55 repetitive `_get_data` parsers | High | `data-set-aux-func.jl` |
| 5 | Missing inner-constructor validation in 30+ structs | Medium | `consumption.jl`, `environment.jl`, `municipality.jl`, `transmission.jl`, `gas.jl` |
| 6 | Tests use `@assert` instead of `Test` stdlib; not runnable by `Pkg.test()` | Medium | `scripts/type-tests/*.jl` |
| 2 | File names use hyphens instead of underscores | Medium | `src/*.jl` |
| 7 | Docstring says `data::Dict` but actual type is `DataFrame` | Low | `data-set-types.jl` |
| 8 | `_readjust_data!` doesn't mutate; `!` suffix is wrong | Low | `call-data-sets.jl` |
| 9 | `quantity :: Dict{Symbol, Vector}` is untyped in older files | Low | `ancillary-services.jl`, `electricity-market.jl`, `generation.jl` |
| 10 | Dispatch dictionaries have no internal grouping | Low | `package-aux-funcs-and-dics.jl` |

---

## 12. Suggested Priorities

**Start here (high value, lower effort):**
- Fix the incorrect `EnerginetResponse` docstring (section 7).
- Rename `_readjust_data!` to remove the `!` (section 8).
- Add section comments to the dispatch dictionaries (section 10).
- Migrate tests to `test/runtests.jl` using `@testset`/`@test` (section 6).

**Medium effort, high impact:**
- Add missing inner-constructor validation to the five newer data-type files (section 5).
- Standardise the `quantity` field type across all files (section 9).

**Larger refactors (address the root cause of growth complexity):**
- Write a `@response_type` macro to eliminate the per-struct boilerplate (section 3).
- Introduce a `_dict_api_style` dict + shared `_parse_records` helper to replace the
  bulk of `data-set-aux-func.jl` (section 4).
