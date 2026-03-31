"""
    EnerginetAPI

HTTP client for the Energinet Data Service REST API.

# Fields
- `baseurl::String`: Base URL of the Energinet API.
- `timeout::Int`: Read timeout in seconds.
- `headers::Dict{String,String}`: HTTP headers sent with every request.

Construct via [`EnerginetAPI()`](@ref) rather than directly.
"""
struct EnerginetAPI
    baseurl :: String
    timeout :: Int
    headers :: Dict{String, String}
end

"""
    EnerginetAPI()

Construct an [`EnerginetAPI`](@ref) client with default configuration.
"""
EnerginetAPI() = EnerginetAPI(
    _energinet_api[:baseurl],
    _energinet_api[:timeout],
    _energinet_api[:headers],
)

"""
    _base_api_request(api::EnerginetAPI, path::String; query_params::Dict=Dict()) -> JSON3.Object

Perform a single GET request to `api.baseurl / path` and return the parsed JSON body.
Raises on non-200 status.
"""
function _base_api_request(api::EnerginetAPI, path::String; query_params::Dict=Dict())
    url = api.baseurl * "/" * path
    try
        response = HTTP.get(url,
            headers     = api.headers,
            query       = query_params,
            readtimeout = api.timeout,
        )
        if response.status == 200
            return JSON3.read(String(response.body))
        else
            error("API request failed with status $(response.status): $(String(response.body))")
        end
    catch e
        @error "API request failed" path=path exception=e
        rethrow(e)
    end
end

"""
    _paginate_request(api::EnerginetAPI, path::String; query_params::Dict=Dict(),
                      page_size::Int=_default_page_size) -> Vector

Fetch all pages from a paginated Energinet endpoint using offset-based pagination.
Concatenates the `records` arrays from each page and stops when a page returns
fewer records than `page_size`.
"""
function _paginate_request(
    api          :: EnerginetAPI,
    path         :: String;
    query_params :: Dict = Dict(),
    page_size    :: Int  = _default_page_size,
)
    all_records = Vector{Any}()
    offset = 0
    while true
        qp = merge(query_params, Dict(
            "limit"  => string(page_size),
            "offset" => string(offset),
        ))
        response = _base_api_request(api, path; query_params=qp)
        records  = response["records"]
        append!(all_records, records)
        length(records) < page_size && break
        offset += page_size
    end
    return all_records
end
