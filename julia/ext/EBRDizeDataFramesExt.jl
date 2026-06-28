module EBRDizeDataFramesExt

using EBRDize
using DataFrames

# Return a `DataFrame` directly for `DataFrame` input (the core `ebrdize` returns a
# column-table NamedTuple, which already round-trips via `DataFrame(result)`).
function EBRDize.ebrdize(df::DataFrame, country_column::Symbol; kwargs...)
    DataFrame(EBRDize._ebrdize(df, country_column; kwargs...))
end

end # module EBRDizeDataFramesExt
