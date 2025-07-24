"""
    EnerginetAPI

API client structure for interacting with the Energinet Data Service API.

# Fields
- `baseurl::String`: Base URL for the API (e.g., "https://api.energidataservice.dk")
- `timeout::Int`: Request timeout in seconds
- `headers::Dict{String, String}`: HTTP headers to include with requests

# Examples
```julia
# Create with default settings
api = EnerginetAPI()

# Create with custom settings
api = EnerginetAPI("https://api.energidataservice.dk", 60, Dict("User-Agent" => "MyApp"))
```

See also: [`api_request`](@ref), [`get_datasets`](@ref)
"""
struct EnerginetAPI
    baseurl::String
    timeout::Int
    headers::Dict{String, String}
end

"""
    EnerginetAPI()

Create an EnerginetAPI client with default configuration.

Uses the global `_energinet_api` configuration dictionary for default values.

# Returns
- `EnerginetAPI`: Configured API client instance

# Examples
```julia
api = EnerginetAPI()
datasets = get_datasets(api)
```
"""
EnerginetAPI() = EnerginetAPI(
    _energinet_api[:baseurl],
    _energinet_api[:timeout],
    _energinet_api[:headers],
)

"""
    api_request(api::EnerginetAPI, endpoint::String; query_params::Dict=Dict())

Make an HTTP GET request to the Energinet API.

# Arguments
- `api::EnerginetAPI`: API client instance
- `endpoint::String`: API endpoint path (e.g., "meta/Dataset" or "dataset/ElspotPrices")
- `query_params::Dict`: Optional query parameters to include in the request

# Returns
- `Dict`: Parsed JSON response from the API

# Throws
- `HTTP.ExceptionsError`: If the HTTP request fails
- `JSON.ParserError`: If the response cannot be parsed as JSON
- `ErrorException`: If the API returns a non-200 status code

# Examples
```julia
api = EnerginetAPI()

# Simple request
data = api_request(api, "meta/Dataset")

# Request with query parameters
params = Dict("limit" => "10", "start" => "2025-01-01")
data = api_request(api, "dataset/ElspotPrices", query_params=params)
```

# Notes
- Automatically includes configured headers and timeout
- Logs errors with context information before re-throwing
- Uses HTTP.jl's built-in query parameter handling for proper URL encoding
"""
function api_request(api::EnerginetAPI, endpoint::String; query_params::Dict=Dict())
    url = joinpath(api.baseurl, endpoint)
    
    try
        response = HTTP.get(url, 
            headers=api.headers,
            query=query_params,
            readtimeout=api.timeout
        )
        
        if response.status == 200
            return JSON.parse(String(response.body))
        else
            error("API request failed with status $(response.status)")
        end
    catch e
        @error "API request failed" endpoint=endpoint exception=e
        rethrow(e)
    end
end


"""
    get_datasets(api::EnerginetAPI; pathdatasets=joinpath("meta", "Dataset"), include_discontinued::Bool=false)::Vector{Dataset}

Retrieve all available datasets from the Energinet API.

# Arguments
- `api::EnerginetAPI`: API client instance
- `pathdatasets`: API endpoint path for dataset metadata (default: "meta/Dataset")
- `include_discontinued::Bool`: Whether to include discontinued datasets (default: false)

# Returns
- `Vector{Dataset}`: Array of Dataset objects representing available datasets

# Examples
```julia
api = EnerginetAPI()

# Get all active datasets
datasets = get_datasets(api)

# Include discontinued datasets
all_datasets = get_datasets(api, include_discontinued=true)

# Use custom endpoint
custom_datasets = get_datasets(api, pathdatasets="custom/path")
```

# Notes
- Filters out datasets with "discontinued" in the title by default
- Skips datasets that fail to parse rather than throwing an error
- Issues warnings for datasets that cannot be parsed
- Returns empty vector if no valid datasets are found

See also: [`Dataset`](@ref), [`api_request`](@ref)
"""
function get_datasets(api::EnerginetAPI; pathdatasets=joinpath("meta", "Dataset"), include_discontinued::Bool=false)::Vector{Dataset}
    data = api_request(api, pathdatasets)
    
    datasets = Dataset[]
    
    for item in data
        try
            # Filter discontinued datasets if requested
            if (
                 !include_discontinued 
                 && haskey(item, "title") 
                 && occursin(r"discontinued"i, item["title"])
               )
                continue
            end
            
            dataset = Dataset(item)
            push!(datasets, dataset)
        catch e
            @warn "Failed to parse dataset" item=item exception=e name=item["datasetName"]
            continue  # Skip invalid datasets rather than failing completely
        end
    end
    
    return datasets
end
