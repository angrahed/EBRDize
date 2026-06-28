# Tables.jl integration

`ebrdize` accepts any [Tables.jl](https://github.com/JuliaData/Tables.jl)-compatible
input — `DataFrame`, `CSV.File`, `Arrow.Table`, a named tuple of vectors, a DuckDB
query result, … — and returns a column-table (`NamedTuple` of `Vector`s) that
round-trips back to the input type via `T(result)`.

```jldoctest
julia> using EBRDize

julia> out = ebrdize((iso3c = ["KAZ", "DEU"],), :iso3c);

julia> keys(out)
(:iso3c, :ebrd_coo, :ebrd_name, :ebrd_region, :transition_group, :combined_group)
```

With `DataFrames` loaded, the package's extension makes `ebrdize(::DataFrame, …)`
return a `DataFrame` directly, and `ebrdize!` writes the columns in place:

```julia
using DataFrames, EBRDize

df = DataFrame(iso3c = ["KAZ", "DEU", "KOS"])
ebrdize(df, :iso3c)              # -> DataFrame with 5 added columns
ebrdize!(df, :iso3c)             # -> mutates df, returns it
```

## Choosing the country column and scheme

The second argument names the country column. The origin scheme is, in order: an
explicit `origin_scheme`; the column name if it is itself a scheme (e.g. `:iso3c`);
otherwise inferred from the data.

```julia
ebrdize(df, :iso3c)                               # column name is the scheme
ebrdize(df, :country; origin_scheme = :iso2c)     # tell it the scheme
ebrdize(df, :country)                             # guess from the values
```

## Selecting columns and names

```julia
# only the COO dummy and the EBRD name, under custom names:
ebrdize(df, :iso3c; columns = (:coo, :name), names = (coo = :is_coo, name = :country))
```

## Performance

The expensive step — resolving the input column to canonical ISO3 — runs **once per
unique value**, reusing CountryCodes' cached lookups. Every classification column is
then a constant-time dictionary or set lookup, so a 100k-row table costs roughly the
same resolution work as the number of distinct countries in it.
