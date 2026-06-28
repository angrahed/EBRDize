# EBRDize.jl

[![Julia CI](https://github.com/angrahed/EBRDize/actions/workflows/julia-CI.yml/badge.svg)](https://github.com/angrahed/EBRDize/actions/workflows/julia-CI.yml)

> Part of the **[EBRDize family](../)** — the same tool in
> [Julia](../julia) · [R](../r) · [Stata](../stata), generated from one source of truth.

Harmonize countries in the **EBRD** (European Bank for Reconstruction and Development)
style and add EBRD indicators and group variables to any
[Tables.jl](https://github.com/JuliaData/Tables.jl) table.

> **Status**: pre-release. API may change.

Given a table with one country column — in ISO2, ISO3, or country-name form —
`EBRDize` adds a Country-of-Operation dummy, an EBRD-spelled country name, the
official EBRD region group, the *Transition Report* group, and a combined group
column. Country harmonization (ISO2 ↔ ISO3 ↔ name) is delegated to the sibling
package [CountryCodes.jl](https://github.com/angrahed/CountryCodes.jl).

## Quick start

```julia
using Pkg
Pkg.add(url = "https://github.com/angrahed/CountryCodes.jl")  # dependency, until registered
Pkg.add(url = "https://github.com/angrahed/EBRDize", subdir = "julia")

using DataFrames, EBRDize

df = DataFrame(country = ["Kazakhstan", "Germany", "Kosovo", "United States", "Ireland"])
ebrdize(df, :country; comparators = ["Advanced Economies"])
# country        ebrd_coo  ebrd_name       ebrd_region       transition_group  combined_group
# Kazakhstan            1  Kazakhstan      Central Asia      Central Asia      missing
# Germany               0  Germany         Advanced Eco...   Advanced Eco...   Advanced Economies
# Kosovo                1  Kosovo          South-eastern…    Western Balkans   EBRD Emerging Europe
# United States         0  United States   Advanced Eco...   Advanced Eco...   Advanced Economies
# Ireland               0  Ireland         missing           missing           missing
```

Standalone classifiers accept a scalar or a vector in any input format:

```julia
is_ebrd_coo("Kazakhstan")              # 1
ebrd_name("TUR")                       # "Türkiye"
ebrd_region(["DEU", "POL"])            # ["Advanced Europe", "Central Europe and the Baltic states"]
combined_group("UKR")                  # "EBRD Emerging Europe"
```

## What it does

| Column | Meaning |
|---|---|
| `ebrd_coo` | `1` if an EBRD Country of Operation, `0` otherwise, `missing` if unresolved |
| `ebrd_name` | EBRD-spelled English name (Czechia, Türkiye, Taipei China, Hong Kong SAR, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, South-eastern Europe, SEMED, Türkiye, SSA) |
| `transition_group` | *Transition Report* group (EBRD-EU, Western Balkans, …) |
| `combined_group` | EBRD-EU / EBRD Emerging Europe / advanced comparator / IMF EMMIEs / IMF LIDCs |

Non-COO **comparator** groups (Advanced Europe, Advanced Economies, IMF Advanced
Economies, IMF EMDEs/EMMIEs/LIDCs, EBRD Emerging Europe) are placed into the region
and transition columns. The default is Advanced Europe only; selecting overlapping
groups raises an informative error. Ireland is always excluded from comparators.

## Notes

- **Input format independence.** ISO2, ISO3, and country names all resolve to the same
  classification; the scheme is inferred per column, or set `origin_scheme`.
- **Kosovo.** CountryCodes has no ISO3 for Kosovo, so `EBRDize` adopts `"KOS"`
  internally and accepts every common code/name (`XKX`, `XK`, `KV`, `RKS`, `"Kosovo"`,
  …) as input.
- **Performance.** Resolution runs once per unique value; each column is then a lookup.

## Documentation

See [`docs/src/`](docs/src/) — getting started, groups & comparators, Tables.jl
integration, and the API reference.

## License

MIT. Note that `EBRDize` depends on `CountryCodes.jl`, which is GPL-3 licensed.
