using Revise
using JSON
using EnerginetData
using Plots, TSFrames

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
rp = EnerginetData.get_datasets(_api, frequency_datasets; include_discontinued=false) 

tmp = 0
for (k, v) in rp
    global tmp += count(x -> "PriceArea" in EnerginetData.columns(x), v)
end







# r = EnerginetData.get_datasets(_api, "AfrrEnergyActivated"; include_discontinued=true)
# r₁ = EnerginetData.get_datasets(_api, frequency_datasets[:aFRR]; include_discontinued=false)
# r₂ = EnerginetData.get_datasets(_api, frequency_datasets; include_discontinued=true)

# d = EnerginetData._fetch_api_data_timeseries(r; 
#     time_col=:ActivationTime,
#     limit=100 
#     # filter="{\"PriceArea\": [\"DK1\"]}"
#     # columns="$(r.columns[1]),$(r.columns[3]),PriceArea"
# )

# d₁ = EnerginetData._fetch_api_data_timeseries(r₁; 
#     time_col=[:ActivationTime, :HourDK],
#     limit=100 
#     # filter="{\"PriceArea\": [\"DK1\"]}"
#     # columns="$(r₁.columns[1]),$(r₁.columns[3]),PriceArea"
# )
    
# d₂ = EnerginetData._fetch_api_data_timeseries(r₂; 
#     time_col=tmp_dic,
#     limit=1000 
#     # filter="{\"PriceArea\": [\"DK1\"]}"
#     # columns="$(r₂.columns[1]),$(r₂.columns[3]),PriceArea"
# )

# ex = EnerginetData._fetch_api_data_timeseries(
#     d[:aFRR][1]; 
#     Dict(
#         :limit=>100,
#         :filter=>"{\"PriceArea\": [\"DK1\"]}",
#         :columns=>"$(d[:aFRR][1].columns[4]),$(d[:aFRR][1].columns[5]),HourDK,PriceArea"
#     )...
# )

# # Plot the time series data
# p1 = plot(ex, [:aFRR_UpPurchased, :aFRR_DownPurchased], 
#           title="aFRR Up Purchased Power (DK1)", 
#           labels=["Up Purchased", "Down Purchased"],
#           xlabel="Time", 
#           ylabel="Power (MW)",
#           linewidth=1.5,
#           color=[:blue, :red])

# display(p1)
# # gui(p1)




nothing
