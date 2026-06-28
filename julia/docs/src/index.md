# EBRDize.jl

Harmonize countries in the **EBRD** (European Bank for Reconstruction and
Development) style and augment any [Tables.jl](https://github.com/JuliaData/Tables.jl)
table with EBRD indicators and group variables.

Given a table with one country column — in ISO2, ISO3, or country-name form —
`EBRDize` adds:

| Column | Meaning |
|---|---|
| `ebrd_coo` | `1` if the country is an EBRD Country of Operation, `0` otherwise, `missing` if unresolved |
| `ebrd_name` | EBRD-spelled English country name (Czechia, Türkiye, Taipei China, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, …) |
| `transition_group` | Grouping used in EBRD's *Transition Report* |
| `combined_group` | A single collapsed grouping (EBRD-EU, EBRD Emerging Europe, advanced, IMF EMMIEs/LIDCs) |

Non-COO **comparator** groups (Advanced Europe, IMF aggregates, …) can be placed
alongside the EBRD groups, and are configurable.

```julia
using DataFrames, EBRDize

df = DataFrame(country = ["Kazakhstan", "Germany", "Kosovo", "United States"])
ebrdize(df, :country; comparators = ["Advanced Economies"])
```

Country harmonization (ISO2 ↔ ISO3 ↔ name) is delegated to the sibling package
[CountryCodes.jl](https://github.com/angrahed/CountryCodes.jl); `EBRDize` adds only
the EBRD/IMF classification layer on top.

See [Getting started](getting_started.md), [Groups & comparators](groups.md), and
[Tables.jl integration](tables.md).
