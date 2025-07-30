                """
    EnerginetAPI

API client for Energinet Data Service with base URL, timeout, and headers.
"""
struct EnerginetAPI
    baseurl::String
    timeout::Int
    headers::Dict{String, String}
end

"""
    EnerginetAPI()

Create EnerginetAPI client with default configuration.
"""
EnerginetAPI() = EnerginetAPI(
    _energinet_api[:baseurl],
    _energinet_api[:timeout],
    _energinet_api[:headers],
)

"""
    api_request(api::EnerginetAPI, endpoint::String; query_params::Dict=Dict())

Make HTTP GET request to Energinet API. Returns parsed JSON response.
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
    get_datasets(api::EnerginetAPI; pathdatasets=joinpath("meta", "Dataset"), include_discontinued::Bool=false)

Retrieve all available datasets from Energinet API.
Excludes discontinued datasets by default.
"""
function get_datasets(api::EnerginetAPI; pathdatasets=joinpath("meta", "Dataset"), kwargs...)::Vector{Dataset}
    data = api_request(api, pathdatasets)
    
    datasets = Dataset[]
    
    for item in data
        try
            name = item["datasetName"]
            dataset = get_datasets(api, name; kwargs...)
            push!(datasets, dataset)
        catch e
            @warn "Failed to parse dataset" item=item exception=e name=item["datasetName"]
            continue  # Skip invalid datasets rather than failing completely
        end
    end
    
    return datasets
end

"""
    get_datasets(api::EnerginetAPI, name::String; include_discontinued::Bool=false)

Retrieve specific dataset by name. Returns `nothing` if discontinued and not included.
"""
function get_datasets(api::EnerginetAPI, name::String; include_discontinued::Bool=false)::Union{Dataset, Nothing}
    endrequest = joinpath("meta", "Dataset", name)

    response = api_request(api, endrequest)
    if !include_discontinued && haskey(response, "title") && occursin(r"discontinued"i, response["title"])
        @warn "Dataset '$name' is discontinued and cannot be fetched. Returning nothing."
        return nothing
    end

    return Dataset(response)

end

"""
    get_datasets(api::EnerginetAPI, names::Vector{String})

Retrieve multiple datasets by names. Skips datasets that cannot be retrieved.
"""
function get_datasets(api::EnerginetAPI, names::Vector{String}; kwargs...)::Vector{Dataset}
    datasets = Dataset[]
    for name in names
        dataset = get_datasets(api, name; kwargs...)
        if !isnothing(dataset)
            push!(datasets, dataset)
        end
    end
    return datasets
end

"""
    get_datasets(api::EnerginetAPI, dic::Dict{Symbol, Vector{String}})

Retrieve grouped datasets by dictionary of names. Returns dictionary with same keys.
"""
function get_datasets(api::EnerginetAPI, dic::Dict{Symbol, Vector{String}}; kwargs...)::Dict{Symbol, Vector{Dataset}}
    datasets = Dict{Symbol, Vector{Dataset}}()
    for (key, value) in dic
        dataset = get_datasets(api, value; kwargs...)
        datasets[key] = dataset
    end
    return datasets
end