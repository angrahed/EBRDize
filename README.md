# EBRDize

[![Julia CI](https://github.com/angrahed/EBRDize/actions/workflows/julia-CI.yml/badge.svg)](https://github.com/angrahed/EBRDize/actions/workflows/julia-CI.yml)
[![R-CMD-check](https://github.com/angrahed/EBRDize/actions/workflows/r-cmd-check.yaml/badge.svg)](https://github.com/angrahed/EBRDize/actions/workflows/r-cmd-check.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Harmonize countries in the EBRD style. Available in Julia, R, and Stata.**

`EBRDize` takes a table with a country column (ISO2, ISO3, ISO-numeric, or country
name) and adds five columns that classify each country the way the European Bank for
Reconstruction and Development (EBRD) does. The same tool is available in all three
languages, generated from one source of truth and tested to give identical results.

```r
# R
library(EBRDize)
ebrdize(data.frame(country = c("Kazakhstan", "Germany", "Kosovo", "United States")))
#>         country ebrd_coo     ebrd_name          ebrd_region   transition_group  combined_group
#> 1    Kazakhstan        1    Kazakhstan         Central Asia       Central Asia            <NA>
#> 2       Germany        0       Germany      Advanced Europe    Advanced Europe Advanced Europe
#> 3        Kosovo        1        Kosovo South-eastern Europe    Western Balkans EBRD Emerging…
#> 4 United States        0 United States                 <NA>               <NA>            <NA>
```

## What it adds

| Column | Meaning |
|---|---|
| `ebrd_coo` | `1` if the country is an EBRD Country of Operation, `0` otherwise, missing if unresolved |
| `ebrd_name` | EBRD-spelled English name (Czechia, Türkiye, Taipei China, Hong Kong SAR, West Bank and Gaza, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, South-eastern Europe, SEMED, Türkiye, SSA) |
| `transition_group` | The grouping used in EBRD's *Transition Report* (EBRD-EU, Western Balkans, …) |
| `combined_group` | A single collapsed grouping (EBRD-EU / EBRD Emerging Europe / advanced / IMF EMMIEs / IMF LIDCs) |

Non-COO comparator groups (Advanced Europe, Advanced Economies, the IMF aggregates,
EBRD Emerging Europe) can be placed alongside the EBRD groups, and are configurable.
Ireland is always excluded from comparators, because multinational profit-shifting
distorts its macro data. Selecting overlapping comparator groups raises an informative
error.

## The three ports

| | **Julia** | **R** | **Stata** |
|---|---|---|---|
| Folder | [`julia/`](julia/) | [`r/`](r/) | [`stata/`](stata/) |
| Works with | any [Tables.jl](https://github.com/JuliaData/Tables.jl) table | data.frame, tibble, `data.table`, duckdb | the in-memory dataset |
| Harmonization engine | [CountryCodes.jl](https://github.com/angrahed/CountryCodes.jl) | [`countrycode`](https://vincentarelbundock.github.io/countrycode/) (CRAN) | bundled crosswalk |
| Entry point | `ebrdize(table, :col)` | `df %>% ebrdize()` | `ebrdize var` |

## One source of truth, verified parity

All three ports derive their reference data from a single curated definition built on
`countrycode`/`CountryCodes`. That definition covers the 42 Countries of Operation, the
EBRD/Transition/IMF groupings, the special spellings, and the Kosovo handling. The Stata
crosswalk and the Julia/R lookup tables are all generated from it. A cross-port parity
test runs the same adversarial inputs (mixed schemes, accents, whitespace, Kosovo aliases,
numerics, unresolvable values) through Julia, R, and Stata and confirms they return
identical classifications, value for value. None of the three crash, and none corrupt
their input.

## Installation

### Julia

```julia
using Pkg
Pkg.add(url = "https://github.com/angrahed/CountryCodes.jl")          # dependency, until registered
Pkg.add(url = "https://github.com/angrahed/EBRDize", subdir = "julia")
```

### R

```r
# install.packages("pak")
pak::pak("angrahed/EBRDize/r")
# or:  remotes::install_github("angrahed/EBRDize", subdir = "r")
```

### Stata

The most reliable route ships the reference data: clone the repo and put `stata/` on the adopath.

```stata
* git clone https://github.com/angrahed/EBRDize.git
adopath ++ "EBRDize/stata"
help ebrdize
```

`net install` works for the program and help, but Stata treats the `.dta` reference data
as *ancillary* (not copied to the adopath), so the clone route above is recommended:

```stata
net install ebrdize, from("https://raw.githubusercontent.com/angrahed/EBRDize/main/stata") replace
* then fetch and place the datasets on your adopath (e.g. PERSONAL):
net get ebrdize, from("https://raw.githubusercontent.com/angrahed/EBRDize/main/stata") replace
```

## Quick start

```julia
# Julia
using DataFrames, EBRDize
df = DataFrame(country = ["Kazakhstan", "Germany", "Kosovo"])
ebrdize(df, :country)                      # adds the five columns
is_ebrd_coo("Kazakhstan")                  # 1
ebrd_name("TUR")                           # "Türkiye"
```

```r
# R
library(EBRDize)
df <- data.frame(country = c("Kazakhstan", "Germany", "Kosovo"))
ebrdize(df)                                # country column auto-detected
ebrd_region(c("DEU", "POL"), comparators = "Advanced Economies")
```

```stata
* Stata
ebrdize country, comparators("Advanced Economies")
```

Each port supports the same options (`comparators`, `advanced`, `abbreviate`, output
naming), documented in its folder's README and in the Julia/R/Stata help. Input is
matched case- and accent-insensitively; ISO2, ISO3, ISO-numeric, and name all resolve,
and Kosovo (which has no official ISO3) is accepted as `KOS`, `XKX`, `XK`, `KV`,
`"Kosovo"`, and so on.

## Repository layout

```
EBRDize/
├── julia/   EBRDize.jl    Julia package (depends on CountryCodes.jl)
├── r/       EBRDize       R package (CRAN-style; tibble/data.table/duckdb)
├── stata/   ebrdize       Stata package (ado + help + bundled crosswalk)
├── CITATION.cff
└── LICENSE  (MIT)
```

## Citing

See [`CITATION.cff`](CITATION.cff), or cite as: Anton Grahed, *EBRDize: Harmonize
countries in the EBRD style (Julia, R, and Stata)*, 2026.

## Acknowledgements

Country code and name harmonization is powered by Vincent Arel-Bundock's
[`countrycode`](https://vincentarelbundock.github.io/countrycode/) (R) and its Julia port
[`CountryCodes.jl`](https://github.com/angrahed/CountryCodes.jl).

## License

MIT © Anton Grahed.
