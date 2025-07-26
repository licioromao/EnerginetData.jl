using Revise
using JSON
using EnerginetData
using Plots, TSFrames

frequency_datasets = Dict(
    :FCR => ["FcrDK1", "FcrNdDK2", "FcrReservesDK1", "FcrReservesDK2"],
    :aFRR => ["AfrrActivatedAutomatic", "AfrrEnergyActivated", "AfrrReservesDK1", "AfrrReservesNordic"],
    :FRR => ["FFRdemandDK2", "FFRDK2", "FFRpurchasedDK2"],
    :mFRR => ["mFRRCapacityMarket", "MfrrCapacityMarketExtra", "MfrrReservesDK1", "MfrrReservesDK2"]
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


# # Set PlotlyJS backend for interactive plots in VSCode
# Plots.plotlyjs()

_api = EnerginetData.EnerginetAPI()
# r = EnerginetData.get_datasets(_api, frequency_datasets[:FCR]; include_discontinued=true)

# r₂ = EnerginetData.get_datasets(_api, frequency_datasets; include_discontinued=true)

r₃ = EnerginetData.get_datasets(_api, interesting_datates; include_discontinued=true)

# r₃ = EnerginetData.get_datasets(_api, "DayAheadPrices"; include_discontinued=true)



# d = EnerginetData.get_datasets(_api, include_discontinued=false)

# ex = EnerginetData._fetch_api_data_timeseries(
#     d[2]; 
#     Dict(
#         :limit=>10000,
#         :filter=>"{\"PriceArea\": [\"DK1\"]}",
#         :columns=>"$(d[2].columns[4]),$(d[2].columns[5]),HourDK,PriceArea"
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
