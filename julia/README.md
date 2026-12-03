<p align="center">
  <img src="docs/src/assets/logo.svg" width="160" alt="EBRDo.jl logo: a hex map of countries from western Europe to Central Asia, coloured by EBRD region, comparator group or none">
</p>

# EBRDo.jl

[![Julia CI](https://github.com/angrahed/EBRDo/actions/workflows/julia-CI.yml/badge.svg)](https://github.com/angrahed/EBRDo/actions/workflows/julia-CI.yml)

> Part of the [EBRDo family](../): the same tool in
> [Julia](../julia) · [R](../r) · [Stata](../stata), generated from one source of truth.

Harmonize countries in the EBRD (European Bank for Reconstruction and Development)
style and add EBRD indicators and group variables to any
[Tables.jl](https://github.com/JuliaData/Tables.jl) table.

> Status: pre-release. The API may still change.

Given a table with one country column (in ISO2, ISO3, or country-name form),
`EBRDo` adds a Country-of-Operation dummy, an EBRD-spelled country name, the
official EBRD region group, the *Transition Report* group, and a combined group
column. Country harmonization (ISO2 ↔ ISO3 ↔ name) is delegated to the sibling
package [CountryCodes.jl](https://github.com/angrahed/CountryCodes.jl).

## Quick start

```julia
using Pkg
Pkg.add(url = "https://github.com/angrahed/CountryCodes.jl")  # dependency, until registered
Pkg.add(url = "https://github.com/angrahed/EBRDo", subdir = "julia")

using DataFrames, EBRDo

df = DataFrame(country = ["Kazakhstan", "Germany", "Kosovo", "United States", "Ireland"])
ebrdo(df, :country; comparators = ["Advanced Economies"])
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
ebrd_coos()                            # all 41 COO names in canonical reference order
ebrd_name("TUR")                       # "Türkiye"
ebrd_region(["DEU", "POL"])            # ["Advanced Europe", "Central Europe and the Baltic states"]
combined_group("UKR")                  # "EBRD Emerging Europe"
```

`ebrd_coos()` returns a fresh `Vector{String}` of EBRD-spelled country names on
each call, including forms such as `"Türkiye"`, `"Côte d'Ivoire"`, and
`"West Bank and Gaza"`.

## What it does

| Column | Meaning |
|---|---|
| `ebrd_coo` | `1` if an EBRD Country of Operation, `0` otherwise, `missing` if unresolved |
| `ebrd_name` | EBRD-spelled English name (Czechia, Türkiye, Taipei China, Hong Kong SAR, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, South-eastern Europe, SEMED, Türkiye, SSA) |
| `transition_group` | *Transition Report* group (EBRD-EU, Western Balkans, …) |
| `combined_group` | EBRD-EU / EBRD Emerging Europe / advanced comparator / IMF EMMIEs / IMF LIDCs |

Non-COO comparator groups (Advanced Europe, Advanced Economies, IMF Advanced
Economies, IMF EMDEs/EMMIEs/LIDCs, EBRD Emerging Europe) are placed into the region
and transition columns. The default is Advanced Europe only; selecting overlapping
groups raises an informative error. Ireland is always excluded from comparators.

## Notes

- ISO2, ISO3, and country names all resolve to the same classification; the scheme is
  inferred per column, or set `origin_scheme` to fix it.
- CountryCodes has no ISO3 for Kosovo, so `EBRDo` adopts `"KOS"` internally and
  accepts every common code or name as input: `XKX`, `XK`, `KV`, `RKS`, the IMF's `UVK`,
  the World Bank's `KSV`, `"Kosovo"`, and any spelling CountryCodes recognises as Kosovo,
  such as `"Kosovo (under UNSCR 1244)"`. `WBG` (the IMF's code for West Bank and Gaza)
  and `ROM` (Romania's ISO code until 2002) resolve too.
- Resolution runs once per unique value, and each column is then a lookup, so it stays
  fast on large tables.

## Documentation

See [`docs/src/`](docs/src/) for getting started, groups and comparators, Tables.jl
integration, and the API reference.

## License

MIT. Note that `EBRDo` depends on `CountryCodes.jl`, which is GPL-3 licensed.
