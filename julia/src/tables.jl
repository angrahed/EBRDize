# The table umbrella: add all (or a subset of) EBRD classification columns to any
# Tables.jl input in one pass. The expensive input → ISO3 resolution runs once; every
# column is then a cheap lookup. Modeled on `CountryCodes.add_country_codes`.

const _DEFAULT_NAMES = (coo = :ebrd_coo, name = :ebrd_name, region = :ebrd_region,
    transition = :transition_group, combined = :combined_group)

function _columntable(table)
    Tables.istable(table) || throw(ArgumentError(
        "ebrdize: input is not Tables.jl-compatible (got $(typeof(table)))"))
    return Tables.columntable(table)
end

# Build the requested classification columns as `output_name => vector` pairs.
function _ebrd_columns(iso3, comparators, advanced, abbreviate, columns, out_names)
    # Only the region/transition columns consume comparators, so only validate the
    # selection (which may error on overlap) when one of them is requested.
    plan = (:region in columns || :transition in columns) ?
           _comparator_plan(comparators) : Dict{String, String}()
    builders = (coo = () -> _coo_col(iso3),
        name = () -> _name_col(iso3),
        region = () -> _region_col(iso3, plan, abbreviate),
        transition = () -> _transition_col(iso3, plan, abbreviate),
        combined = () -> _combined_col(iso3, advanced))
    pairs = Pair{Symbol, AbstractVector}[]
    for key in columns
        haskey(builders, key) || throw(ArgumentError(
            "ebrdize: unknown column $key. Valid: $(keys(builders))"))
        push!(pairs, out_names[key] => builders[key]())
    end
    return pairs
end

# Warn when an output column name would overwrite an existing input column.
function _warn_overwrite(existing, additions, warn)
    warn || return nothing
    clash = [n for (n, _) in additions if n in existing]
    isempty(clash) ||
        @warn "EBRDize: overwriting existing column(s)" columns=clash
    return nothing
end

"""
    ebrdize(table, country_column::Symbol; kwargs...) -> NamedTuple

Add EBRD classification columns to any Tables.jl-compatible `table`, keyed on
`country_column` (values in ISO2, ISO3, or country-name form). Returns a
`Tables.columntable` (a `NamedTuple` of `Vector`s) that round-trips back to the input
type via `T(result)` (e.g. `DataFrame(result)`).

Columns added (default names): `:ebrd_coo` (1/0/`missing`), `:ebrd_name`,
`:ebrd_region`, `:transition_group`, `:combined_group`.

# Keyword arguments
- `origin_scheme = nothing`: input scheme. `nothing` ⇒ use `country_column` if it
  names a scheme, else `CountryCodes.guess_field`.
- `comparators = ["Advanced Europe"]`: comparator groups placed into the region and
  transition columns. Overlapping selections error (see [`ebrd_comparator_groups`](@ref)).
- `advanced = "Advanced Europe"`: which advanced bucket the combined column uses.
- `abbreviate = false`: shorten region labels to CEB/EEC/SEMED/SSA.
- `columns = (:coo, :name, :region, :transition, :combined)`: which columns to add.
- `names = NamedTuple()`: override output column names, e.g. `names = (name = :country,)`.
- `warn = true`: warn on values that cannot be resolved to a country.

# Examples
```julia
using DataFrames, EBRDize
df = DataFrame(iso3c = ["KAZ", "DEU", "KOS"])
DataFrame(ebrdize(df, :iso3c))
ebrdize(df, :iso3c; comparators = ["Advanced Economies"], abbreviate = true)
```
"""
function ebrdize(table, country_column::Symbol; kwargs...)
    _ebrdize(table, country_column; kwargs...)
end

# Core implementation, returning a column-table NamedTuple. The DataFrames extension
# wraps this to return a `DataFrame` for `DataFrame` input.
function _ebrdize(table, country_column::Symbol; origin_scheme = nothing,
        comparators = ["Advanced Europe"], advanced = "Advanced Europe",
        abbreviate::Bool = false,
        columns = (:coo, :name, :region, :transition, :combined),
        names::NamedTuple = NamedTuple(), warn::Bool = true)
    cols = _columntable(table)
    haskey(cols, country_column) || throw(ArgumentError(
        "ebrdize: column :$country_column not found in table. " *
        "Available: $(propertynames(cols))"))
    out_names = merge(_DEFAULT_NAMES, names)
    iso3 = _canonical(cols[country_column]; origin_scheme, column = country_column, warn)
    additions = _ebrd_columns(iso3, comparators, advanced, abbreviate, columns, out_names)
    _warn_overwrite(keys(cols), additions, warn)
    base = NamedTuple(cols)
    add_nt = NamedTuple{Tuple(first.(additions))}(Tuple(last.(additions)))
    return merge(base, add_nt)
end

"""
    ebrdize!(table, country_column::Symbol; kwargs...) -> table

In-place variant of [`ebrdize`](@ref) for `DataFrame` and any input supporting column
assignment. Returns `table`. Accepts the same keyword arguments.
"""
function ebrdize!(table, country_column::Symbol; origin_scheme = nothing,
        comparators = ["Advanced Europe"], advanced = "Advanced Europe",
        abbreviate::Bool = false,
        columns = (:coo, :name, :region, :transition, :combined),
        names::NamedTuple = NamedTuple(), warn::Bool = true)
    out_names = merge(_DEFAULT_NAMES, names)
    src = Tables.getcolumn(table, country_column)
    iso3 = _canonical(src; origin_scheme, column = country_column, warn)
    additions = _ebrd_columns(iso3, comparators, advanced, abbreviate, columns, out_names)
    _warn_overwrite(Tables.columnnames(table), additions, warn)
    for (name, col) in additions
        try
            table[!, name] = col                 # DataFrame fast path
        catch
            try
                setproperty!(table, name, col)
            catch
                table[name] = col                # Dict-like
            end
        end
    end
    return table
end
