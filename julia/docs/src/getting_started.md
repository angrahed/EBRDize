# Getting started

## Installation

`EBRDo` depends on `CountryCodes`. Until both are registered, add them by path/URL:

```julia
using Pkg
Pkg.add(url = "https://github.com/angrahed/CountryCodes.jl")
Pkg.add(url = "https://github.com/angrahed/EBRDo", subdir = "julia")
```

## The umbrella function

`ebrdo` adds every classification column in one call. The country column may hold
ISO2, ISO3, or country names — the scheme is inferred, or you can set `origin_scheme`.

```jldoctest
julia> using EBRDo

julia> nt = (iso3c = ["KAZ", "DEU", "KOS", "USA"],);

julia> out = ebrdo(nt, :iso3c);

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

With `DataFrames` loaded, `ebrdo` on a `DataFrame` returns a `DataFrame`:

```julia
using DataFrames, EBRDo
df = DataFrame(iso3c = ["KAZ", "DEU", "KOS"])
ebrdo(df, :iso3c)
ebrdo!(df, :iso3c)            # in place
```

## Single-value helpers

Each column has a standalone classifier that accepts a scalar or a vector:

```jldoctest
julia> using EBRDo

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

## List all Countries of Operation

`ebrd_coos()` returns the 41 country names using EBRD spellings and the package's
canonical reference order. The returned vector is a fresh copy and can be modified
without affecting later calls.

```jldoctest
julia> ebrd_coos()[1:3]
3-element Vector{String}:
 "Kazakhstan"
 "Kyrgyz Republic"
 "Mongolia"

julia> length(ebrd_coos())
41
```
