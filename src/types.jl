"""
    Dataset

Represents a dataset from Energinet Data Service API with metadata and column information.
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
"""
title(d::Dataset) = d.title

"""
    description(d::Dataset)

Get the detailed description of a dataset.
"""
description(d::Dataset) = d.description

"""
    lastupdated(d::Dataset)

Get the last update timestamp of a dataset (may be `nothing`).
"""
lastupdated(d::Dataset) = d.lastupdated

"""
    name(d::Dataset)

Get the internal API name used for data requests.
"""
name(d::Dataset) = d.name

"""
    id(d::Dataset)

Get the unique identifier of a dataset (may be `nothing`).
"""
id(d::Dataset) = d.id

"""
    api(d::Dataset)

Get the associated API client for the dataset.
"""
api(d::Dataset) = d._api

"""
    columns(d::Dataset)

Get the available column names for the dataset (may be `nothing`).
"""
columns(d::Dataset) = d.columns

# Custom date formatting functions
"""
    lastupdated_readable(d::Dataset)

Format the last updated timestamp in human-readable format (dd/mm/yyyy at HH:MM).
"""
lastupdated_readable(d::Dataset) = Dates.format(d.lastupdated, "dd/mm/yyyy at HH:MM")

"""
    Dataset(d::Dict{String, Any})

Construct Dataset from API response dictionary. Automatically sets up API client and discovers columns.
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

    columns = _fetch_api_data(api; limit=1)[1] |> keys |> collect
    # columns = nothing
    
    return Dataset(title, description, lastupdated, name, id, api, columns)
end

# TODO: Need to parse date strings 


# struct OptionAPI
#     start_day::Union{String, Date}
#     end_day::Date
#     columns::String
#     filter::
#     sort::Pair{String, String}
#     offset::Int
#     limit::Int
# end

