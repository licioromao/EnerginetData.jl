"""
    _parse_datetime(date_str::String)

Parse datetime strings from common API formats (ISO 8601, space-separated, date-only, etc.).

Returns `DateTime` object or throws `ErrorException` if parsing fails.
"""
function _parse_datetime(date_str::String)
    formats = [
        "yyyy-mm-ddTHH:MM:SS.sssZ",  # ISO with milliseconds and Z
        "yyyy-mm-ddTHH:MM:SSZ",      # ISO with Z
        "yyyy-mm-ddTHH:MM:SS",       # ISO basic
        "yyyy-mm-dd HH:MM:SS",       # Space separator
        "yyyy-mm-dd",                # Date only
        "dd/mm/yyyy HH:MM:SS",       # European
        "mm/dd/yyyy HH:MM:SS"        # US
    ]
    
    for fmt in formats
        try
            return DateTime(date_str, DateFormat(fmt))
        catch ArgumentError
            continue
        end
    end
    
    # Last resort: let Julia try to auto-parse
    try
        return DateTime(date_str)
    catch
        error("Unable to parse date string: $date_str")
    end
end

"""
    _fetch_api_data(api::EnerginetAPI; kwargs...)

Fetch data from Energinet API with flexible query parameters.
Returns array of data records from API response.
"""
function _fetch_api_data(
    api::EnerginetAPI; 
    kwargs...
)
    
    query_params = Dict{String, String}()
    for (k,v) in kwargs
        if k == :filter && isa(v, String)
            query_params[string(k)] = v
        else
            query_params[string(k)] = string(v)
        end
    end
    # endpoint = joinpath("dataset", name(d))
    endpoint = ""

    return api_request(api, endpoint; query_params=query_params)["records"]

end

"""
    _fetch_api_data(d::Dataset; kwargs...)

Fetch data for a dataset using its associated API client.
Throws error if dataset's API client is not initialized.
"""
function _fetch_api_data(d::Dataset; kwargs...)
    if isnothing(d._api)
        error("Dataset API is not initialized")
    end

    return _fetch_api_data(
        d._api; 
        kwargs...
    ) 
end

"""
    _fetch_api_data(d::Vector{Dataset}; kwargs...)

Fetch data for multiple datasets. Returns vector of data arrays.
"""
function _fetch_api_data(d::Vector{Dataset}; kwargs...)
    # Fetch data for each dataset in the vector
    return [_fetch_api_data(dataset; kwargs...) for dataset in d]
end

"""
    _fetch_api_data(d::Dict{Symbol, Vector{Dataset}}; kwargs...)

Fetch data for grouped datasets. Returns dictionary with same keys.
"""
function _fetch_api_data(d::Dict{Symbol, Vector{Dataset}}; kwargs...)
    # Fetch data for each dataset in the dictionary
    return Dict(k => _fetch_api_data(v; kwargs...) for (k, v) in d)
end


"""
    _fetch_api_data_timeseries(d::Dataset; time_col::Symbol=:HourDK, kwargs...)

Fetch dataset as timeseries (TSFrame) with parsed datetime column.
Default time column is `:HourDK`.
"""
function _fetch_api_data_timeseries(d::Dataset; kwargs...)::DataFrame
    if isnothing(d._api)
        error("Dataset API is not initialized")
    end

    # Fetch data
    records = _fetch_api_data(d._api; kwargs...)
    # println(typeof(records))
    df = DataFrame(records)

    return df
end


"""
    _fetch_api_data_timeseries(d::Vector{Dataset}; time_col::Vector{Symbol}, kwargs...)

Fetch multiple datasets as timeseries. Requires matching time column names.
Returns vector of TSFrame objects.
"""
function _fetch_api_data_timeseries(d::Vector{Dataset}; kwargs...)::Vector{DataFrame}
    return [_fetch_api_data_timeseries(dataset; kwargs...) for dataset in d]
end

"""
    _fetch_api_data_timeseries(d::Dict{Symbol, Vector{Dataset}}; time_col::Dict{Symbol, Vector{Symbol}}, kwargs...)

Fetch grouped datasets as timeseries. Time columns must match dataset structure.
Returns dictionary of TSFrame vectors.
"""
function _fetch_api_data_timeseries(d::Dict{Symbol, Vector{Dataset}}; kwargs...)::Dict{Symbol, Vector{DataFrame}}
    return Dict(k => _fetch_api_data_timeseries(v; kwargs...) for (k, v) in d)
end
