########################################################
#   Electricity Consumption dataset types
#   All subtypes of ElectricityConsumptionDatasetType / ElectricityConsumptionResponseAPI
########################################################

# ── Dataset dispatch tags ────────────────────────────────────────────────────

struct ConsumptionGridAreaHour              <: ElectricityConsumptionDatasetType end
struct ConsumptionConsumerCategoryHour      <: ElectricityConsumptionDatasetType end
struct ConsumptionConsumerCategoryMonth     <: ElectricityConsumptionDatasetType end
struct PrivateConsumptionHeatingHour        <: ElectricityConsumptionDatasetType end
struct PrivateConsumptionHeatingMonth       <: ElectricityConsumptionDatasetType end
struct PrivateConsumptionHeatingNationalHour <: ElectricityConsumptionDatasetType end
struct ConsumptionDK3619IndustryHour        <: ElectricityConsumptionDatasetType end
struct ConsumptionDK10IndustryYear          <: ElectricityConsumptionDatasetType end

# ── Response structs ─────────────────────────────────────────────────────────

"""
Hourly consumption by grid area and price area.
Dimension columns: `grid_areas`, `company_names`, `hour_blocks`.
Numeric column: `ConsumptionkWh`.
"""
struct ConsumptionGridAreaHourResponseAPI <: ElectricityConsumptionResponseAPI
    bidding_zone  :: String
    unit          :: String
    grid_areas    :: Vector{Union{String, Missing}}
    company_names :: Vector{Union{String, Missing}}
    hour_blocks   :: Vector{Union{String, Missing}}
    quantity      :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date    :: DateTime
    end_date      :: DateTime
    resolution    :: Period
end

function Base.:*(a::ConsumptionGridAreaHourResponseAPI, b::ConsumptionGridAreaHourResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionGridAreaHourResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.grid_areas, b.grid_areas),
        vcat(a.company_names, b.company_names),
        vcat(a.hour_blocks, b.hour_blocks),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionGridAreaHourResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionGridAreaHourResponseAPI, i::Int)
    return (;
        grid_area    = r.grid_areas[i],
        company_name = r.company_names[i],
        hour_block   = r.hour_blocks[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly consumption by consumer category and region.
Dimension columns: `region_names`, `consumer_cats3`, `consumer_cats2`.
Numeric column: `ConsumptionkWh`.
"""
struct ConsumptionConsumerCategoryHourResponseAPI <: ElectricityConsumptionResponseAPI
    bidding_zone   :: String
    unit           :: String
    region_names   :: Vector{Union{String, Missing}}
    consumer_cats3 :: Vector{Union{String, Missing}}
    consumer_cats2 :: Vector{Union{String, Missing}}
    quantity       :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date     :: DateTime
    end_date       :: DateTime
    resolution     :: Period
end

function Base.:*(a::ConsumptionConsumerCategoryHourResponseAPI, b::ConsumptionConsumerCategoryHourResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionConsumerCategoryHourResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.region_names, b.region_names),
        vcat(a.consumer_cats3, b.consumer_cats3),
        vcat(a.consumer_cats2, b.consumer_cats2),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionConsumerCategoryHourResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionConsumerCategoryHourResponseAPI, i::Int)
    return (;
        region_name   = r.region_names[i],
        consumer_cat3 = r.consumer_cats3[i],
        consumer_cat2 = r.consumer_cats2[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Monthly consumption by consumer category and region.
Dimension columns: `region_names`, `consumer_cats3`, `consumer_cats2`.
Numeric column: `Consumption_MWh`.
"""
struct ConsumptionConsumerCategoryMonthResponseAPI <: ElectricityConsumptionResponseAPI
    bidding_zone   :: String
    unit           :: String
    region_names   :: Vector{Union{String, Missing}}
    consumer_cats3 :: Vector{Union{String, Missing}}
    consumer_cats2 :: Vector{Union{String, Missing}}
    quantity       :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date     :: DateTime
    end_date       :: DateTime
    resolution     :: Period
end

function Base.:*(a::ConsumptionConsumerCategoryMonthResponseAPI, b::ConsumptionConsumerCategoryMonthResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionConsumerCategoryMonthResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.region_names, b.region_names),
        vcat(a.consumer_cats3, b.consumer_cats3),
        vcat(a.consumer_cats2, b.consumer_cats2),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionConsumerCategoryMonthResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionConsumerCategoryMonthResponseAPI, i::Int)
    return (;
        region_name   = r.region_names[i],
        consumer_cat3 = r.consumer_cats3[i],
        consumer_cat2 = r.consumer_cats2[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly private consumption by municipality, housing and heating category.
Dimension columns: `municipality_codes`, `municipalities`, `region_names`,
`housing_categories`, `heating_categories`.
Numeric column: `ConsumptionkWh`.
"""
struct PrivateConsumptionHeatingHourResponseAPI <: ElectricityConsumptionResponseAPI
    bidding_zone        :: String
    unit                :: String
    municipality_codes  :: Vector{Union{Int64, Missing}}
    municipalities      :: Vector{Union{String, Missing}}
    region_names        :: Vector{Union{String, Missing}}
    housing_categories  :: Vector{Union{String, Missing}}
    heating_categories  :: Vector{Union{String, Missing}}
    quantity            :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date          :: DateTime
    end_date            :: DateTime
    resolution          :: Period
end

function Base.:*(a::PrivateConsumptionHeatingHourResponseAPI, b::PrivateConsumptionHeatingHourResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return PrivateConsumptionHeatingHourResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.municipality_codes, b.municipality_codes),
        vcat(a.municipalities, b.municipalities),
        vcat(a.region_names, b.region_names),
        vcat(a.housing_categories, b.housing_categories),
        vcat(a.heating_categories, b.heating_categories),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::PrivateConsumptionHeatingHourResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::PrivateConsumptionHeatingHourResponseAPI, i::Int)
    return (;
        municipality_code = r.municipality_codes[i],
        municipality      = r.municipalities[i],
        region_name       = r.region_names[i],
        housing_category  = r.housing_categories[i],
        heating_category  = r.heating_categories[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Monthly private consumption by municipality, housing and heating category.
Dimension columns: `municipality_codes`, `municipalities`, `region_names`,
`housing_categories`, `heating_categories`.
Numeric column: `ConsumptionkWh`.
"""
struct PrivateConsumptionHeatingMonthResponseAPI <: ElectricityConsumptionResponseAPI
    bidding_zone        :: String
    unit                :: String
    municipality_codes  :: Vector{Union{Int64, Missing}}
    municipalities      :: Vector{Union{String, Missing}}
    region_names        :: Vector{Union{String, Missing}}
    housing_categories  :: Vector{Union{String, Missing}}
    heating_categories  :: Vector{Union{String, Missing}}
    quantity            :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date          :: DateTime
    end_date            :: DateTime
    resolution          :: Period
end

function Base.:*(a::PrivateConsumptionHeatingMonthResponseAPI, b::PrivateConsumptionHeatingMonthResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return PrivateConsumptionHeatingMonthResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.municipality_codes, b.municipality_codes),
        vcat(a.municipalities, b.municipalities),
        vcat(a.region_names, b.region_names),
        vcat(a.housing_categories, b.housing_categories),
        vcat(a.heating_categories, b.heating_categories),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::PrivateConsumptionHeatingMonthResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::PrivateConsumptionHeatingMonthResponseAPI, i::Int)
    return (;
        municipality_code = r.municipality_codes[i],
        municipality      = r.municipalities[i],
        region_name       = r.region_names[i],
        housing_category  = r.housing_categories[i],
        heating_category  = r.heating_categories[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly national private consumption by housing and heating category.
Dimension columns: `housing_categories`, `heating_categories`.
Numeric column: `ConsumptionkWh`.
"""
struct PrivateConsumptionHeatingNationalHourResponseAPI <: ElectricityConsumptionResponseAPI
    unit               :: String
    housing_categories :: Vector{Union{String, Missing}}
    heating_categories :: Vector{Union{String, Missing}}
    quantity           :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date         :: DateTime
    end_date           :: DateTime
    resolution         :: Period
end

function Base.:*(a::PrivateConsumptionHeatingNationalHourResponseAPI, b::PrivateConsumptionHeatingNationalHourResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return PrivateConsumptionHeatingNationalHourResponseAPI(
        a.unit,
        vcat(a.housing_categories, b.housing_categories),
        vcat(a.heating_categories, b.heating_categories),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::PrivateConsumptionHeatingNationalHourResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::PrivateConsumptionHeatingNationalHourResponseAPI, i::Int)
    return (;
        housing_category = r.housing_categories[i],
        heating_category = r.heating_categories[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Hourly consumption by DK36/DK19 industry code (national).
Dimension columns: `dk36_codes`, `dk36_titles`, `dk19_codes`, `dk19_titles`.
Numeric column: `Consumption_MWh`.
"""
struct ConsumptionDK3619IndustryHourResponseAPI <: ElectricityConsumptionResponseAPI
    unit        :: String
    dk36_codes  :: Vector{Union{String, Missing}}
    dk36_titles :: Vector{Union{String, Missing}}
    dk19_codes  :: Vector{Union{String, Missing}}
    dk19_titles :: Vector{Union{String, Missing}}
    quantity    :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date  :: DateTime
    end_date    :: DateTime
    resolution  :: Period
end

function Base.:*(a::ConsumptionDK3619IndustryHourResponseAPI, b::ConsumptionDK3619IndustryHourResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionDK3619IndustryHourResponseAPI(
        a.unit,
        vcat(a.dk36_codes, b.dk36_codes),
        vcat(a.dk36_titles, b.dk36_titles),
        vcat(a.dk19_codes, b.dk19_codes),
        vcat(a.dk19_titles, b.dk19_titles),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionDK3619IndustryHourResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionDK3619IndustryHourResponseAPI, i::Int)
    return (;
        dk36_code  = r.dk36_codes[i],
        dk36_title = r.dk36_titles[i],
        dk19_code  = r.dk19_codes[i],
        dk19_title = r.dk19_titles[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end

"""
Annual consumption by region and DK10 industry code.
Dimension columns: `region_names`, `dk10_codes`, `dk10_titles`.
Numeric column: `ConsumptionkWh`.
"""
struct ConsumptionDK10IndustryYearResponseAPI <: ElectricityConsumptionResponseAPI
    bidding_zone :: String
    unit         :: String
    region_names :: Vector{Union{String, Missing}}
    dk10_codes   :: Vector{Union{Int64, Missing}}
    dk10_titles  :: Vector{Union{String, Missing}}
    quantity     :: Dict{Symbol, Vector{Union{Float64, Missing}}}
    start_date   :: DateTime
    end_date     :: DateTime
    resolution   :: Period
end

function Base.:*(a::ConsumptionDK10IndustryYearResponseAPI, b::ConsumptionDK10IndustryYearResponseAPI)
    merged = Dict(k => vcat(a.quantity[k], b.quantity[k]) for k in keys(a.quantity))
    return ConsumptionDK10IndustryYearResponseAPI(
        a.bidding_zone, a.unit,
        vcat(a.region_names, b.region_names),
        vcat(a.dk10_codes, b.dk10_codes),
        vcat(a.dk10_titles, b.dk10_titles),
        merged, a.start_date, b.end_date, a.resolution,
    )
end

function Base.length(r::ConsumptionDK10IndustryYearResponseAPI)
    isempty(r.quantity) && return 0
    return length(first(values(r.quantity)))
end

function Base.getindex(r::ConsumptionDK10IndustryYearResponseAPI, i::Int)
    return (;
        region_name = r.region_names[i],
        dk10_code   = r.dk10_codes[i],
        dk10_title  = r.dk10_titles[i],
        (k => v[i] for (k, v) in r.quantity)...,
    )
end
