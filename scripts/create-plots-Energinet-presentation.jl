# Required packages for data processing and analysis
using EnerginetData
using Revise
using DataFrames
using CategoricalArrays
using Statistics
using Dates
using Makie
using Makie.LaTeXStrings
using AlgebraOfGraphics
using CairoMakie
using MathTeXEngine

# Setting latex theme
set_theme!(
    fonts = (
        regular = texfont(),
        bold = texfont(:bold),
        italic = texfont(:italic),
        bold_italic = texfont(:bolditalic)
    )
)

function generate_plot_up_or_down(name_dataset::String, savefile::String, col::Vector{Symbol}; time_col::Symbol=:HourDK, UpOrDown::String="Down", plot_limits=[(nothing, nothing, 0, 4e7), (nothing, nothing, 0, 300)], kwargs...)
    @assert length(col) == 2 "col must have exactly two elements"

    if name_dataset in ["AfrrReservesNordic"]
        type_dataset = "aFRR"
    elseif name_dataset in ["FcrNdDK2"]
        type_dataset = "FCR"
    elseif name_dataset in ["mFRRCapacityMarket"]
        type_dataset = "mFRR"
    else
        error("Unsupported dataset type for plotting")
    end

    # Initialize API client and fetch dataset metadata
    _api = EnerginetData.EnerginetAPI()
    rp = EnerginetData.get_datasets(_api, name_dataset; include_discontinued=true) 
    
    # Fetch the actual time series data from the API
    d = EnerginetData._fetch_api_data_timeseries(rp; kwargs...) 
    
    # Helper function: calculates reverse cumulative sum of product
    # Used for creating cumulative effect calculations (e.g., running totals from end to start)
    data_cumsum(x, y) = reverse(x .* y) |> cumsum |> reverse

    # Convert time column to proper DateTime format
    transform!(
        d, 
        time_col => (x -> Dates.DateTime.(x)) => :DateHour
    )
    
    # Calculate cumulative sum product of the two specified columns
    transform!(d, 
        [col[1], col[2]] => ((x, y) -> data_cumsum(x, y)) => :CumSumProd
    )
    
    # Add categorical weekday abbreviations for grouping/plotting
    transform!(d, :DateHour => (x -> categorical(Dates.dayabbr.(x))) => :WeekDayTmp)
    
    # Extract date component (without time) for daily aggregations
    transform!(d, :DateHour => (x -> Dates.Date.(x)) => :Date)

    return _save_figure(d, type_dataset, savefile, col; UpOrDown=UpOrDown, plot_limits=plot_limits), rp
  
end

function _save_figure(processed_data::DataFrame, type_dataset::String, savefile::String, col::Vector{Symbol}; UpOrDown::String="Down", plot_limits=[(nothing, nothing, 0, 4e7), (nothing, nothing, 0, 300)])
    @assert UpOrDown in ["Up", "Down"] "UpOrDown must be either 'Up' or 'Down'"
    @assert length(col) == 2 "col must have exactly two elements"
    @assert length(unique(processed_data[:, :PriceArea])) == 1 "There must be exactly one unique PriceArea value"

    price_area = first(processed_data[:, :PriceArea])

    if type_dataset == "aFRR"
        title_text = UpOrDown == "Up" ? "Up aFRR Regulation ($(price_area))" : "Down aFRR Regulation ($(price_area))"
        _ylabel = UpOrDown == "Up" ? L"\text{aFRR Up Purchased (MW)}" : L"\text{aFRR Down Purchased (MW)}"
    end

    if type_dataset == "FCR"
        title_text = "FCR-D Regulation ($(price_area))" 
        _ylabel = L"\text{FCR-D Purchased (MW)}" 
    end

    if type_dataset == "mFRR"
        title_text = UpOrDown == "Up" ? "Up mFRR Regulation ($(price_area))" : "Down mFRR Regulation ($(price_area))"
        _ylabel = UpOrDown == "Up" ? L"\text{mFRR Up Purchased (MW)}" : L"\text{mFRR Down Purchased (MW)}"
    end


    h = Figure(; 
        size = (800, 600), backgroundcolor = :white,
        title = title_text
    )

    ## Position [1,1]
        
    h_layer = data(processed_data)*mapping(
        :DateHour,
        :CumSumProd => L"\text{Expenditure (M EUR)}",
    ) * visual(Lines, linewidth = 2, color = :blue)

       
    draw!(h[1,1], 
        h_layer,
        axis = (;
            xticklabelcolor = :black, 
            xticklabelrotation = π/3,
            xlabel = "",
            limits = plot_limits[1],
            ytickformat = values -> ["$(round(value/1e6, digits=1))M" for value in values]  # Format y-ticks in millions
        )
    )


    # Figure at position 1,2

    ax1 = Axis(
        h[1,2:3],
        ylabel = _ylabel,
        yaxisposition = :left,
        ylabelcolor = :blue,
        yticklabelcolor = :blue,

        xticklabelcolor = :black,
        xticklabelrotation = π/3,
        limits = plot_limits[2],
    )

    ax2 = Axis(
        h[1,2:3],
        yaxisposition = :right,
        ylabelcolor = :red,
        yticklabelcolor = :red,
        ylabel = L"\text{Price (EUR)}",

        xticksvisible = false,
        xticklabelsvisible = false,
        limits = plot_limits[3],
    )

    linkaxes!(ax1, ax2)

   ℓ₁ = lines!(ax1, processed_data[:, :DateHour], processed_data[:, col[1]]; 
        label = _ylabel,
        color = :blue, 
        linewidth = 3
    )

    ℓ₂ = lines!(ax2, processed_data[:, :DateHour], processed_data[:, col[2]]; 
        label = "Price (EUR)", 
        color = :red, 
        alpha = 0.4, 
        linewidth = 1.5
    )

    Legend(
        h[1,2:3], 
        [ℓ₁, ℓ₂],
        [L"\text{Purchased (MW)}", L"\text{Price (EUR)}"],
        titles = "";
        position = :left, 
        labelsize = 10, 
        valign = :top, 
        halign = :right, 
        # framewidth = 2,
        unique = true
    )

    ## Position [2,1:4]
    _tmp = processed_data[: , [:DateHour, col[1], col[2], :WeekDayTmp, :Date, :CumSumProd]]

    aa = groupby(_tmp, [:Date])

    _tmp₂ = combine(aa, 
        col[1] => mean => :PurchasedAvg,
        col[2] => mean => :CapPriceEURAvg,
        :CumSumProd => first => :CumSumProdP,
        :WeekDayTmp => first => :WeekDay
    )

    transform!(_tmp₂, :CumSumProdP => (x -> -diff([x;0])) => :DailyExpenditure)
    transform!(_tmp₂, [:PurchasedAvg, :CapPriceEURAvg]=> ((x,y) -> x .* y) => :DailyExpenditureAvg)
    transform!(_tmp₂, :DailyExpenditureAvg => (x -> cumsum(x)) => :CumulativeExpenditureAvg)

    _tmp₃ = filter(row -> row.WeekDay == "Mon", _tmp₂)

    _layer = data(_tmp₃)*mapping(
        :Date => "",
        :DailyExpenditureAvg => "Avg. Daily Expenditure (k EUR)",
        color = :DailyExpenditure, 
        # row = :WeekDay
    ) * visual(Scatter)

    plt = draw!(h[2,1:3], 
        _layer,
        scales(Color = (; colormap = :valentine)),
        axis = (
            limits = plot_limits[4],
            ytickformat = values -> ["$(round(value/1e3, digits=2))k" for value in values],  # Format y-ticks in thousands
        ),
    )

    Colorbar(h[2,4], 
        colormap=:valentine, 
        colorrange = 
            extrema(
                _tmp₃[:, :DailyExpenditure]
            ), 
        label=L"\text{Daily Expenditure (k EUR)}",
        tickformat = values -> ["$(round(v/1e3, digits=1))k" for v in values]  # Format in thousands
    )

    Label(
        h[0,:],
        title_text, 
        fontsize = 20,
        halign = :center
    )

    Box(h[1:2, 1:4],
        strokecolor = :black,
        strokewidth = 3,
        color = :transparent,
        cornerradius = 10,
        height = 585,
        width = 780
    )

    # Save the figure if a filename is provided
    if !isempty(savefile)
        # Add .svg extension if not present
        filename = endswith(savefile, ".svg") ? savefile : savefile * ".svg"
        save(filename, h)
        @info "Figure saved as: $filename"
    end

    return h

end

# Intersting datasets for testing
frequency_datasets = Dict(
    :FCR => ["FcrDK1", "FcrNdDK2", "FcrReservesDK1", "FcrReservesDK2"],
    :aFRR => ["AfrrActivatedAutomatic", "AfrrEnergyActivated", "AfrrReservesDK1", "AfrrReservesNordic"],
    :FRR => ["FFRdemandDK2", "FFRDK2", "FFRpurchasedDK2"],
    :mFRR => ["mFRRCapacityMarket", "MfrrCapacityMarketExtra", "MfrrReservesDK1", "MfrrReservesDK2"]
)

opt_filter = [
    "{\"PriceArea\": [\"DK1\"]}",
    "{\"PriceArea\": [\"DK1\"]}",
    "{\"PriceArea\": [\"DK2\"], \"ProductName\": [\"FCR-D ned\"], \"AuctionType\": [\"Total\"]}",   
    "{\"PriceArea\": [\"DK1\"]}",
    "{\"PriceArea\": [\"DK1\"]}"
]

tmp_dic = Dict(
    :aFRR₊ => ["AfrrReservesNordic", "figures/afrr-plus.svg", [:aFRR_UpPurchased, :aFRR_UpCapPriceEUR], (4e7, 300, 300, 1e4), opt_filter[1], "Up"], 
    :aFRR₋ => ["AfrrReservesNordic", "figures/afrr-minus.svg", [:aFRR_DownPurchased, :aFRR_DownCapPriceEUR], (5e6, 300, 300, 1e3), opt_filter[2], "Down"], 
    :FCR => ["FcrNdDK2", "figures/fcr.svg", [:PurchasedVolumeTotal, :PriceTotalEUR], (4e7, 1e3, 1e3, 1e4), opt_filter[3], "Down"], 
    :mFRR₊ => ["mFRRCapacityMarket", "figures/mfrr-plus.svg", [:mFRR_UpPurchased, :mFRR_UpPriceEUR], (4e7, 1500, 1500, 3e4), opt_filter[4], "Up"], 
    :mFRR₋ => ["mFRRCapacityMarket", "figures/mfrr-minus.svg", [:mFRR_DownPurchased, :mFRR_DownPriceEUR], (3e5, 150, 150, 6e2), opt_filter[5], "Down"], 
)

res = []

rp = []

for (key, value) in tmp_dic
    @info "Generating plot for: $key"
    _, tmp_rp = generate_plot_up_or_down(value[1], 
                             value[2], 
                             value[3]; 
                             UpOrDown = value[6],
                             plot_limits = [
                                (nothing, nothing, 0, value[4][1]),
                                (nothing, nothing, 0, value[4][2]),
                                (nothing, nothing, 0, value[4][3]),
                                (nothing, nothing, 0, value[4][4])
                            ], 
                            limit = 10000,
                            filter = value[5]
                        )
    # append!(rp, tmp_rp)
end
