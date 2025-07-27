"""
    _parse_datetime(date_str::String)

Internal function to parse datetime strings from various formats commonly used in APIs.

# Arguments
- `date_str::String`: The datetime string to parse

# Returns
- `DateTime`: Parsed datetime object

# Throws
- `ErrorException`: If the date string cannot be parsed in any of the supported formats

# Supported Formats
- ISO 8601 with milliseconds and timezone: "yyyy-mm-ddTHH:MM:SS.sssZ"
- ISO 8601 with timezone: "yyyy-mm-ddTHH:MM:SSZ"  
- ISO 8601 basic: "yyyy-mm-ddTHH:MM:SS"
- Space-separated: "yyyy-mm-dd HH:MM:SS"
- Date only: "yyyy-mm-dd"
- European format: "dd/mm/yyyy HH:MM:SS"
- US format: "mm/dd/yyyy HH:MM:SS"

# Examples
```julia
dt1 = _parse_datetime("2025-07-24T14:30:00Z")
dt2 = _parse_datetime("2025-07-24 14:30:00")
dt3 = _parse_datetime("2025-07-24")
```

# Notes
- Tries formats in order of most common first
- Falls back to Julia's automatic parsing as last resort
- Internal function (prefixed with underscore) - not part of public API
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

Internal function to fetch data from the Energinet API with flexible query parameters.

# Arguments
- `api::EnerginetAPI`: API client instance
- `kwargs...`: Arbitrary keyword arguments converted to query parameters

# Returns
- `Vector`: Array of data records from the API response

# Query Parameter Handling
- `:filter`: String values passed through unchanged (for JSON filters)
- All other parameters: Converted to strings

# Examples
```julia
api = EnerginetAPI()
data = _fetch_api_data(api, 
    limit=100, 
    start="2025-01-01", 
    filter="{\"PriceArea\": [\"DK1\"]}")
```

# Notes
- Internal function - builds endpoint dynamically
- Extracts "records" field from API response
- Part of the low-level API infrastructure

See also: [`_fetch_api_data(::Dataset)`](@ref), [`api_request`](@ref)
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

Convenience method to fetch data for a specific dataset using its associated API client.

# Arguments
- `d::Dataset`: Dataset object with associated API client
- `kwargs...`: Query parameters passed to the underlying API request

# Returns
- `Vector`: Array of data records for the specified dataset

# Throws
- `ErrorException`: If the dataset's API client is not initialized

# Examples
```julia
# Assuming 'dataset' is a Dataset object
data = _fetch_api_data(dataset, 
    limit=50, 
    start="2025-07-01", 
    end="2025-07-31")

# With filtering
filtered_data = _fetch_api_data(dataset,
    filter="{\"PriceArea\": [\"DK1\"]}")
```

# Notes
- Delegates to the `_fetch_api_data(::EnerginetAPI)` method
- Requires the dataset to have been created with an associated API client
- Internal function - users should prefer higher-level dataset methods

See also: [`_fetch_api_data(::EnerginetAPI)`](@ref), [`Dataset`](@ref)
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

# TODO: Continue from here. Need to make this functions and then update the timeseries version

function _fetch_api_data(d::Vector{Dataset}; kwargs...)
    # Fetch data for each dataset in the vector
    return [_fetch_api_data(dataset; kwargs...) for dataset in d]
end

function _fetch_api_data(d::Dict{Symbol, Vector{Dataset}}; kwargs...)
    # Fetch data for each dataset in the dictionary
    return Dict(k => _fetch_api_data(v; kwargs...) for (k, v) in d)
end


function _fetch_api_data_timeseries(d::Dataset; time_col::Symbol=:HourDK, kwargs...)::TSFrame
    if isnothing(d._api)
        error("Dataset API is not initialized")
    end

    # Fetch data
    records = _fetch_api_data(d._api; kwargs...)
    df = DataFrame(records)

    df[!, time_col] = _parse_datetime.(df[!, time_col])

    # Ensure time column exists
    if !(String(time_col) in names(df))
        error("Time column $time_col not found in dataset")
    else
        return TSFrame(df, time_col)
    end
end


function _fetch_api_data_timeseries(d::Vector{Dataset}; time_col::Vector{Symbol}, kwargs...)::Vector{TSFrame}
    @assert length(time_col) == length(d) "time_col must match the number of datasets"

    return [_fetch_api_data_timeseries(dataset; time_col=tt, kwargs...) for (dataset, tt) in zip(d, time_col)]
end

# TODO:  Need to continue from here

function _fetch_api_data_timeseries(d::Dict{Symbol, Vector{Dataset}}; time_col::Vector{Symbol}, kwargs...)::Dict{Symbol, Vector{TSFrame}}
    for (k, v) in d
        @assert length(v) == length(time_col) "time_col must match the number of datasets for key $k"
    end

    return Dict(k => _fetch_api_data_timeseries(v; time_col=tt, kwargs...) for (k, v, tt) in zip(keys(d), values(d), time_col))
end



# Three possible outcomes: Dataset, Vector{Dataset}, or Dict{Symbol, Vector{Dataset}}
