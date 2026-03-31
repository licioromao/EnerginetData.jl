include("data-set-aux-func.jl")

"""
    get_data(start::DateTime, stop::DateTime, doc_type::DatasetType;
             filter=nothing, columns=nothing, sort=nothing) -> EnerginetResponse

Retrieve data from the Energinet Data Service API for the specified date range and dataset type.

If the requested range exceeds the maximum allowed window recorded in `_dict_break_calls`
for `doc_type`, the request is automatically split into smaller chunks, each fetched
separately, and the results are merged.

# Arguments
- `start::DateTime`: Start of the date range.
- `stop::DateTime`: End of the date range.
- `doc_type::DatasetType`: Dataset to query (e.g. `Elspotprices()`).
- `filter::Union{Nothing,Dict}`: Optional field filter dict, serialised to a JSON string.
- `columns::Union{Nothing,Vector{String}}`: Optional column selection.
- `sort::Union{Nothing,String}`: Optional sort expression (e.g. `"HourDK DESC"`).

# Returns
An [`EnerginetResponse`](@ref) containing a `DataFrame` trimmed to the exact requested range.
"""
function get_data(
    start    :: DateTime,
    stop     :: DateTime,
    doc_type :: DatasetType;
    zone     :: Union{String, Nothing}         = nothing,
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String}         = nothing,
    currency :: Symbol                         = :EUR,
)
    gap  = get(_dict_break_calls, doc_type, Year(1))
    span = Dates.CompoundPeriod(Dates.Date(stop) - Dates.Date(start))

    kwargs = (columns=columns, sort=sort, currency=currency)

    if span > gap
        step   = start
        points = [step]
        while step < stop
            step = min(step + gap, stop)
            push!(points, step)
        end
        periods = [(points[i], points[i+1]) for i in 1:length(points)-1]

        chunks = Vector{ResponseAPI}()
        for (s, e) in periods
            chunk = _prepare_api(s, e, zone, doc_type; kwargs...)
            # chunk = _readjust_data!(chunk, s, e)
            push!(chunks, chunk)
            if end_date(chunk) < e
                @warn "Data not available beyond $(end_date(chunk)) (requested $e). Stopping early."
                break
            end
        end
        return prod(chunks)
    else
        return _prepare_api(start, stop, zone, doc_type; kwargs...)
    end
end

"""
    _readjust_data!(r::EnerginetResponse, start::DateTime, stop::DateTime) -> EnerginetResponse

Trim the response DataFrame to rows whose index (first DateTime column) falls within
`[start, stop]`. Returns a new `EnerginetResponse` with updated `start_date`/`end_date`.
"""
function _readjust_data!(r::EnerginetResponse, start::DateTime, stop::DateTime)
    df = r.data
    if isempty(df)
        return EnerginetResponse(r.dataset_type, df, start, stop)
    end

    time_col = findfirst(col -> eltype(df[!, col]) <: Union{DateTime, Missing}, names(df))

    if isnothing(time_col)
        return EnerginetResponse(r.dataset_type, df, start, stop)
    end

    mask = coalesce.(df[!, time_col] .>= start, false) .& coalesce.(df[!, time_col] .<= stop, false)
    return EnerginetResponse(r.dataset_type, df[mask, :], start, stop)
end

"""
    get_metadata(name::String) -> JSON3.Object

Fetch dataset metadata from `GET /meta/Dataset/{name}`.
"""
function get_metadata(name::String)
    api = EnerginetAPI()
    return _base_api_request(api, "meta/Dataset/" * name)
end

"""
    list_datasets(; include_discontinued::Bool=false) -> Vector

List all available datasets from `GET /meta/Dataset`.
Discontinued datasets (those with "discontinued" in the title) are excluded by default.
"""
function list_datasets(; include_discontinued::Bool=false)
    api  = EnerginetAPI()
    data = _base_api_request(api, "meta/Dataset")
    if include_discontinued
        return collect(data)
    else
        return filter(d -> !occursin(r"discontinued"i, get(d, "title", "")), collect(data))
    end
end
