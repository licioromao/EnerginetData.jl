"""
    Dataset

Represents a dataset available from the Energinet Data Service API.

# Fields
- `title::String`: Human-readable title of the dataset
- `description::String`: Detailed description of the dataset contents
- `lastupdated::Union{DateTime, Nothing}`: When the dataset was last updated (optional)
- `name::String`: Internal dataset name used for API requests
- `id::Union{Int, Nothing}`: Unique dataset identifier (optional)
- `_api::Union{EnerginetAPI, Nothing}`: Associated API client for data fetching (private)
- `columns::Union{Vector{String}, Nothing}`: Available column names in the dataset (optional)

# Examples
```julia
# Create from API response dictionary
api_data = Dict("title" => "Elspot Prices", "description" => "...", "datasetName" => "ElspotPrices")
dataset = Dataset(api_data)

# Access dataset properties
println(title(dataset))
println(name(dataset))
```

# Notes
- Automatically creates an associated API client for data fetching
- Attempts to discover available columns by fetching a sample record
- Optional fields may be `nothing` if not available in the source data

See also: [`title`](@ref), [`name`](@ref), [`api`](@ref), [`EnerginetAPI`](@ref)
"""
struct Dataset 
    title::String
    description::String
    lastupdated::Union{DateTime, Nothing}  # Make optional
    name::String
    id::Union{Int, Nothing}  # Make optional
    _api::Union{EnerginetAPI, Nothing} 
    columns::Union{Vector{String}, Nothing}  # Optional field for columns
end

"""
    title(d::Dataset)

Get the human-readable title of a dataset.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `String`: The dataset title

# Examples
```julia
dataset_title = title(dataset)
println("Dataset: \$dataset_title")
```
"""
title(d::Dataset) = d.title

"""
    description(d::Dataset)

Get the detailed description of a dataset.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `String`: The dataset description

# Examples
```julia
info = description(dataset)
println("Description: \$info")
```
"""
description(d::Dataset) = d.description

"""
    lastupdated(d::Dataset)

Get the last update timestamp of a dataset.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `Union{DateTime, Nothing}`: Last update time, or `nothing` if not available

# Examples
```julia
last_update = lastupdated(dataset)
if !isnothing(last_update)
    println("Last updated: \$last_update")
end
```
"""
lastupdated(d::Dataset) = d.lastupdated

"""
    name(d::Dataset)

Get the internal API name of a dataset used for data requests.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `String`: The dataset's API name

# Examples
```julia
api_name = name(dataset)  # e.g., "ElspotPrices"
```

# Notes
- This is the identifier used in API endpoints like "dataset/ElspotPrices"
"""
name(d::Dataset) = d.name

"""
    id(d::Dataset)

Get the unique identifier of a dataset.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `Union{Int, Nothing}`: Dataset ID, or `nothing` if not available

# Examples
```julia
dataset_id = id(dataset)
if !isnothing(dataset_id)
    println("Dataset ID: \$dataset_id")
end
```
"""
id(d::Dataset) = d.id

"""
    api(d::Dataset)

Get the associated API client for a dataset.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `Union{EnerginetAPI, Nothing}`: Associated API client, or `nothing` if not available

# Examples
```julia
client = api(dataset)
if !isnothing(client)
    # Use client for custom API requests
end
```

# Notes
- Returns the private `_api` field
- Used internally for data fetching operations
"""
api(d::Dataset) = d._api

"""
    columns(d::Dataset)

Get the available column names for a dataset.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `Union{Vector{String}, Nothing}`: Vector of column names, or `nothing` if not available

# Examples
```julia
cols = columns(dataset)
if !isnothing(cols)
    println("Available columns: ", join(cols, ", "))
end
```

# Notes
- Column names are discovered automatically when the Dataset is created
- Returns `nothing` if column discovery failed or dataset has no data
- Useful for understanding the structure of the dataset before fetching data
"""
columns(d::Dataset) = d.columns

# Custom date formatting functions
"""
    lastupdated_readable(d::Dataset)

Format the last updated timestamp in a human-readable format.

# Arguments
- `d::Dataset`: The dataset object

# Returns
- `String`: Formatted date string in "dd/mm/yyyy at HH:MM" format

# Throws
- `MethodError`: If the dataset's `lastupdated` field is `nothing`

# Examples
```julia
readable_date = lastupdated_readable(dataset)
println("Last updated: \$readable_date")  # "Last updated: 24/07/2025 at 14:30"
```

# Notes
- Only works if the dataset has a valid `lastupdated` timestamp
- Format is European-style: day/month/year at hour:minute
"""
lastupdated_readable(d::Dataset) = Dates.format(d.lastupdated, "dd/mm/yyyy at HH:MM")

"""
    Dataset(d::Dict{String, Any})

Construct a Dataset object from an API response dictionary.

# Arguments
- `d::Dict{String, Any}`: Dictionary containing dataset metadata from the API

# Returns
- `Dataset`: Fully initialized dataset object with API client and column information

# Required Fields in Dictionary
- `"title"`: Dataset title
- `"description"`: Dataset description  
- `"datasetName"`: Internal API name for the dataset

# Optional Fields in Dictionary
- `"lastUpdate"`: Last update timestamp (various formats supported)
- `"datasetId"`: Unique dataset identifier (string or number)

# Examples
```julia
# From API response
api_data = Dict(
    "title" => "Elspot Prices",
    "description" => "Hourly electricity spot prices",
    "datasetName" => "ElspotPrices",
    "lastUpdate" => "2025-07-24T14:30:00Z",
    "datasetId" => 123
)
dataset = Dataset(api_data)
```

# Behavior
- Validates required fields and throws error if missing
- Attempts to parse dates in multiple formats with fallback to `nothing`
- Creates an associated API client for data fetching
- Discovers available columns by fetching a sample record
- Logs warnings for unparseable optional fields rather than failing

# Throws
- `ErrorException`: If required fields are missing from the dictionary

# Notes
- Automatically configures API endpoint based on dataset name
- Column discovery may fail silently if dataset has no data
- Uses global `_energinet_api` configuration for API client setup

See also: [`_parse_datetime`](@ref), [`EnerginetAPI`](@ref), [`_fetch_api_data`](@ref)
"""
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
                _parse_datetime(d["lastUpdate"])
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

    println(api)
    columns = _fetch_api_data(api; limit=1)[1] |> keys |> collect
    # columns = nothing
    
    return Dataset(title, description, lastupdated, name, id, api, columns)
end

