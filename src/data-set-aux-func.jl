"""
    _parse_capacity_market_records(records, ResponseType; currency=:EUR)

Shared parser for all capacity market datasets (aFRR, mFRR) that return the same
11-column schema: TimeUTC, TimeDK, PriceArea, Up/Down demand/procured/price (EUR+DKK).
`ResponseType` is the concrete `ResponseAPI` struct to construct.
`currency` selects EUR (default) or DKK price columns.
"""
function _parse_capacity_market_records(records, ::Type{R}; currency::Symbol=:EUR) where R
    cols = currency == :EUR ?
        [:UpPriceEUR, :DownPriceEUR, :DownDemandMW, :DownProcuredMW, :UpDemandMW, :UpProcuredMW] :
        [:UpPriceDKK, :DownPriceDKK, :DownDemandMW, :DownProcuredMW, :UpDemandMW, :UpProcuredMW]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return R("Unknown", "EUR/MW", quantity,
                 DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return R(
        get(records[1], "PriceArea", "Unknown"),
        "EUR/MW",
        quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),  # start_date (API returns newest-first)
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),  # end_date
        Hour(1),
    )
end

function _get_data(records, ::Type{<:AFRRCapacityMarket}; currency::Symbol=:EUR)
    return _parse_capacity_market_records(records, AFRRCapacityMarketResponseAPI; currency=currency)
end

function _get_data(records, ::Type{<:mFRRCapacityMarket}; currency::Symbol=:EUR)
    return _parse_capacity_market_records(records, mFRRCapacityMarketResponseAPI; currency=currency)
end

function _get_data(records, ::Type{<:MfrrCapacityMarketExtra}; currency::Symbol=:EUR)
    return _parse_capacity_market_records(records, MfrrCapacityMarketExtraResponseAPI; currency=currency)
end

function _get_data(records, ::Type{<:FcrDK1}; currency::Symbol=:EUR)
    cols = currency == :EUR ?
        [:FCRdomestic_MW, :FCRabroad_MW, :FCRcross_EUR, :FCRdk_EUR] :
        [:FCRdomestic_MW, :FCRabroad_MW, :FCRcross_DKK, :FCRdk_DKK]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return FcrDK1ResponseAPI("DK1", "mixed", quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return FcrDK1ResponseAPI(
        "DK1", "mixed", quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:FFRDK2}; currency::Symbol=:EUR)
    price_col = currency == :EUR ? :FFR_PriceEUR : :FFR_PriceDKK
    cols = [:FFR_DemandMW, :FFR_PurchasedMW, price_col]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return FFRDK2ResponseAPI("DK2", "mixed", quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return FFRDK2ResponseAPI(
        "DK2", "mixed", quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:FFRDemandDK2}; currency::Symbol=:EUR)
    cols = [:ffrupdemandd0, :ffrupdemandd1, :ffrupdemandd2, :ffrupdemandd3,
            :ffrupdemandd4, :ffrupdemandd5, :ffrupdemandd6, :ffrupdemandd7]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return FFRDemandDK2ResponseAPI("DK2", "MW", quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return FFRDemandDK2ResponseAPI(
        "DK2", "MW", quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:InertiaNordicSyncharea}; currency::Symbol=:EUR)
    cols = [:InertiaNordicGWs, :InertiaDK2GWs, :InertiaNOGWs, :InertiaSEGWs, :InertiaFIGWs]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return InertiaNordicSynchareaResponseAPI("Nordic", "GWs", quantity,
                                                  DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return InertiaNordicSynchareaResponseAPI(
        "Nordic", "GWs", quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:ImbalancePrice}; currency::Symbol=:EUR)
    price_cols = currency == :EUR ?
        [:ImbalancePriceEUR, :aFRRVWAUpEUR, :aFRRVWADownEUR,
         :mFRRMarginalPriceUpEUR, :mFRRMarginalPriceDownEUR] :
        [:ImbalancePriceDKK, :aFRRVWAUpDKK, :aFRRVWADownDKK,
         :mFRRMarginalPriceUpDKK, :mFRRMarginalPriceDownDKK]
    cols = [:SatisfiedDemand, :SpotPriceEUR, :DominatingDirection,
            :aFRRUpMW, :aFRRDownMW, price_cols...]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return ImbalancePriceResponseAPI("Unknown", "mixed", quantity,
                                         DateTime(0), DateTime(0), Minute(15))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ImbalancePriceResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "mixed", quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Minute(15),
    )
end

function _get_data(records, ::Type{<:MfrrEnergyActivationMarket}; currency::Symbol=:EUR)
    # Only EUR prices available; currency kwarg accepted for API consistency
    cols = [:mFRRSAUpReqMW, :mFRRSAUpEUR, :mFRRSADownReqMW, :mFRRSADownEUR,
            :mFRRDAUpMW, :mFRRDAUpEUR, :mFRRDADownMW, :mFRRDADownEUR,
            :TotalmFRRUpMW, :TotalmFRRDownMW,
            :mFRROfferedUpMW, :mFRROfferedDownMW,
            :mFRRLocalUpMW, :mFRRLocalDownMW,
            :mFRRSpecialUpMW, :mFRRSpecialDownMW]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return MfrrEnergyActivationMarketResponseAPI("Unknown", "mixed", quantity,
                                                      DateTime(0), DateTime(0), Minute(15))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return MfrrEnergyActivationMarketResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "mixed", quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Minute(15),
    )
end

function _get_data(records, ::Type{<:CountertradeIntraday}; currency::Symbol=:EUR)
    # No price columns; currency kwarg accepted for API consistency
    num_cols = [:VolumeUpMW, :VolumeDownMW]

    n = length(records)
    quantity          = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)
    versions          = Vector{Union{String, Missing}}(undef, n)
    publication_dates = Vector{Union{String, Missing}}(undef, n)

    if n == 0
        return CountertradeIntradayResponseAPI("N/A", "MW", versions, publication_dates,
                                               quantity, DateTime(0), DateTime(0), Minute(15))
    end

    for (i, r) in enumerate(records)
        v = get(r, "Version", missing)
        versions[i] = isnothing(v) ? missing : string(v)
        pd = get(r, "PublicationDate", missing)
        publication_dates[i] = isnothing(pd) ? missing : string(pd)
        for k in num_cols
            val = r[k]
            quantity[k][i] = isnothing(val) ? missing : Float64(val)
        end
    end

    return CountertradeIntradayResponseAPI(
        "N/A", "MW", versions, publication_dates, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Minute(15),
    )
end

function _get_data(records, ::Type{<:GenerationProdTypeExchange}; currency::Symbol=:EUR)
    num_cols = [:GrossCon, :OffshoreWindPower, :OnshoreWindPower, :HydroPower, :SolarPower,
                :SolarPowerSelfCon, :Biomass, :Biogas, :Waste, :FossilGas, :FossilOil,
                :FossilHardCoal, :ExchangeGreatBelt, :ExchangeGermany, :ExchangeSweden,
                :ExchangeNorway, :ExchangeNetherlands, :ExchangeGreatBritain, :CO2PerkWh]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)
    versions = Vector{Union{String, Missing}}(undef, n)

    if n == 0
        return GenerationProdTypeExchangeResponseAPI("Unknown", "MW", versions,
                                                      quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        v = get(r, "Version", missing)
        versions[i] = isnothing(v) ? missing : string(v)
        for k in num_cols
            val = r[k]
            quantity[k][i] = isnothing(val) ? missing : Float64(val)
        end
    end

    return GenerationProdTypeExchangeResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "MW", versions, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:ProductionConsumptionSettlement}; currency::Symbol=:EUR)
    cols = [:CentralPowerMWh, :LocalPowerMWh, :CommercialPowerMWh, :LocalPowerSelfConMWh,
            :OffshoreWindLt100MW_MWh, :OffshoreWindGe100MW_MWh,
            :OnshoreWindLt50kW_MWh, :OnshoreWindGe50kW_MWh,
            :HydroPowerMWh, :SolarPowerLt10kW_MWh, :SolarPowerGe10Lt40kW_MWh,
            :SolarPowerGe40kW_MWh, :SolarPowerSelfConMWh, :UnknownProdMWh,
            :ExchangeNO_MWh, :ExchangeSE_MWh, :ExchangeGE_MWh, :ExchangeNL_MWh,
            :ExchangeGB_MWh, :ExchangeGreatBelt_MWh, :GrossConsumptionMWh,
            :GridLossTransmissionMWh, :GridLossInterconnectorsMWh,
            :GridLossDistributionMWh, :PowerToHeatMWh]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return ProductionConsumptionSettlementResponseAPI("Unknown", "MWh", quantity,
                                                           DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ProductionConsumptionSettlementResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "MWh", quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:ProductionRegionHour}; currency::Symbol=:EUR)
    n = length(records)
    region_names = Vector{Union{String, Missing}}(undef, n)
    prod_types2  = Vector{Union{String, Missing}}(undef, n)
    prod_types3  = Vector{Union{String, Missing}}(undef, n)
    production   = Vector{Union{Float64, Missing}}(undef, n)

    if n == 0
        return ProductionRegionHourResponseAPI("kWh", region_names, prod_types2, prod_types3,
                                               Dict(:Production_kWh => production),
                                               DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        rn = get(r, "RegionName", missing)
        region_names[i] = isnothing(rn) ? missing : string(rn)
        pt2 = get(r, "ProductionType2", missing)
        prod_types2[i]  = isnothing(pt2) ? missing : string(pt2)
        pt3 = get(r, "ProductionType3", missing)
        prod_types3[i]  = isnothing(pt3) ? missing : string(pt3)
        v = get(r, "Production_kWh", missing)
        production[i] = isnothing(v) ? missing : Float64(v)
    end

    return ProductionRegionHourResponseAPI(
        "kWh", region_names, prod_types2, prod_types3,
        Dict(:Production_kWh => production),
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:Forecasts5Min}; currency::Symbol=:EUR)
    num_cols = [:ForecastDayAhead, :Forecast5Hour, :Forecast1Hour, :ForecastCurrent]

    n = length(records)
    quantity       = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)
    forecast_types = Vector{Union{String, Missing}}(undef, n)

    if n == 0
        return Forecasts5MinResponseAPI("Unknown", "MW", forecast_types,
                                         quantity, DateTime(0), DateTime(0), Minute(5))
    end

    for (i, r) in enumerate(records)
        ft = get(r, "ForecastType", missing)
        forecast_types[i] = isnothing(ft) ? missing : string(ft)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return Forecasts5MinResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "MW", forecast_types, quantity,
        _parse_datetime(get(records[end], "Minutes5UTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Minutes5UTC", "1970-01-01T00:00:00")),
        Minute(5),
    )
end

function _get_data(records, ::Type{<:PowerSystemRightNow}; currency::Symbol=:EUR)
    cols = [:CO2Emission, :ProductionGe100MW, :ProductionLt100MW, :SolarPower,
            :OffshoreWindPower, :OnshoreWindPower, :Exchange_Sum,
            :Exchange_DK1_DE, :Exchange_DK1_NL, :Exchange_DK1_GB,
            :Exchange_DK1_NO, :Exchange_DK1_SE, :Exchange_DK1_DK2,
            :Exchange_DK2_DE, :Exchange_DK2_SE, :Exchange_Bornholm_SE,
            :aFRR_ActivatedDK1, :aFRR_ActivatedDK2,
            :mFRR_ActivatedDK1, :mFRR_ActivatedDK2,
            :ImbalanceDK1, :ImbalanceDK2]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return PowerSystemRightNowResponseAPI("mixed", quantity,
                                               DateTime(0), DateTime(0), Minute(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return PowerSystemRightNowResponseAPI(
        "mixed", quantity,
        _parse_datetime(get(records[end], "Minutes1UTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Minutes1UTC", "1970-01-01T00:00:00")),
        Minute(1),
    )
end

function _get_data(records, ::Type{<:DayAheadPrices}; currency::Symbol=:EUR)
    cols = currency == :EUR ? [:DayAheadPriceEUR] : [:DayAheadPriceDKK]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return DayAheadPricesResponseAPI("Unknown", "EUR/MWh", quantity,
                                         DateTime(0), DateTime(0), Minute(15))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return DayAheadPricesResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        currency == :EUR ? "EUR/MWh" : "DKK/MWh",
        quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Minute(15),
    )
end

function _get_data(records, ::Type{<:ForeignExchange}; currency::Symbol=:EUR)
    cols = [:ExchangeImportSE_MWh, :ExchangeExportSE_MWh,
            :ExchangeImportGE_MWh, :ExchangeExportGE_MWh,
            :ExchangeImportNL_MWh, :ExchangeExportNL_MWh,
            :ExchangeImportNO_MWh, :ExchangeExportNO_MWh,
            :ExchangeImportGB_MWh, :ExchangeExportGB_MWh]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return ForeignExchangeResponseAPI("Unknown", "MWh", quantity,
                                           DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ForeignExchangeResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "MWh",
        quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:ElectricityProdex5Min}; currency::Symbol=:EUR)
    cols = [:ProductionLt100MW, :ProductionGe100MW,
            :OffshoreWindPower, :OnshoreWindPower, :SolarPower,
            :ExchangeGreatBelt, :ExchangeGermany, :ExchangeNetherlands,
            :ExchangeGreatBritain, :ExchangeNorway, :ExchangeSweden, :BornholmSE4]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return ElectricityProdex5MinResponseAPI("Unknown", "MW", quantity,
                                                 DateTime(0), DateTime(0), Minute(5))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ElectricityProdex5MinResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "MW",
        quantity,
        _parse_datetime(get(records[end], "Minutes5UTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Minutes5UTC", "1970-01-01T00:00:00")),
        Minute(5),
    )
end

function _get_data(records, ::Type{<:FcrNdDK2}; currency::Symbol=:EUR)
    # FcrNdDK2 only has EUR prices; currency kwarg is accepted for API consistency but ignored
    num_cols = [:PurchasedVolumeLocal, :PurchasedVolumeTotal, :PriceTotalEUR]

    n = length(records)
    quantity     = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)
    product_names = Vector{Union{String, Missing}}(undef, n)
    auction_types = Vector{Union{String, Missing}}(undef, n)

    if n == 0
        return FcrNdDK2ResponseAPI("Unknown", "mixed", product_names, auction_types, quantity,
                                    DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        product_names[i] = get(r, "ProductName", missing)
        auction_types[i] = get(r, "AuctionType", missing)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return FcrNdDK2ResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "mixed",
        product_names, auction_types, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:AfrrEnergyActivation}; currency::Symbol=:EUR)
    cols = currency == :EUR ?
        [:aFRR_Activated, :aFRR_ActivatedEUR] :
        [:aFRR_Activated, :aFRR_ActivatedEUR]   # only EUR available

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return AfrrEnergyActivationResponseAPI("Unknown", "MW", quantity,
                                                DateTime(0), DateTime(0), Second(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return AfrrEnergyActivationResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "MW",
        quantity,
        _parse_datetime(get(records[end], "TimeMsUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeMsUTC", "1970-01-01T00:00:00")),
        Second(1),
    )
end

function _get_data(records, ::Type{<:AfrrLfcActivationLimits}; currency::Symbol=:EUR)
    cols = [:LimitUp, :LimitDown]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return AfrrLfcActivationLimitsResponseAPI("Unknown", "MW", quantity,
                                                   DateTime(0), DateTime(0), Second(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return AfrrLfcActivationLimitsResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "MW",
        quantity,
        _parse_datetime(get(records[end], "TimeMsUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeMsUTC", "1970-01-01T00:00:00")),
        Second(1),
    )
end

function _get_data(records, ::Type{<:AfrrPicassoCorrections}; currency::Symbol=:EUR)
    cols = [:Correction, :PriceUpEUR, :PriceDownEUR]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in cols)

    if n == 0
        return AfrrPicassoCorrectionsResponseAPI("Unknown", "MW", quantity,
                                                  DateTime(0), DateTime(0), Second(1))
    end

    for (i, r) in enumerate(records)
        for k in cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return AfrrPicassoCorrectionsResponseAPI(
        get(records[1], "PriceArea", "Unknown"),
        "MW",
        quantity,
        _parse_datetime(get(records[end], "TimeMsUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeMsUTC", "1970-01-01T00:00:00")),
        Second(1),
    )
end

function _get_data(records, ::Type{<:AfrrBorderATC}; currency::Symbol=:EUR)
    n = length(records)
    directions   = Vector{Union{String, Missing}}(undef, n)
    border_eics  = Vector{Union{String, Missing}}(undef, n)
    border_names = Vector{Union{String, Missing}}(undef, n)
    sources      = Vector{Union{String, Missing}}(undef, n)
    limits       = Vector{Union{Float64, Missing}}(undef, n)

    if n == 0
        return AfrrBorderATCResponseAPI("MW", directions, border_eics, border_names, sources,
                                        Dict(:Limit => limits), DateTime(0), DateTime(0), Second(1))
    end

    for (i, r) in enumerate(records)
        d = get(r, "Direction", missing)
        directions[i]   = isnothing(d) ? missing : string(d)
        e = get(r, "BorderEIC", missing)
        border_eics[i]  = isnothing(e) ? missing : string(e)
        bn = get(r, "BorderName", missing)
        border_names[i] = isnothing(bn) ? missing : string(bn)
        s = get(r, "Source", missing)
        sources[i]      = isnothing(s) ? missing : string(s)
        v = r["Limit"]
        limits[i] = isnothing(v) ? missing : Float64(v)
    end

    return AfrrBorderATCResponseAPI(
        "MW", directions, border_eics, border_names, sources,
        Dict(:Limit => limits),
        _parse_datetime(get(records[end], "TimeMsUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeMsUTC", "1970-01-01T00:00:00")),
        Second(1),
    )
end

"""
    _prepare_api_pricezone(start, stop, zone, dt; columns, sort) -> ResponseAPI

Shared request builder for hourly capacity market datasets that filter by `PriceArea`
and use `TimeUTC` as the start/end field. Used by `AFRRCapacityMarket`,
`mFRRCapacityMarket`, and `MfrrCapacityMarketExtra`.
"""
function _prepare_api_pricezone(
    start    :: DateTime,
    stop     :: DateTime,
    zone     :: String,
    dt       :: DatasetType;
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String}         = nothing,
    currency :: Symbol                         = :EUR,
)
    dataset_name = _dict_dataset_name[dt]

    query_params = Dict{String, String}(
        "start"  => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"    => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
        "filter" => JSON3.write(Dict("PriceArea" => zone)),
    )
    if !isnothing(columns)
        query_params["columns"] = join(columns, ",")
    end
    if !isnothing(sort)
        query_params["sort"] = sort
    end

    path = "dataset/" * dataset_name
    api  = EnerginetAPI()

    records = if get(_dict_needs_pagination, dt, false)
        _paginate_request(api, path; query_params=query_params)
    else
        query_params["limit"]  = string(_default_page_size)
        query_params["offset"] = "0"
        _base_api_request(api, path; query_params=query_params)["records"]
    end

    return _get_data(records, typeof(dt); currency=currency)
end

"""
    _prepare_api_nozone(start, stop, dt; columns, sort, currency) -> ResponseAPI

Shared request builder for datasets that have no zone/PriceArea filter.
Uses `start`/`end` query parameters with ISO datetime format.
"""
function _prepare_api_nozone(
    start    :: DateTime,
    stop     :: DateTime,
    dt       :: DatasetType;
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String}         = nothing,
    currency :: Symbol                         = :EUR,
)
    dataset_name = _dict_dataset_name[dt]

    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(columns)
        query_params["columns"] = join(columns, ",")
    end
    if !isnothing(sort)
        query_params["sort"] = sort
    end

    path = "dataset/" * dataset_name
    api  = EnerginetAPI()

    records = if get(_dict_needs_pagination, dt, false)
        _paginate_request(api, path; query_params=query_params)
    else
        query_params["limit"]  = string(_default_page_size)
        query_params["offset"] = "0"
        _base_api_request(api, path; query_params=query_params)["records"]
    end

    return _get_data(records, typeof(dt); currency=currency)
end

function _prepare_api(start, stop, zone, dt::AFRRCapacityMarket; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::mFRRCapacityMarket; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::MfrrCapacityMarketExtra; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::FcrDK1; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::FFRDK2; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::FcrNdDK2; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::FFRDemandDK2; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::InertiaNordicSyncharea; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::ImbalancePrice; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::MfrrEnergyActivationMarket; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::CountertradeIntraday; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::GenerationProdTypeExchange; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::ProductionConsumptionSettlement; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::ProductionRegionHour; kwargs...)
    # zone kwarg maps to RegionName filter for this dataset
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)

    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(zone)
        query_params["filter"] = JSON3.write(Dict("RegionName" => zone))
    end

    query_params["limit"]  = string(_default_page_size)
    query_params["offset"] = "0"

    path    = "dataset/" * dataset_name
    records = _base_api_request(EnerginetAPI(), path; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

function _prepare_api(start, stop, zone, dt::Forecasts5Min; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::PowerSystemRightNow; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::DayAheadPrices; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::ForeignExchange; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::ElectricityProdex5Min; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::AfrrEnergyActivation; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::AfrrLfcActivationLimits; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::AfrrPicassoCorrections; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::AfrrBorderATC; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

# ─── Consumption datasets ─────────────────────────────────────────────────────

function _get_data(records, ::Type{<:ConsumptionGridAreaHour}; currency::Symbol=:EUR)
    n = length(records)
    grid_areas    = Vector{Union{String, Missing}}(undef, n)
    company_names = Vector{Union{String, Missing}}(undef, n)
    hour_blocks   = Vector{Union{String, Missing}}(undef, n)
    quantity      = Dict(:ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return ConsumptionGridAreaHourResponseAPI("Unknown", "kWh", grid_areas,
            company_names, hour_blocks, quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        ga = get(r, "GridArea", missing)
        grid_areas[i]    = isnothing(ga) ? missing : string(ga)
        cn = get(r, "GridCompanyName", missing)
        company_names[i] = isnothing(cn) ? missing : string(cn)
        hb = get(r, "HourBlock6", missing)
        hour_blocks[i]   = isnothing(hb) ? missing : string(hb)
        v = r["ConsumptionkWh"]
        quantity[:ConsumptionkWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return ConsumptionGridAreaHourResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "kWh",
        grid_areas, company_names, hour_blocks, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionGridAreaHour; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _get_data(records, ::Type{<:ConsumptionConsumerCategoryHour}; currency::Symbol=:EUR)
    n = length(records)
    region_names   = Vector{Union{String, Missing}}(undef, n)
    consumer_cats3 = Vector{Union{String, Missing}}(undef, n)
    consumer_cats2 = Vector{Union{String, Missing}}(undef, n)
    quantity       = Dict(:ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return ConsumptionConsumerCategoryHourResponseAPI("Unknown", "kWh", region_names,
            consumer_cats3, consumer_cats2, quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        rn = get(r, "RegionName", missing)
        region_names[i]   = isnothing(rn) ? missing : string(rn)
        c3 = get(r, "ConsumerCategory3", missing)
        consumer_cats3[i] = isnothing(c3) ? missing : string(c3)
        c2 = get(r, "ConsumerCategory2", missing)
        consumer_cats2[i] = isnothing(c2) ? missing : string(c2)
        v = r["ConsumptionkWh"]
        quantity[:ConsumptionkWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return ConsumptionConsumerCategoryHourResponseAPI(
        "DK", "kWh", region_names, consumer_cats3, consumer_cats2, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionConsumerCategoryHour; kwargs...)
    # zone maps to RegionName filter
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)
    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(zone)
        query_params["filter"] = JSON3.write(Dict("RegionName" => zone))
    end
    query_params["limit"]  = string(_default_page_size)
    query_params["offset"] = "0"
    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

function _get_data(records, ::Type{<:ConsumptionConsumerCategoryMonth}; currency::Symbol=:EUR)
    n = length(records)
    region_names   = Vector{Union{String, Missing}}(undef, n)
    consumer_cats3 = Vector{Union{String, Missing}}(undef, n)
    consumer_cats2 = Vector{Union{String, Missing}}(undef, n)
    quantity       = Dict(:Consumption_MWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return ConsumptionConsumerCategoryMonthResponseAPI("Unknown", "MWh", region_names,
            consumer_cats3, consumer_cats2, quantity, DateTime(0), DateTime(0), Month(1))
    end

    for (i, r) in enumerate(records)
        rn = get(r, "RegionName", missing)
        region_names[i]   = isnothing(rn) ? missing : string(rn)
        c3 = get(r, "ConsumerCategory3", missing)
        consumer_cats3[i] = isnothing(c3) ? missing : string(c3)
        c2 = get(r, "ConsumerCategory2", missing)
        consumer_cats2[i] = isnothing(c2) ? missing : string(c2)
        v = r["Consumption_MWh"]
        quantity[:Consumption_MWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return ConsumptionConsumerCategoryMonthResponseAPI(
        "DK", "MWh", region_names, consumer_cats3, consumer_cats2, quantity,
        _parse_datetime(get(records[end], "Month", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Month", "1970-01-01T00:00:00")),
        Month(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionConsumerCategoryMonth; kwargs...)
    # zone maps to RegionName filter
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)
    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(zone)
        query_params["filter"] = JSON3.write(Dict("RegionName" => zone))
    end
    query_params["limit"]  = string(_default_page_size)
    query_params["offset"] = "0"
    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

function _get_data(records, ::Type{<:PrivateConsumptionHeatingHour}; currency::Symbol=:EUR)
    n = length(records)
    municipality_codes = Vector{Union{Int64, Missing}}(undef, n)
    municipalities     = Vector{Union{String, Missing}}(undef, n)
    region_names       = Vector{Union{String, Missing}}(undef, n)
    housing_categories = Vector{Union{String, Missing}}(undef, n)
    heating_categories = Vector{Union{String, Missing}}(undef, n)
    quantity           = Dict(:ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return PrivateConsumptionHeatingHourResponseAPI("Unknown", "kWh",
            municipality_codes, municipalities, region_names,
            housing_categories, heating_categories, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        mc = get(r, "MunicipalityCode", missing)
        municipality_codes[i] = isnothing(mc) ? missing : Int64(mc)
        m = get(r, "Municipality", missing)
        municipalities[i]     = isnothing(m) ? missing : string(m)
        rn = get(r, "RegionName", missing)
        region_names[i]       = isnothing(rn) ? missing : string(rn)
        hc = get(r, "HousingCategory", missing)
        housing_categories[i] = isnothing(hc) ? missing : string(hc)
        ht = get(r, "HeatingCategory", missing)
        heating_categories[i] = isnothing(ht) ? missing : string(ht)
        v = r["ConsumptionkWh"]
        quantity[:ConsumptionkWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return PrivateConsumptionHeatingHourResponseAPI(
        "DK", "kWh",
        municipality_codes, municipalities, region_names,
        housing_categories, heating_categories, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::PrivateConsumptionHeatingHour; kwargs...)
    # zone maps to Municipality filter
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)
    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(zone)
        query_params["filter"] = JSON3.write(Dict("Municipality" => zone))
    end
    query_params["limit"]  = string(_default_page_size)
    query_params["offset"] = "0"
    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

function _get_data(records, ::Type{<:PrivateConsumptionHeatingMonth}; currency::Symbol=:EUR)
    n = length(records)
    municipality_codes = Vector{Union{Int64, Missing}}(undef, n)
    municipalities     = Vector{Union{String, Missing}}(undef, n)
    region_names       = Vector{Union{String, Missing}}(undef, n)
    housing_categories = Vector{Union{String, Missing}}(undef, n)
    heating_categories = Vector{Union{String, Missing}}(undef, n)
    quantity           = Dict(:ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return PrivateConsumptionHeatingMonthResponseAPI("Unknown", "kWh",
            municipality_codes, municipalities, region_names,
            housing_categories, heating_categories, quantity,
            DateTime(0), DateTime(0), Month(1))
    end

    for (i, r) in enumerate(records)
        mc = get(r, "MunicipalityCode", missing)
        municipality_codes[i] = isnothing(mc) ? missing : Int64(mc)
        m = get(r, "Municipality", missing)
        municipalities[i]     = isnothing(m) ? missing : string(m)
        rn = get(r, "RegionName", missing)
        region_names[i]       = isnothing(rn) ? missing : string(rn)
        hc = get(r, "HousingCategory", missing)
        housing_categories[i] = isnothing(hc) ? missing : string(hc)
        ht = get(r, "HeatingCategory", missing)
        heating_categories[i] = isnothing(ht) ? missing : string(ht)
        v = r["ConsumptionkWh"]
        quantity[:ConsumptionkWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return PrivateConsumptionHeatingMonthResponseAPI(
        "DK", "kWh",
        municipality_codes, municipalities, region_names,
        housing_categories, heating_categories, quantity,
        _parse_datetime(get(records[end], "Month", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Month", "1970-01-01T00:00:00")),
        Month(1),
    )
end

function _prepare_api(start, stop, zone, dt::PrivateConsumptionHeatingMonth; kwargs...)
    # zone maps to Municipality filter
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)
    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(zone)
        query_params["filter"] = JSON3.write(Dict("Municipality" => zone))
    end
    query_params["limit"]  = string(_default_page_size)
    query_params["offset"] = "0"
    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

function _get_data(records, ::Type{<:PrivateConsumptionHeatingNationalHour}; currency::Symbol=:EUR)
    n = length(records)
    housing_categories = Vector{Union{String, Missing}}(undef, n)
    heating_categories = Vector{Union{String, Missing}}(undef, n)
    quantity           = Dict(:ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return PrivateConsumptionHeatingNationalHourResponseAPI("kWh",
            housing_categories, heating_categories, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        hc = get(r, "HousingCategory", missing)
        housing_categories[i] = isnothing(hc) ? missing : string(hc)
        ht = get(r, "HeatingCategory", missing)
        heating_categories[i] = isnothing(ht) ? missing : string(ht)
        v = r["ConsumptionkWh"]
        quantity[:ConsumptionkWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return PrivateConsumptionHeatingNationalHourResponseAPI(
        "kWh", housing_categories, heating_categories, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::PrivateConsumptionHeatingNationalHour; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:ConsumptionDK3619IndustryHour}; currency::Symbol=:EUR)
    n = length(records)
    dk36_codes  = Vector{Union{String, Missing}}(undef, n)
    dk36_titles = Vector{Union{String, Missing}}(undef, n)
    dk19_codes  = Vector{Union{String, Missing}}(undef, n)
    dk19_titles = Vector{Union{String, Missing}}(undef, n)
    quantity    = Dict(:Consumption_MWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return ConsumptionDK3619IndustryHourResponseAPI("MWh",
            dk36_codes, dk36_titles, dk19_codes, dk19_titles, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        c36 = get(r, "DK36Code", missing)
        dk36_codes[i]  = isnothing(c36) ? missing : string(c36)
        t36 = get(r, "DK36Title", missing)
        dk36_titles[i] = isnothing(t36) ? missing : string(t36)
        c19 = get(r, "DK19Code", missing)
        dk19_codes[i]  = isnothing(c19) ? missing : string(c19)
        t19 = get(r, "DK19Title", missing)
        dk19_titles[i] = isnothing(t19) ? missing : string(t19)
        v = r["Consumption_MWh"]
        quantity[:Consumption_MWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return ConsumptionDK3619IndustryHourResponseAPI(
        "MWh", dk36_codes, dk36_titles, dk19_codes, dk19_titles, quantity,
        _parse_datetime(get(records[end], "TimeUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "TimeUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionDK3619IndustryHour; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:ConsumptionDK10IndustryYear}; currency::Symbol=:EUR)
    n = length(records)
    region_names = Vector{Union{String, Missing}}(undef, n)
    dk10_codes   = Vector{Union{Int64, Missing}}(undef, n)
    dk10_titles  = Vector{Union{String, Missing}}(undef, n)
    quantity     = Dict(:ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return ConsumptionDK10IndustryYearResponseAPI("Unknown", "kWh",
            region_names, dk10_codes, dk10_titles, quantity,
            DateTime(0), DateTime(0), Year(1))
    end

    for (i, r) in enumerate(records)
        rn = get(r, "RegionName", missing)
        region_names[i] = isnothing(rn) ? missing : string(rn)
        c10 = get(r, "DK10Code", missing)
        dk10_codes[i]   = isnothing(c10) ? missing : Int64(c10)
        t10 = get(r, "DK10Title", missing)
        dk10_titles[i]  = isnothing(t10) ? missing : string(t10)
        v = r["ConsumptionkWh"]
        quantity[:ConsumptionkWh][i] = isnothing(v) ? missing : Float64(v)
    end

    return ConsumptionDK10IndustryYearResponseAPI(
        "DK", "kWh", region_names, dk10_codes, dk10_titles, quantity,
        _parse_datetime(get(records[end], "Year", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Year", "1970-01-01T00:00:00")),
        Year(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionDK10IndustryYear; kwargs...)
    # zone maps to RegionName filter
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)
    query_params = Dict{String, String}(
        "start" => Dates.format(start, "yyyy-mm-ddTHH:MM"),
        "end"   => Dates.format(stop,  "yyyy-mm-ddTHH:MM"),
    )
    if !isnothing(zone)
        query_params["filter"] = JSON3.write(Dict("RegionName" => zone))
    end
    query_params["limit"]  = string(_default_page_size)
    query_params["offset"] = "0"
    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

# ─── Environment / Declaration datasets ──────────────────────────────────────

function _get_data(records, ::Type{<:Union{CO2Emis, CO2EmisProg}}; currency::Symbol=:EUR)
    n = length(records)
    quantity = Dict(:CO2Emission => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return CO2EmisResponseAPI("Unknown", "g/kWh", quantity, DateTime(0), DateTime(0), Minute(5))
    end

    for (i, r) in enumerate(records)
        v = r["CO2Emission"]
        quantity[:CO2Emission][i] = isnothing(v) ? missing : Float64(v)
    end

    return CO2EmisResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "g/kWh", quantity,
        _parse_datetime(get(records[end], "Minutes5UTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Minutes5UTC", "1970-01-01T00:00:00")),
        Minute(5),
    )
end

function _prepare_api(start, stop, zone, dt::CO2Emis; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::CO2EmisProg; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _get_data(records, ::Type{<:Union{ConsumptionCoverageLocationBased, ConsumptionCoverageTransmission}}; currency::Symbol=:EUR)
    n = length(records)
    connected_areas = Vector{Union{String, Missing}}(undef, n)
    via_areas       = Vector{Union{String, Missing}}(undef, n)
    updated_dates   = Vector{Union{String, Missing}}(undef, n)
    quantity        = Dict(
        :SharePPM => Vector{Union{Float64, Missing}}(undef, n),
        :ShareMWh => Vector{Union{Float64, Missing}}(undef, n),
    )

    if n == 0
        return ConsumptionCoverageResponseAPI("Unknown", "mixed",
            connected_areas, via_areas, updated_dates, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        ca = get(r, "ConnectedArea", missing)
        connected_areas[i] = isnothing(ca) ? missing : string(ca)
        va = get(r, "ViaArea", missing)
        via_areas[i]       = isnothing(va) ? missing : string(va)
        ud = get(r, "Updated", missing)
        updated_dates[i]   = isnothing(ud) ? missing : string(ud)
        for k in [:SharePPM, :ShareMWh]
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ConsumptionCoverageResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "mixed",
        connected_areas, via_areas, updated_dates, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionCoverageLocationBased; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::ConsumptionCoverageTransmission; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _get_data(records, ::Type{<:ConsumptionCoverageNationalDecl}; currency::Symbol=:EUR)
    n = length(records)
    connected_areas = Vector{Union{String, Missing}}(undef, n)
    quantity        = Dict(
        :SharePPM => Vector{Union{Float64, Missing}}(undef, n),
        :ShareMWh => Vector{Union{Float64, Missing}}(undef, n),
    )

    if n == 0
        return ConsumptionCoverageNationalResponseAPI("mixed",
            connected_areas, quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        ca = get(r, "ConnectedArea", missing)
        connected_areas[i] = isnothing(ca) ? missing : string(ca)
        for k in [:SharePPM, :ShareMWh]
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ConsumptionCoverageNationalResponseAPI(
        "mixed", connected_areas, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ConsumptionCoverageNationalDecl; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:Union{DeclarationGridEmission, DeclarationGridEmissionVer,
                                           DeclarationTransmissionEmission, DeclarationTransmissionEmissionVer}}; currency::Symbol=:EUR)
    num_cols = [:CO2originPerkWh, :CO2PerkWh, :CH4PerkWh, :N2OPerkWh, :TFactor, :DFactor]

    n = length(records)
    fuel_methods = Vector{Union{String, Missing}}(undef, n)
    versions     = Vector{Union{String, Missing}}(undef, n)
    quantity     = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return DeclarationEmissionResponseAPI("Unknown", "mixed",
            fuel_methods, versions, quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        fm = get(r, "FuelAllocationMethod", missing)
        fuel_methods[i] = isnothing(fm) ? missing : string(fm)
        v2 = get(r, "Version", missing)
        versions[i]     = isnothing(v2) ? missing : string(v2)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return DeclarationEmissionResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "mixed",
        fuel_methods, versions, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

for DT in [DeclarationGridEmission, DeclarationGridEmissionVer,
           DeclarationTransmissionEmission, DeclarationTransmissionEmissionVer]
    @eval function _prepare_api(start, stop, zone, dt::$DT; kwargs...)
        return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
    end
end

function _get_data(records, ::Type{<:Union{DeclarationGridmix, DeclarationGridmixVer,
                                           DeclarationTransmissionGridmix, DeclarationTransmissionGridmixVer}}; currency::Symbol=:EUR)
    num_cols = [:SharePPM, :ShareMWh, :CO2Emission]

    n = length(records)
    connected_areas  = Vector{Union{String, Missing}}(undef, n)
    report_grp_codes = Vector{Union{String, Missing}}(undef, n)
    versions         = Vector{Union{String, Missing}}(undef, n)
    report_grps      = Vector{Union{String, Missing}}(undef, n)
    quantity         = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return DeclarationGridmixResponseAPI("Unknown", "mixed",
            connected_areas, report_grp_codes, versions, report_grps, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        ca = get(r, "ConnectedArea", missing)
        connected_areas[i]  = isnothing(ca) ? missing : string(ca)
        rc = get(r, "ReportGrpCode", missing)
        report_grp_codes[i] = isnothing(rc) ? missing : string(rc)
        v2 = get(r, "Version", missing)
        versions[i]         = isnothing(v2) ? missing : string(v2)
        rg = get(r, "ReportGrp", missing)
        report_grps[i]      = isnothing(rg) ? missing : string(rg)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return DeclarationGridmixResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "mixed",
        connected_areas, report_grp_codes, versions, report_grps, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

for DT in [DeclarationGridmix, DeclarationGridmixVer,
           DeclarationTransmissionGridmix, DeclarationTransmissionGridmixVer]
    @eval function _prepare_api(start, stop, zone, dt::$DT; kwargs...)
        return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
    end
end

function _get_data(records, ::Type{<:Union{DeclarationProduction, DeclarationProductionVersion}}; currency::Symbol=:EUR)
    num_cols = [:Production_MWh, :ShareTotal, :ShareGrid, :FuelConsumptionGJ,
                :CO2PerkWh, :CO2originPerkWh, :SO2PerkWh, :NOxPerkWh,
                :NMvocPerkWh, :CH4PerkWh, :COPerkWh, :N2OPerkWh,
                :SlagPerkWh, :FlyAshPerkWh, :ParticlesPerkWh, :WastePerkWh, :DesulpPerkWh]

    n = length(records)
    versions         = Vector{Union{String, Missing}}(undef, n)
    fuel_methods     = Vector{Union{String, Missing}}(undef, n)
    report_grp_codes = Vector{Union{String, Missing}}(undef, n)
    prod_types       = Vector{Union{String, Missing}}(undef, n)
    delivery_types   = Vector{Union{String, Missing}}(undef, n)
    quantity         = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return DeclarationProductionResponseAPI("Unknown", "mixed",
            versions, fuel_methods, report_grp_codes, prod_types, delivery_types, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        v2 = get(r, "Version", missing)
        versions[i]         = isnothing(v2) ? missing : string(v2)
        fm = get(r, "FuelAllocationMethod", missing)
        fuel_methods[i]     = isnothing(fm) ? missing : string(fm)
        rc = get(r, "ReportGrpCode", missing)
        report_grp_codes[i] = isnothing(rc) ? missing : string(rc)
        pt = get(r, "ProductionType", missing)
        prod_types[i]       = isnothing(pt) ? missing : string(pt)
        dt2 = get(r, "DeliveryType", missing)
        delivery_types[i]   = isnothing(dt2) ? missing : string(dt2)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return DeclarationProductionResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "mixed",
        versions, fuel_methods, report_grp_codes, prod_types, delivery_types, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::DeclarationProduction; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::DeclarationProductionVersion; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

function _get_data(records, ::Type{<:DeclarationImport}; currency::Symbol=:EUR)
    num_cols = [:CO2originPerkWh, :CO2PerkWh, :SO2PerkWh, :NOxPerkWh,
                :NMvocPerkWh, :CH4PerkWh, :N2OPerkWh, :COPerkWh,
                :ParticlesPerkWh, :FlyAshPerkWh, :SlagPerkWh, :DesulpPerkWh,
                :WastePerkWh, :Factor125, :Factor200]

    n = length(records)
    connected_areas = Vector{Union{String, Missing}}(undef, n)
    report_codes    = Vector{Union{String, Missing}}(undef, n)
    bcodes          = Vector{Union{String, Missing}}(undef, n)
    rap_grps        = Vector{Union{String, Missing}}(undef, n)
    prod_types      = Vector{Union{String, Missing}}(undef, n)
    quantity        = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return DeclarationImportResponseAPI("mixed",
            connected_areas, report_codes, bcodes, rap_grps, prod_types, quantity,
            DateTime(0), DateTime(0), Year(1))
    end

    for (i, r) in enumerate(records)
        ca = get(r, "ConnectedArea", missing)
        connected_areas[i] = isnothing(ca) ? missing : string(ca)
        rc = get(r, "ReportCode", missing)
        report_codes[i]    = isnothing(rc) ? missing : string(rc)
        bc = get(r, "Bcode", missing)
        bcodes[i]          = isnothing(bc) ? missing : string(bc)
        rg = get(r, "RapGrp", missing)
        rap_grps[i]        = isnothing(rg) ? missing : string(rg)
        pt = get(r, "ProductionType", missing)
        prod_types[i]      = isnothing(pt) ? missing : string(pt)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return DeclarationImportResponseAPI(
        "mixed", connected_areas, report_codes, bcodes, rap_grps, prod_types, quantity,
        _parse_datetime(get(records[end], "ValidYear", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "ValidYear", "1970-01-01T00:00:00")),
        Year(1),
    )
end

function _prepare_api(start, stop, zone, dt::DeclarationImport; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:ProductionTypesImport}; currency::Symbol=:EUR)
    n = length(records)
    report_codes = Vector{Union{String, Missing}}(undef, n)
    bcodes       = Vector{Union{String, Missing}}(undef, n)
    rap_grps     = Vector{Union{String, Missing}}(undef, n)
    report_grps  = Vector{Union{String, Missing}}(undef, n)
    quantity     = Dict(:ShareGrid => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return ProductionTypesImportResponseAPI("Unknown", "pct",
            report_codes, bcodes, rap_grps, report_grps, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        rc = get(r, "ReportCode", missing)
        report_codes[i] = isnothing(rc) ? missing : string(rc)
        bc = get(r, "Bcode", missing)
        bcodes[i]       = isnothing(bc) ? missing : string(bc)
        rg = get(r, "RapGrp", missing)
        rap_grps[i]     = isnothing(rg) ? missing : string(rg)
        rgrp = get(r, "ReportGrp", missing)
        report_grps[i]  = isnothing(rgrp) ? missing : string(rgrp)
        v = r["ShareGrid"]
        quantity[:ShareGrid][i] = isnothing(v) ? missing : Float64(v)
    end

    return ProductionTypesImportResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "pct",
        report_codes, bcodes, rap_grps, report_grps, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ProductionTypesImport; kwargs...)
    # PriceArea is the exporting country (GB, SE, etc.), not DK1/DK2 — no zone filter
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:ReCoverageMunicipality}; currency::Symbol=:EUR)
    n = length(records)
    municipality_nos = Vector{Union{String, Missing}}(undef, n)
    quantity         = Dict(
        :REshare        => Vector{Union{Float64, Missing}}(undef, n),
        :REekWhKeep     => Vector{Union{Float64, Missing}}(undef, n),
        :ConsumptionkWh => Vector{Union{Float64, Missing}}(undef, n),
    )

    if n == 0
        return ReCoverageMunicipalityResponseAPI("mixed",
            municipality_nos, quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        mn = get(r, "MunicipalityNo", missing)
        municipality_nos[i] = isnothing(mn) ? missing : string(mn)
        for k in [:REshare, :REekWhKeep, :ConsumptionkWh]
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return ReCoverageMunicipalityResponseAPI(
        "mixed", municipality_nos, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::ReCoverageMunicipality; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

# ─── Municipality datasets ────────────────────────────────────────────────────

function _get_data(records, ::Type{<:CapacityPerMunicipality}; currency::Symbol=:EUR)
    num_cols = [:CapacityGe100MW, :CapacityLt100MW, :OffshoreWindCapacity,
                :OnshoreWindCapacity, :SolarPowerCapacity,
                :NumberGenerationUnitsGe100MW, :NumberGenerationUnitsLt100MW,
                :NumberOffshoreWindGenerators, :NumberOnshoreWindGenerators, :NumberSolarPanels]

    n = length(records)
    municipality_nos = Vector{Union{String, Missing}}(undef, n)
    quantity         = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return CapacityPerMunicipalityResponseAPI("mixed",
            municipality_nos, quantity, DateTime(0), DateTime(0), Month(1))
    end

    for (i, r) in enumerate(records)
        mn = get(r, "MunicipalityNo", missing)
        municipality_nos[i] = isnothing(mn) ? missing : string(mn)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return CapacityPerMunicipalityResponseAPI(
        "mixed", municipality_nos, quantity,
        _parse_datetime(get(records[end], "Month", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Month", "1970-01-01T00:00:00")),
        Month(1),
    )
end

function _prepare_api(start, stop, zone, dt::CapacityPerMunicipality; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:DatahubMeasuringPointStatsMunicipality}; currency::Symbol=:EUR)
    n = length(records)
    municipality_nos          = Vector{Union{String, Missing}}(undef, n)
    settlement_methods        = Vector{Union{String, Missing}}(undef, n)
    mp_physical_statuses      = Vector{Union{String, Missing}}(undef, n)
    mp_types                  = Vector{Union{String, Missing}}(undef, n)
    meter_reading_occurrences = Vector{Union{String, Missing}}(undef, n)
    quantity = Dict(:Number_MP => Vector{Union{Float64, Missing}}(undef, n))

    if n == 0
        return DatahubMeasuringPointStatsMunicipalityResponseAPI("count",
            municipality_nos, settlement_methods, mp_physical_statuses,
            mp_types, meter_reading_occurrences, quantity,
            DateTime(0), DateTime(0), Month(1))
    end

    for (i, r) in enumerate(records)
        mn = get(r, "MunicipalityNo", missing)
        municipality_nos[i]          = isnothing(mn) ? missing : string(mn)
        sm = get(r, "SettlementMethod", missing)
        settlement_methods[i]        = isnothing(sm) ? missing : string(sm)
        ps = get(r, "MP_PhysicalStatus", missing)
        mp_physical_statuses[i]      = isnothing(ps) ? missing : string(ps)
        mt = get(r, "MP_Type", missing)
        mp_types[i]                  = isnothing(mt) ? missing : string(mt)
        ro = get(r, "MeterReadingOccurrence", missing)
        meter_reading_occurrences[i] = isnothing(ro) ? missing : string(ro)
        v = r["Number_MP"]
        quantity[:Number_MP][i] = isnothing(v) ? missing : Float64(v)
    end

    return DatahubMeasuringPointStatsMunicipalityResponseAPI(
        "count",
        municipality_nos, settlement_methods, mp_physical_statuses,
        mp_types, meter_reading_occurrences, quantity,
        _parse_datetime(get(records[end], "Month", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "Month", "1970-01-01T00:00:00")),
        Month(1),
    )
end

function _prepare_api(start, stop, zone, dt::DatahubMeasuringPointStatsMunicipality; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

# ─── Transmission / Grid datasets ────────────────────────────────────────────

function _get_data(records, ::Type{<:GridCapacityMapDSO}; currency::Symbol=:EUR)
    num_cols = [:available_capacity_MW_DSO_station_with_TSO_transformer,
                :available_capacity_MW_DSO_station_without_TSO_transformer,
                :available_capacity_solar_MW_lower_bound,
                :available_capacity_solar_MW_upper_bound,
                :available_capacity_wind_MW_lower_bound,
                :available_capacity_wind_MW_upper_bound,
                :connected_solar_MW, :connected_wind_MW,
                :latitude, :longitude]

    n = length(records)
    dso_abbreviations = Vector{Union{String, Missing}}(undef, n)
    dso_names         = Vector{Union{String, Missing}}(undef, n)
    tso_abbreviations = Vector{Union{String, Missing}}(undef, n)
    voltage_levels    = Vector{Union{String, Missing}}(undef, n)
    quantity          = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return GridCapacityMapDSOResponseAPI("MW",
            dso_abbreviations, dso_names, tso_abbreviations, voltage_levels, quantity,
            DateTime(0), DateTime(0), Month(1))
    end

    for (i, r) in enumerate(records)
        da = get(r, "DSO_station_abbreviation", missing)
        dso_abbreviations[i] = isnothing(da) ? missing : string(da)
        dn = get(r, "DSO_station_name", missing)
        dso_names[i]         = isnothing(dn) ? missing : string(dn)
        ta = get(r, "TSO_station_abbreviation", missing)
        tso_abbreviations[i] = isnothing(ta) ? missing : string(ta)
        vl = get(r, "voltage_level_kv", missing)
        voltage_levels[i]    = isnothing(vl) ? missing : string(vl)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return GridCapacityMapDSOResponseAPI(
        "MW", dso_abbreviations, dso_names, tso_abbreviations, voltage_levels, quantity,
        _parse_datetime(get(records[end], "publication_date", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "publication_date", "1970-01-01T00:00:00")),
        Month(1),
    )
end

function _prepare_api(start, stop, zone, dt::GridCapacityMapDSO; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:GridCapacityMapTSO}; currency::Symbol=:EUR)
    num_cols = [:available_capacity_MW,
                :available_capacity_solar_at_100_MW_in_percent,
                :available_capacity_solar_at_300_MW_in_percent,
                :available_capacity_wind_at_100_MW_in_percent,
                :available_capacity_wind_at_300_MW_in_percent,
                :latitude, :longitude]

    n = length(records)
    tso_abbreviations  = Vector{Union{String, Missing}}(undef, n)
    tso_names          = Vector{Union{String, Missing}}(undef, n)
    grid_preconditions = Vector{Union{String, Missing}}(undef, n)
    voltage_levels     = Vector{Union{String, Missing}}(undef, n)
    quantity           = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return GridCapacityMapTSOResponseAPI("MW",
            tso_abbreviations, tso_names, grid_preconditions, voltage_levels, quantity,
            DateTime(0), DateTime(0), Month(1))
    end

    for (i, r) in enumerate(records)
        ta = get(r, "TSO_station_abbreviation", missing)
        tso_abbreviations[i]  = isnothing(ta) ? missing : string(ta)
        tn = get(r, "TSO_station_name", missing)
        tso_names[i]          = isnothing(tn) ? missing : string(tn)
        gp = get(r, "grid_precondition", missing)
        grid_preconditions[i] = isnothing(gp) ? missing : string(gp)
        vl = get(r, "voltage_level_kv", missing)
        voltage_levels[i]     = isnothing(vl) ? missing : string(vl)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return GridCapacityMapTSOResponseAPI(
        "MW", tso_abbreviations, tso_names, grid_preconditions, voltage_levels, quantity,
        _parse_datetime(get(records[end], "publication_date", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "publication_date", "1970-01-01T00:00:00")),
        Month(1),
    )
end

function _prepare_api(start, stop, zone, dt::GridCapacityMapTSO; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _get_data(records, ::Type{<:ConnectionPointsInGrid}; currency::Symbol=:EUR)
    n = length(records)
    codes             = Vector{Union{String, Missing}}(undef, n)
    names             = Vector{Union{String, Missing}}(undef, n)
    municipality_nos  = Vector{Union{String, Missing}}(undef, n)
    municipalities    = Vector{Union{String, Missing}}(undef, n)
    region_names      = Vector{Union{String, Missing}}(undef, n)
    net_company_names = Vector{Union{String, Missing}}(undef, n)
    quantity          = Dict(
        :ConnectionPointLatitude  => Vector{Union{Float64, Missing}}(undef, n),
        :ConnectionPointLongitude => Vector{Union{Float64, Missing}}(undef, n),
    )

    if n == 0
        return ConnectionPointsInGridResponseAPI("geo",
            codes, names, municipality_nos, municipalities, region_names, net_company_names,
            quantity, DateTime(0), DateTime(0), Day(0))
    end

    for (i, r) in enumerate(records)
        c = get(r, "ConnectionPointCode", missing)
        codes[i]             = isnothing(c) ? missing : string(c)
        nm = get(r, "ConnectionPointName", missing)
        names[i]             = isnothing(nm) ? missing : string(nm)
        mn = get(r, "MunicipalityNo", missing)
        municipality_nos[i]  = isnothing(mn) ? missing : string(mn)
        m = get(r, "Municipality", missing)
        municipalities[i]    = isnothing(m) ? missing : string(m)
        rn = get(r, "RegionName", missing)
        region_names[i]      = isnothing(rn) ? missing : string(rn)
        nc = get(r, "NetCompanyName", missing)
        net_company_names[i] = isnothing(nc) ? missing : string(nc)
        lat = r["ConnectionPointLatitude"]
        quantity[:ConnectionPointLatitude][i]  = isnothing(lat) ? missing : Float64(lat)
        lon = r["ConnectionPointLongitude"]
        quantity[:ConnectionPointLongitude][i] = isnothing(lon) ? missing : Float64(lon)
    end

    return ConnectionPointsInGridResponseAPI(
        "geo", codes, names, municipality_nos, municipalities, region_names, net_company_names,
        quantity, DateTime(0), DateTime(0), Day(0),
    )
end

function _prepare_api(start, stop, zone, dt::ConnectionPointsInGrid; kwargs...)
    # Static dataset — no time range; ignore start/stop and fetch all records
    dataset_name = _dict_dataset_name[dt]
    currency = get(kwargs, :currency, :EUR)
    query_params = Dict{String, String}(
        "limit"  => string(_default_page_size),
        "offset" => "0",
    )
    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

function _get_data(records, ::Type{<:Transmissionlines}; currency::Symbol=:EUR)
    price_cols = currency == :EUR ?
        [:CongestionIncomeEUR, :HomePriceEUR, :ConnectedPriceEUR] :
        [:CongestionIncomeDKK, :HomePriceDKK, :ConnectedPriceDKK]
    num_cols = [:ImportCapacity, :ExportCapacity,
                :ScheduledExchangeDayAhead, :ScheduledExchangeIntraday,
                :PhysicalExchangeNonvalidated, :PhysicalExchangeSettlement,
                price_cols...]

    n = length(records)
    connected_areas = Vector{Union{String, Missing}}(undef, n)
    quantity        = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return TransmissionlinesResponseAPI("Unknown", "mixed",
            connected_areas, quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        ca = get(r, "ConnectedArea", missing)
        connected_areas[i] = isnothing(ca) ? missing : string(ca)
        for k in num_cols
            v = r[k]
            quantity[k][i] = isnothing(v) ? missing : Float64(v)
        end
    end

    return TransmissionlinesResponseAPI(
        get(records[1], "PriceArea", "Unknown"), "mixed",
        connected_areas, quantity,
        _parse_datetime(get(records[end], "HourUTC", "1970-01-01T00:00:00")),
        _parse_datetime(get(records[1],   "HourUTC", "1970-01-01T00:00:00")),
        Hour(1),
    )
end

function _prepare_api(start, stop, zone, dt::Transmissionlines; kwargs...)
    return _prepare_api_pricezone(start, stop, zone, dt; kwargs...)
end

# ============================================================
# Gas datasets
# ============================================================

# ── _prepare_api_gasday ──────────────────────────────────────
"""
    _prepare_api_gasday(start, stop, dt; kwargs...) -> ResponseAPI

Request builder for datasets with `GasDay` time column (date-only format).
"""
function _prepare_api_gasday(
    start    :: DateTime,
    stop     :: DateTime,
    dt       :: DatasetType;
    columns  :: Union{Nothing, Vector{String}} = nothing,
    sort     :: Union{Nothing, String}         = nothing,
    currency :: Symbol                         = :EUR,
)
    dataset_name = _dict_dataset_name[dt]

    query_params = Dict{String, String}(
        "start"  => Dates.format(start, "yyyy-mm-dd"),
        "end"    => Dates.format(stop,  "yyyy-mm-dd"),
        "limit"  => string(_default_page_size),
        "offset" => "0",
    )
    if !isnothing(columns)
        query_params["columns"] = join(columns, ",")
    end
    if !isnothing(sort)
        query_params["sort"] = sort
    end

    records = _base_api_request(EnerginetAPI(), "dataset/" * dataset_name; query_params=query_params)["records"]
    return _get_data(records, typeof(dt); currency=currency)
end

# ── _prepare_api dispatch ────────────────────────────────────

function _prepare_api(start, stop, zone, dt::EntryExitGasquality; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::GasComposition; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::GasCapacityUsage; kwargs...)
    return _prepare_api_gasday(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::GasSystemCommercialBalance; kwargs...)
    return _prepare_api_gasday(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::GasDailyBalancingPrice; kwargs...)
    return _prepare_api_gasday(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::StorageCapacity; kwargs...)
    return _prepare_api_gasday(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::StorageNomination; kwargs...)
    return _prepare_api_nozone(start, stop, dt; kwargs...)
end

function _prepare_api(start, stop, zone, dt::StorageAvailablePct; kwargs...)
    return _prepare_api_gasday(start, stop, dt; kwargs...)
end

# ── _get_data parsers ────────────────────────────────────────

function _get_data(records, ::Type{<:EntryExitGasquality}; currency::Symbol=:EUR)
    num_cols = Symbol.(["GrossCalorificValueMJ", "GrossCalorificValuekWh",
                         "NetCalorificValueMJ",   "NetCalorificValuekWh",
                         "WobbeIndexMJ",          "WobbeIndexkWh",
                         "NormalDensity",         "StationFlow",
                         "StationFlow_kWh",       "RelativeDensity"])
    # filter to cols present in first record
    if !isempty(records)
        present = Set(Symbol.(string.(keys(records[1]))))
        num_cols = filter(c -> c in present, num_cols)
    end

    n = length(records)
    entry_exit_points = Vector{Union{String, Missing}}(undef, n)
    quantity          = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return EntryExitGasqualityResponseAPI("MJ/kWh", entry_exit_points, quantity,
            DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        ep = get(r, "EntryExitPoint", missing)
        entry_exit_points[i] = isnothing(ep) ? missing : string(ep)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return EntryExitGasqualityResponseAPI(
        "MJ/kWh", entry_exit_points, quantity,
        _parse_datetime(string(records[end]["HourUTC"])),
        _parse_datetime(string(records[1]["HourUTC"])),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:GasComposition}; currency::Symbol=:EUR)
    num_cols = Symbol.(["Methane", "Ethane", "Propane", "IButane", "NButane",
                         "IPentane", "NPentane", "Hexane_plus", "CarbonDioxide",
                         "Nitrogen", "Oxygen", "GrossCalorificValueMJ", "NetCalorificValueMJ",
                         "WobbeIndexMJ", "NormalDensity", "RelativeDensity", "MethaneNumber",
                         "WaterDewPoint", "HydrocarbonDewPoint", "HydrogenSulphide",
                         "TotalSulphur"])
    if !isempty(records)
        present = Set(Symbol.(string.(keys(records[1]))))
        num_cols = filter(c -> c in present, num_cols)
    end

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return GasCompositionResponseAPI("mixed", quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return GasCompositionResponseAPI(
        "mixed", quantity,
        _parse_datetime(string(records[end]["HourUTC"])),
        _parse_datetime(string(records[1]["HourUTC"])),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:GasCapacityUsage}; currency::Symbol=:EUR)
    num_cols = [:MarketableCapacityFirm, :MarketableCapacityInterruptible,
                :CapacityFirm, :CapacityInterruptible,
                :BookedFirm, :BookedInterruptible]

    n = length(records)
    descriptions = Vector{Union{String, Missing}}(undef, n)
    directions   = Vector{Union{String, Missing}}(undef, n)
    eic_codes    = Vector{Union{String, Missing}}(undef, n)
    quantity     = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return GasCapacityUsageResponseAPI("kWh/d", descriptions, directions, eic_codes,
            quantity, DateTime(0), DateTime(0), Day(1))
    end

    for (i, r) in enumerate(records)
        d = get(r, "Description", missing)
        descriptions[i] = isnothing(d) ? missing : string(d)
        dir = get(r, "Direction", missing)
        directions[i]   = isnothing(dir) ? missing : string(dir)
        ec = get(r, "EICCode", missing)
        eic_codes[i]    = isnothing(ec) ? missing : string(ec)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return GasCapacityUsageResponseAPI(
        "kWh/d", descriptions, directions, eic_codes, quantity,
        _parse_datetime(string(records[end]["GasDay"])),
        _parse_datetime(string(records[1]["GasDay"])),
        Day(1),
    )
end

function _get_data(records, ::Type{<:GasSystemCommercialBalance}; currency::Symbol=:EUR)
    num_cols = [:greenZoneMin, :greenZoneMax, :Balance]

    n = length(records)
    balance_types = Vector{Union{String, Missing}}(undef, n)
    product_codes = Vector{Union{String, Missing}}(undef, n)
    created_dates = Vector{Union{String, Missing}}(undef, n)
    quantity      = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return GasSystemCommercialBalanceResponseAPI("kWh", balance_types, product_codes,
            created_dates, quantity, DateTime(0), DateTime(0), Day(1))
    end

    for (i, r) in enumerate(records)
        bt = get(r, "BalanceType", missing)
        balance_types[i] = isnothing(bt) ? missing : string(bt)
        pc = get(r, "ProductCode", missing)
        product_codes[i] = isnothing(pc) ? missing : string(pc)
        cd = get(r, "Created", missing)
        created_dates[i] = isnothing(cd) ? missing : string(cd)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return GasSystemCommercialBalanceResponseAPI(
        "kWh", balance_types, product_codes, created_dates, quantity,
        _parse_datetime(string(records[end]["GasDay"])),
        _parse_datetime(string(records[1]["GasDay"])),
        Day(1),
    )
end

function _get_data(records, ::Type{<:GasDailyBalancingPrice}; currency::Symbol=:EUR)
    eur_cols = [:EEXSpotIndexEUR_MWh, :EEXWithinDayEUR_MWh]
    dkk_cols = [:SalesPriceDKK_kWh, :PurchasePriceDKK_kWh, :NeutralGasPriceDKK_kWh,
                :EEXHighestPricePurchaseDKK_kWh, :EEXLowestPriceSaleDKK_kWh,
                :MarginalSalePriceDKK_kWh, :MarginalPurchasePriceDKK_kWh, :THEPriceDKK_kWh]
    num_cols = vcat([:ExchangeRateEUR_DKK], eur_cols, dkk_cols)

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return GasDailyBalancingPriceResponseAPI("mixed", quantity, DateTime(0), DateTime(0), Day(1))
    end

    for (i, r) in enumerate(records)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return GasDailyBalancingPriceResponseAPI(
        "mixed", quantity,
        _parse_datetime(string(records[end]["GasDay"])),
        _parse_datetime(string(records[1]["GasDay"])),
        Day(1),
    )
end

function _get_data(records, ::Type{<:StorageCapacity}; currency::Symbol=:EUR)
    num_cols = [:CapacityVolumeTechnical, :CapacityVolumeReserved, :CapacityVolumeReservedTSO,
                :CapacityVolumeAvailable,
                :CapacityInjectionTechnical, :CapacityInjectionReserved,
                :CapacityInjectionReservedTSO, :CapacityInjectionAvailable,
                :CapacityWithdrawalTechnical, :CapacityWithdrawalReserved,
                :CapacityWithdrawalReservedTSO, :CapacityWithdrawalAvailable]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return StorageCapacityResponseAPI("kWh", quantity, DateTime(0), DateTime(0), Day(1))
    end

    for (i, r) in enumerate(records)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return StorageCapacityResponseAPI(
        "kWh", quantity,
        _parse_datetime(string(records[end]["GasDay"])),
        _parse_datetime(string(records[1]["GasDay"])),
        Day(1),
    )
end

function _get_data(records, ::Type{<:StorageNomination}; currency::Symbol=:EUR)
    num_cols = [:NominationInjectionFirm, :NominationInjectionInterruptible,
                :NominationWithdrawalFirm, :NominationWithdrawalInterruptible]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return StorageNominationResponseAPI("kWh/h", quantity, DateTime(0), DateTime(0), Hour(1))
    end

    for (i, r) in enumerate(records)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return StorageNominationResponseAPI(
        "kWh/h", quantity,
        _parse_datetime(string(records[end]["HourUTC"])),
        _parse_datetime(string(records[1]["HourUTC"])),
        Hour(1),
    )
end

function _get_data(records, ::Type{<:StorageAvailablePct}; currency::Symbol=:EUR)
    num_cols = [:CapProcInjExpected, :CapProcInjActual,
                :CapProcWitExpected, :CapProcWitActual]

    n = length(records)
    quantity = Dict(k => Vector{Union{Float64, Missing}}(undef, n) for k in num_cols)

    if n == 0
        return StorageAvailablePctResponseAPI("%", quantity, DateTime(0), DateTime(0), Day(1))
    end

    for (i, r) in enumerate(records)
        for k in num_cols
            v = get(r, string(k), missing)
            quantity[k][i] = (isnothing(v) || ismissing(v)) ? missing : Float64(v)
        end
    end

    return StorageAvailablePctResponseAPI(
        "%", quantity,
        _parse_datetime(string(records[end]["GasDay"])),
        _parse_datetime(string(records[1]["GasDay"])),
        Day(1),
    )
end
