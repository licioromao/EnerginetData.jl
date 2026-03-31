########################################################
#           API configuration
########################################################

const _energinet_api = Dict(
    :baseurl => "https://api.energidataservice.dk",
    :timeout => 30,
    :headers => Dict("Accept" => "application/json",
                     "User-Agent" => "EnerginetData.jl"),
)

# Default page size for paginated dataset requests
const _default_page_size = 10_000

########################################################
#           Dispatch dictionaries
#   Populated by individual dataset files when added.
########################################################

# Maps DatasetType instance → max date window before get_data chunks the request.
const _dict_break_calls = Dict(
    AFRRCapacityMarket()      => Month(6),
    mFRRCapacityMarket()      => Month(6),
    MfrrCapacityMarketExtra() => Month(6),
    FcrDK1()                       => Month(6),
    FFRDK2()                       => Month(6),
    FcrNdDK2()                     => Month(6),
    FFRDemandDK2()                 => Month(6),
    InertiaNordicSyncharea()       => Month(6),
    ImbalancePrice()               => Month(6),
    MfrrEnergyActivationMarket()   => Month(6),
    CountertradeIntraday()         => Month(6),
    AfrrEnergyActivation()         => Month(1),
    AfrrLfcActivationLimits()      => Month(1),
    AfrrPicassoCorrections()       => Month(1),
    AfrrBorderATC()                => Month(1),
    DayAheadPrices()                       => Month(6),
    ForeignExchange()                      => Month(6),
    ElectricityProdex5Min()                => Month(1),
    GenerationProdTypeExchange()           => Month(6),
    ProductionConsumptionSettlement()      => Month(6),
    ProductionRegionHour()                 => Month(6),
    Forecasts5Min()                        => Month(1),
    PowerSystemRightNow()                  => Month(1),
    ConsumptionGridAreaHour()              => Month(6),
    ConsumptionConsumerCategoryHour()      => Month(6),
    ConsumptionConsumerCategoryMonth()     => Month(24),
    PrivateConsumptionHeatingHour()        => Month(6),
    PrivateConsumptionHeatingMonth()       => Month(24),
    PrivateConsumptionHeatingNationalHour() => Month(6),
    ConsumptionDK3619IndustryHour()        => Month(6),
    ConsumptionDK10IndustryYear()          => Year(5),
    CO2Emis()                              => Month(1),
    CO2EmisProg()                          => Month(1),
    ConsumptionCoverageLocationBased()     => Month(6),
    ConsumptionCoverageTransmission()      => Month(6),
    ConsumptionCoverageNationalDecl()      => Month(6),
    DeclarationGridEmission()              => Month(6),
    DeclarationGridEmissionVer()           => Month(6),
    DeclarationGridmix()                   => Month(3),
    DeclarationGridmixVer()                => Month(3),
    DeclarationTransmissionEmission()      => Month(6),
    DeclarationTransmissionEmissionVer()   => Month(6),
    DeclarationTransmissionGridmix()       => Month(3),
    DeclarationTransmissionGridmixVer()    => Month(3),
    DeclarationProduction()                => Month(3),
    DeclarationProductionVersion()         => Month(3),
    DeclarationImport()                    => Year(10),
    ProductionTypesImport()                => Month(6),
    ReCoverageMunicipality()               => Month(3),
    CapacityPerMunicipality()              => Month(24),
    DatahubMeasuringPointStatsMunicipality() => Month(24),
    GridCapacityMapDSO()    => Month(12),
    GridCapacityMapTSO()    => Month(12),
    ConnectionPointsInGrid() => Year(1),
    Transmissionlines()     => Month(6),
    EntryExitGasquality()        => Month(6),
    GasComposition()             => Month(6),
    GasCapacityUsage()           => Month(6),
    GasSystemCommercialBalance() => Month(6),
    GasDailyBalancingPrice()     => Month(6),
    StorageCapacity()            => Month(6),
    StorageNomination()          => Month(6),
    StorageAvailablePct()        => Month(6),
)

# Maps DatasetType instance → Energinet dataset name string (path segment in /dataset/{name}).
const _dict_dataset_name = Dict(
    AFRRCapacityMarket()      => "AfrrReservesNordic",
    mFRRCapacityMarket()      => "mFRRCapacityMarket",
    MfrrCapacityMarketExtra() => "MfrrCapacityMarketExtra",
    FcrDK1()                       => "FcrDK1",
    FFRDK2()                       => "FFRDK2",
    FcrNdDK2()                     => "FcrNdDK2",
    FFRDemandDK2()                 => "FFRDemandDK2",
    InertiaNordicSyncharea()       => "InertiaNordicSyncharea",
    ImbalancePrice()               => "ImbalancePrice",
    MfrrEnergyActivationMarket()   => "MfrrEnergyActivationMarket",
    CountertradeIntraday()         => "CountertradeIntraday_v2",
    AfrrEnergyActivation()         => "AfrrEnergyActivation",
    AfrrLfcActivationLimits()      => "AfrrLfcActivationLimits",
    AfrrPicassoCorrections()       => "AfrrPicassoCorrections",
    AfrrBorderATC()                => "AfrrBorderAvailableTransferCapacity",
    DayAheadPrices()                       => "DayAheadPrices",
    ForeignExchange()                      => "ForeignExchange",
    ElectricityProdex5Min()                => "ElectricityProdex5MinRealtime",
    GenerationProdTypeExchange()           => "GenerationProdTypeExchange",
    ProductionConsumptionSettlement()      => "ProductionConsumptionSettlement",
    ProductionRegionHour()                 => "ProductionRegionHour",
    Forecasts5Min()                        => "Forecasts_5Min",
    PowerSystemRightNow()                  => "PowerSystemRightNow",
    ConsumptionGridAreaHour()              => "ConsumptionGridAreaHour",
    ConsumptionConsumerCategoryHour()      => "ConsumptionConsumerCategoryHour",
    ConsumptionConsumerCategoryMonth()     => "ConsumptionConsumerCategoryMonth",
    PrivateConsumptionHeatingHour()        => "PrivateConsumptionHeatingHour",
    PrivateConsumptionHeatingMonth()       => "PrivateConsumptionHeatingMonth",
    PrivateConsumptionHeatingNationalHour() => "PrivateConsumptionHeatingNationalHour",
    ConsumptionDK3619IndustryHour()        => "ConsumptionDK3619IndustryHour",
    ConsumptionDK10IndustryYear()          => "ConsumptionDK10IndustryYear",
    CO2Emis()                              => "CO2Emis",
    CO2EmisProg()                          => "CO2EmisProg",
    ConsumptionCoverageLocationBased()     => "ConsumptionCoverageLocationBased",
    ConsumptionCoverageTransmission()      => "ConsumptionCoverageTransmission",
    ConsumptionCoverageNationalDecl()      => "ConsumptionCoverageNationalDecl",
    DeclarationGridEmission()              => "DeclarationGridEmission",
    DeclarationGridEmissionVer()           => "DeclarationGridEmissionVer",
    DeclarationGridmix()                   => "DeclarationGridmix",
    DeclarationGridmixVer()                => "DeclarationGridmixVer",
    DeclarationTransmissionEmission()      => "DeclarationTransmissionEmission",
    DeclarationTransmissionEmissionVer()   => "DeclarationTransmissionEmissionVer",
    DeclarationTransmissionGridmix()       => "DeclarationTransmissionGridmix",
    DeclarationTransmissionGridmixVer()    => "DeclarationTransmissionGridmixVer",
    DeclarationProduction()                => "DeclarationProduction",
    DeclarationProductionVersion()         => "DeclarationProductionVersion",
    DeclarationImport()                    => "DeclarationImport",
    ProductionTypesImport()                => "ProductionTypesImport",
    ReCoverageMunicipality()               => "ReCoverageMunicipality",
    CapacityPerMunicipality()              => "CapacityPerMunicipality",
    DatahubMeasuringPointStatsMunicipality() => "DatahubMeasuringPointStatisticsMunicipality",
    GridCapacityMapDSO()    => "GridCapacityMapDSO",
    GridCapacityMapTSO()    => "GridCapacityMapTSO",
    ConnectionPointsInGrid() => "ConnectionPointsInGrid",
    Transmissionlines()     => "Transmissionlines",
    EntryExitGasquality()        => "EntryExitGasquality",
    GasComposition()             => "GasComposition",
    GasCapacityUsage()           => "GasCapacityUsage",
    GasSystemCommercialBalance() => "GasSystemCommercialBalance",
    GasDailyBalancingPrice()     => "GasDailyBalancingPrice",
    StorageCapacity()            => "StorageCapacity",
    StorageNomination()          => "StorageNomination",
    StorageAvailablePct()        => "StorageAvailablePct",
)

const _dict_response_type = Dict{DatasetType, Type{<:ResponseAPI}}(
    AFRRCapacityMarket()      => AFRRCapacityMarketResponseAPI,
    mFRRCapacityMarket()      => mFRRCapacityMarketResponseAPI,
    MfrrCapacityMarketExtra() => MfrrCapacityMarketExtraResponseAPI,
    FcrDK1()                       => FcrDK1ResponseAPI,
    FFRDK2()                       => FFRDK2ResponseAPI,
    FcrNdDK2()                     => FcrNdDK2ResponseAPI,
    FFRDemandDK2()                 => FFRDemandDK2ResponseAPI,
    InertiaNordicSyncharea()       => InertiaNordicSynchareaResponseAPI,
    ImbalancePrice()               => ImbalancePriceResponseAPI,
    MfrrEnergyActivationMarket()   => MfrrEnergyActivationMarketResponseAPI,
    CountertradeIntraday()         => CountertradeIntradayResponseAPI,
    AfrrEnergyActivation()         => AfrrEnergyActivationResponseAPI,
    AfrrLfcActivationLimits()      => AfrrLfcActivationLimitsResponseAPI,
    AfrrPicassoCorrections()       => AfrrPicassoCorrectionsResponseAPI,
    AfrrBorderATC()                => AfrrBorderATCResponseAPI,
    DayAheadPrices()                       => DayAheadPricesResponseAPI,
    ForeignExchange()                      => ForeignExchangeResponseAPI,
    ElectricityProdex5Min()                => ElectricityProdex5MinResponseAPI,
    GenerationProdTypeExchange()           => GenerationProdTypeExchangeResponseAPI,
    ProductionConsumptionSettlement()      => ProductionConsumptionSettlementResponseAPI,
    ProductionRegionHour()                 => ProductionRegionHourResponseAPI,
    Forecasts5Min()                        => Forecasts5MinResponseAPI,
    PowerSystemRightNow()                  => PowerSystemRightNowResponseAPI,
    ConsumptionGridAreaHour()              => ConsumptionGridAreaHourResponseAPI,
    ConsumptionConsumerCategoryHour()      => ConsumptionConsumerCategoryHourResponseAPI,
    ConsumptionConsumerCategoryMonth()     => ConsumptionConsumerCategoryMonthResponseAPI,
    PrivateConsumptionHeatingHour()        => PrivateConsumptionHeatingHourResponseAPI,
    PrivateConsumptionHeatingMonth()       => PrivateConsumptionHeatingMonthResponseAPI,
    PrivateConsumptionHeatingNationalHour() => PrivateConsumptionHeatingNationalHourResponseAPI,
    ConsumptionDK3619IndustryHour()        => ConsumptionDK3619IndustryHourResponseAPI,
    ConsumptionDK10IndustryYear()          => ConsumptionDK10IndustryYearResponseAPI,
    CO2Emis()                              => CO2EmisResponseAPI,
    CO2EmisProg()                          => CO2EmisResponseAPI,
    ConsumptionCoverageLocationBased()     => ConsumptionCoverageResponseAPI,
    ConsumptionCoverageTransmission()      => ConsumptionCoverageResponseAPI,
    ConsumptionCoverageNationalDecl()      => ConsumptionCoverageNationalResponseAPI,
    DeclarationGridEmission()              => DeclarationEmissionResponseAPI,
    DeclarationGridEmissionVer()           => DeclarationEmissionResponseAPI,
    DeclarationGridmix()                   => DeclarationGridmixResponseAPI,
    DeclarationGridmixVer()                => DeclarationGridmixResponseAPI,
    DeclarationTransmissionEmission()      => DeclarationEmissionResponseAPI,
    DeclarationTransmissionEmissionVer()   => DeclarationEmissionResponseAPI,
    DeclarationTransmissionGridmix()       => DeclarationGridmixResponseAPI,
    DeclarationTransmissionGridmixVer()    => DeclarationGridmixResponseAPI,
    DeclarationProduction()                => DeclarationProductionResponseAPI,
    DeclarationProductionVersion()         => DeclarationProductionResponseAPI,
    DeclarationImport()                    => DeclarationImportResponseAPI,
    ProductionTypesImport()                => ProductionTypesImportResponseAPI,
    ReCoverageMunicipality()               => ReCoverageMunicipalityResponseAPI,
    CapacityPerMunicipality()              => CapacityPerMunicipalityResponseAPI,
    DatahubMeasuringPointStatsMunicipality() => DatahubMeasuringPointStatsMunicipalityResponseAPI,
    GridCapacityMapDSO()    => GridCapacityMapDSOResponseAPI,
    GridCapacityMapTSO()    => GridCapacityMapTSOResponseAPI,
    ConnectionPointsInGrid() => ConnectionPointsInGridResponseAPI,
    Transmissionlines()     => TransmissionlinesResponseAPI,
    EntryExitGasquality()        => EntryExitGasqualityResponseAPI,
    GasComposition()             => GasCompositionResponseAPI,
    GasCapacityUsage()           => GasCapacityUsageResponseAPI,
    GasSystemCommercialBalance() => GasSystemCommercialBalanceResponseAPI,
    GasDailyBalancingPrice()     => GasDailyBalancingPriceResponseAPI,
    StorageCapacity()            => StorageCapacityResponseAPI,
    StorageNomination()          => StorageNominationResponseAPI,
    StorageAvailablePct()        => StorageAvailablePctResponseAPI,
)

# Maps DatasetType instance → Bool: does this dataset require offset-based pagination?
const _dict_needs_pagination = Dict{DatasetType, Bool}(
    AfrrEnergyActivation()    => true,
    AfrrLfcActivationLimits() => true,
    AfrrPicassoCorrections()  => true,
    AfrrBorderATC()           => true,
    PowerSystemRightNow()     => true,
)

########################################################
#           Datetime helper
########################################################

"""
    _parse_datetime(date_str::String) -> DateTime

Parse datetime strings from common API formats (ISO 8601, space-separated, date-only, etc.).
Returns a `DateTime` or throws an error if no format matches.
"""
function _parse_datetime(date_str::String)
    formats = [
        "yyyy-mm-ddTHH:MM:SS.sssZ",
        "yyyy-mm-ddTHH:MM:SS.sss",
        "yyyy-mm-ddTHH:MM:SSZ",
        "yyyy-mm-ddTHH:MM:SS",
        "yyyy-mm-dd HH:MM:SS",
        "yyyy-mm-dd",
        "dd/mm/yyyy HH:MM:SS",
        "mm/dd/yyyy HH:MM:SS",
    ]
    for fmt in formats
        try
            return DateTime(date_str, DateFormat(fmt))
        catch ArgumentError
            continue
        end
    end
    try
        return DateTime(date_str)
    catch
        error("Unable to parse date string: $date_str")
    end
end
