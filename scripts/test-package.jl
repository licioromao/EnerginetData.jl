using Revise
using JSON
using EnerginetData
using TSFrames
using Dates
# using PGFPlots
# using PGFPlotsX
using Plots

# Nordic areas
_bidding_zones = [
    "DK1", "DK2",
    "SE1", "SE2", "SE3", "SE4",
    "NO1", "NO2", "NO3", "NO4", "NO5",
    "FI", "DE/LU", "GB"
]

# Intersting datasets for testing
frequency_datasets = Dict(
    :FCR => ["FcrDK1", "FcrNdDK2", "FcrReservesDK1", "FcrReservesDK2"],
    :aFRR => ["AfrrActivatedAutomatic", "AfrrEnergyActivated", "AfrrReservesDK1", "AfrrReservesNordic"],
    :FRR => ["FFRdemandDK2", "FFRDK2", "FFRpurchasedDK2"],
    :mFRR => ["mFRRCapacityMarket", "MfrrCapacityMarketExtra", "MfrrReservesDK1", "MfrrReservesDK2"]
)

tmp_dic = Dict(
    :aFRR => [:HourDK,:ActivationTime,:HourDK,:HourDK],
    :FCR => [:HourDK,:HourDK,:HourDK,:HourDK],
    :FRR => [:HourDK,:HourDK,:HourDK],
    :mFRR => [:HourDK,:HourDK,:HourDK,:HourDK]
)

interesting_datates = Dict(
    :electricityPrices => ["Elspotprices", "DatahubPricelist"],
    :electricityConsumption => ["ConsumptionPerGridarea", "DeclarationTransmissionGridmix"],
    :electricityAgents => ["ElectricityProdex5MinRealtime", "ElectricitySuppliersPerGridarea"],
    :forecasts => ["Forecasts_5Min", "Forecasts_Hour"],
    :gridCapacity => ["GridCapacityMapDSO", "GridCapacityMapTSO"],
    :gridPrice => ["ImbalancePrice", "ElectricityBalanceNonv"],
    :miscellaneous => ["PowerSystemRightNow", "PowerSupplierChangePerGridarea", "RealtimeMarket", "RegulatingBalancePowerdata", "Transmissionlines"]
)

# Test code
_api = EnerginetData.EnerginetAPI()
rp = EnerginetData.get_datasets(_api, "AfrrReservesNordic"; include_discontinued=true) 
   
d₂ = EnerginetData._fetch_api_data_timeseries(rp; 
    time_col=:HourDK,
    limit=100000, 
    filter="{\"PriceArea\": [\"DK1\"]}"
    # columns="$(r₂.columns[1]),$(r₂.columns[3]),PriceArea"
)

plot(d₂[:, [:Index, :aFRR_DownPurchased, :aFRR_UpPurchased]],
    linewidth=2.0
)


# @pgf Axis(
#     {
#         xlabel=raw"HourDK",
#         ylabel="Value"
#     },
#     Plot(
#         Table(DataFrame(d₂[:,[:Index, :aFRR_DownPurchased]]))
#         # d₂[:,"aFRR_DownPurchased"]
#     )
# )


# plot(d₂, :HourDK, :PriceArea, :Value; 
#     title="AfrrReservesNordic - PriceArea",
#     xlabel="HourDK", ylabel="Value",
#     legend=true, grid=true,
#     style=:line
# )

# TODO: Check whether I will decide to include this

# function _parse_iso8601_datetime(dt_str::String)::DateTime
#     # Parse ISO 8601 datetime string
#     try
#         exp = r"P(\d*)Y(\d*)M(\d*)DT(\d*)H(\d*)M(\d*)S"
#         tmp = match(exp, dt_str).captures
#         year = parse(Int, tmp[1])
#         month = parse(Int, tmp[2])
#         day = parse(Int, tmp[3])
#         hour = parse(Int, tmp[4])
#         minute = parse(Int, tmp[5])
#         second = parse(Int, tmp[6])

#         return DateTime(year, month, day, hour, minute, second)
#         # return DateTime(year, month, day, hour, minute, second)
#     catch e
#         @warn "Failed to parse ISO 8601 datetime: $dt_str" exception=e
#         return nothing
#     end
# end



nothing
