# Getting started

## Installation

`EBRDize` depends on `CountryCodes`. Until both are registered, add them by path/URL:

```julia
using Pkg
Pkg.add(url = "https://github.com/angrahed/CountryCodes.jl")
Pkg.add(url = "https://github.com/angrahed/EBRDize", subdir = "julia")
```

## The umbrella function

`ebrdize` adds every classification column in one call. The country column may hold
ISO2, ISO3, or country names — the scheme is inferred, or you can set `origin_scheme`.

```jldoctest
julia> using EBRDize

julia> nt = (iso3c = ["KAZ", "DEU", "KOS", "USA"],);

julia> out = ebrdize(nt, :iso3c);

julia> out.ebrd_coo
4-element Vector{Union{Missing, Int64}}:
 1
 0
 1
 0

julia> out.ebrd_name
4-element Vector{Union{Missing, String}}:
 "Kazakhstan"
 "Germany"
 "Kosovo"
 "United States"
```

(`ebrd_coo` is `Union{Missing, Int}` and every name/group column is
`Union{Missing, String}`, so unresolved rows are always `missing`.)

With `DataFrames` loaded, `ebrdize` on a `DataFrame` returns a `DataFrame`:

```julia
using DataFrames, EBRDize
df = DataFrame(iso3c = ["KAZ", "DEU", "KOS"])
ebrdize(df, :iso3c)
ebrdize!(df, :iso3c)            # in place
```

## Single-value helpers

Each column has a standalone classifier that accepts a scalar or a vector:

```jldoctest
julia> using EBRDize

julia> is_ebrd_coo("Kazakhstan")
1

julia> ebrd_name("TUR")
"Türkiye"

julia> ebrd_region(["DEU", "POL", "EGY"])
3-element Vector{Union{Missing, String}}:
 "Advanced Europe"
 "Central Europe and the Baltic states"
 "Southern and Eastern Mediterranean"
```

Anything that cannot be resolved to a country becomes `missing` (`ebrd_coo` too).
