using HTTP
using JSON
using Dates

import Base: joinpath

_energinet_api = Dict(
    :baseurl => "https://api.energidataservice.dk",
    :timeout => 30,  # 30 second timeout
    :headers => Dict("Accept" => "application/json", "User-Agent" => "EnerginetData.jl"),
)

# API Client Structure
struct EnerginetAPI
    baseurl::String
    timeout::Int
    headers::Dict{String, String}
end

# Default constructor
EnerginetAPI() = EnerginetAPI(
    _energinet_api[:baseurl],
    _energinet_api[:timeout],
    _energinet_api[:headers],
)

# API request function with error handling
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

# Specific function for getting datasets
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
            @warn "Failed to parse dataset" item=item exception=e
            continue  # Skip invalid datasets rather than failing completely
        end
    end
    
    return datasets
end

# # Usage example
# api = EnerginetAPI()
# # datasets = get_datasets(api, include_discontinued=false)

struct Dataset 
    title::String
    description::String
    lastupdated::Union{DateTime, Nothing}  # Make optional
    name::String
    id::Union{Int, Nothing}  # Make optional
    _api::Union{EnerginetAPI, Nothing} 
    columns::Union{Vector{String}, Nothing}  # Optional field for columns
end

title(d::Dataset) = d.title
description(d::Dataset) = d.description
lastupdated(d::Dataset) = d.lastupdated
name(d::Dataset) = d.name
id(d::Dataset) = d.id
api(d::Dataset) = d._api

# Custom date formatting functions
lastupdated_readable(d::Dataset) = Dates.format(d.lastupdated, "dd/mm/yyyy at HH:MM")

function Dataset(d::Dict{String, Any}) 
    # Required fields
    required_fields = ["title", "description", "datasetName"]
    
    # Check required fields exist
    missing_fields = filter(field -> !haskey(d, field), required_fields)
    if !isempty(missing_fields)
        error("Missing required fields: $missing_fields")
    end
    
    # Parse required fields
    title = d["title"]
    description = d["description"] 
    name = d["datasetName"]
    
    # Parse optional fields with defaults/error handling
    lastupdated = if haskey(d, "lastUpdate") && !isnothing(d["lastUpdate"])
        try
            # Try multiple date formats
            if isa(d["lastUpdate"], String)
                parse_datetime(d["lastUpdate"])
            else
                nothing
            end
        catch e
            @warn "Could not parse lastUpdate: $(d["lastUpdate"])" exception=e
            nothing
        end
    else
        nothing
    end
    
    id = if haskey(d, "datasetId") && !isnothing(d["datasetId"])
        try
            if isa(d["datasetId"], Number)
                Int(d["datasetId"])
            elseif isa(d["datasetId"], String)
                parse(Int, d["datasetId"])
            else
                nothing
            end
        catch e
            @warn "Could not parse datasetId: $(d["datasetId"])" exception=e
            nothing
        end
    else
        nothing
    end

    path_api = joinpath(_energinet_api[:baseurl], "dataset", name)
    api = EnerginetAPI(path_api, _energinet_api[:timeout], _energinet_api[:headers])

    columns = _fetch_api_data(api; limit=1) |> keys |> collect
    # columns = nothing
    
    return Dataset(title, description, lastupdated, name, id, api, columns)
end

# Helper function for parsing multiple date formats
function parse_datetime(date_str::String)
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


#####


#####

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

function _fetch_api_data(d::Dataset; kwargs...)
    if isnothing(d._api)
        error("Dataset API is not initialized")
    end

    return _fetch_api_data(
        d._api; 
        kwargs...
    ) 
end

_api = EnerginetAPI()
d = get_datasets(_api, include_discontinued=false)

# tt = _fetch_api_data(
#         d[2]; 
#         Dict(
#             :limit=>10,
#             :start=>"StartOfMonth",
#             :end=>"Now",
#         )...
#     )
    
# # tt = _fetch_api_data(
# #         d[2]; 
# #         limit=100,
# #         start="StartOfMonth",
# #     )
    
