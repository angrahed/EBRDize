<!-- README.md is generated from README.Rmd. Please edit that file -->

# EBRDo

<!-- badges: start -->

[![R-CMD-check](https://github.com/angrahed/EBRDo/actions/workflows/r-cmd-check.yaml/badge.svg)](https://github.com/angrahed/EBRDo/actions/workflows/r-cmd-check.yaml)
<!-- badges: end -->

> Part of the [EBRDo family](../): the same tool in
> [Julia](../julia) · [R](../r) · [Stata](../stata).

Harmonize countries in the EBRD (European Bank for Reconstruction and
Development) style and add EBRD indicators and group variables to a data
frame. `EBRDo` is the R companion to the Julia package `EBRDo.jl`, and
delegates country-code/name harmonization to
[`countrycode`](https://vincentarelbundock.github.io/countrycode/).

## Installation

``` r
# install.packages("pak")
pak::pak("angrahed/EBRDo/r")
# or:  remotes::install_github("angrahed/EBRDo", subdir = "r")
```

## Usage

`df %>% ebrdo()` returns the data frame with five columns added; the
country column is auto-detected:

``` r
library(EBRDo)

df <- data.frame(country = c("Kazakhstan", "Germany", "Kosovo", "United States", "Ireland"))
ebrdo(df, comparators = "Advanced Economies")
#>         country ebrd_coo     ebrd_name          ebrd_region   transition_group
#> 1    Kazakhstan        1    Kazakhstan         Central Asia       Central Asia
#> 2       Germany        0       Germany   Advanced Economies Advanced Economies
#> 3        Kosovo        1        Kosovo South-eastern Europe    Western Balkans
#> 4 United States        0 United States   Advanced Economies Advanced Economies
#> 5       Ireland        0       Ireland                 <NA>               <NA>
#>         combined_group
#> 1                 <NA>
#> 2      Advanced Europe
#> 3 EBRD Emerging Europe
#> 4                 <NA>
#> 5                 <NA>
```

| Column | Meaning |
|----|----|
| `ebrd_coo` | `1` if an EBRD Country of Operation, `0` otherwise, `NA` if unresolved |
| `ebrd_name` | EBRD-spelled English name (Czechia, Türkiye, Taipei China, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, …) |
| `transition_group` | *Transition Report* group (EBRD-EU, Western Balkans, …) |
| `combined_group` | EBRD-EU / EBRD Emerging Europe / advanced / IMF EMMIEs / IMF LIDCs |

It works the same on a tibble, a `data.table` (returns a modified copy,
leaving the original untouched), and a duckdb table, whether that is a
lazy `dbplyr` table (joined back in SQL, stays lazy) or a `duckplyr` frame.

Use `ebrd_coos()` to retrieve all 41 Countries of Operation as
EBRD-spelled names, in the package's canonical reference order:

``` r
ebrd_coos()[1:4]
#> [1] "Kazakhstan"      "Kyrgyz Republic" "Mongolia"        "Tajikistan"
```

Vectorised helpers are handy inside `mutate()` / `data.table`:

``` r
ebrd_coo("Kazakhstan")
#> [1] 1
ebrd_name(c("TUR", "TWN", "FRA"))
#> [1] "Türkiye"      "Taipei China" "France"
ebrd_region(c("DEU", "POL"))
#> [1] "Advanced Europe"                       "Central Europe and the Baltic states"
```

## Notes

- ISO2, ISO3, and country names all classify the same, so formats can
  be mixed; set `origin` to skip the format guessing.
- Non-COO countries are placed into the selected `comparators` groups
  (default Advanced Europe, with Ireland always excluded). Overlapping
  selections raise an error.
- Kosovo has no ISO3 in `countrycode`, so `EBRDo` accepts every
  common form (`XKX`, `XK`, `KV`, the IMF's `UVK`, the World Bank's
  `KSV`, `"Kosovo"`, and any spelling `countrycode` recognises as
  Kosovo, such as `"Kosovo (under UNSCR 1244)"`) and classifies it
  correctly. `WBG` (the IMF's code for West Bank and Gaza) and `ROM`
  (Romania's ISO code until 2002) resolve too.

## License

MIT © Anton Grahed
