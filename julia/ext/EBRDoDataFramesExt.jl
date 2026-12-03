module EBRDoDataFramesExt

using EBRDo
using DataFrames

# Return a `DataFrame` directly for `DataFrame` input (the core `ebrdo` returns a
# column-table NamedTuple, which already round-trips via `DataFrame(result)`).
function EBRDo.ebrdo(df::DataFrame, country_column::Symbol; kwargs...)
    DataFrame(EBRDo._ebrdo(df, country_column; kwargs...))
end

end # module EBRDoDataFramesExt
