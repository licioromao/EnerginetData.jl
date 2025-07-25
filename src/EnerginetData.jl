module EnerginetData

using HTTP
using JSON
using Dates, TSFrames
using DataFrames


import Base: joinpath

_energinet_api = Dict(
    :baseurl => "https://api.energidataservice.dk",
    :timeout => 30,  # 30 second timeout
    :headers => Dict("Accept" => "application/json", "User-Agent" => "EnerginetData.jl"),
)

    # Include other source files
    include("api_funcs.jl")
    include("types.jl")
    include("aux.jl")

end