# EBRDo (Python)

**Harmonize countries in the EBRD style.** Python port of
[EBRDo](https://github.com/angrahed/EBRDo) (also available in Julia, R, and Stata).

`ebrdo` takes a pandas DataFrame with a country column (ISO2, ISO3, ISO-numeric, or
country name) and adds five columns that classify each country the way the European Bank
for Reconstruction and Development (EBRD) does.

```python
import pandas as pd
import ebrdo

df = pd.DataFrame({"country": ["Kazakhstan", "Germany", "Kosovo", "United States"]})
ebrdo.ebrdo(df)
#          country  ebrd_coo      ebrd_name           ebrd_region transition_group        combined_group
# 0     Kazakhstan         1     Kazakhstan          Central Asia     Central Asia                  <NA>
# 1        Germany         0        Germany       Advanced Europe  Advanced Europe       Advanced Europe
# 2         Kosovo         1         Kosovo  South-eastern Europe  Western Balkans  EBRD Emerging Europe
# 3  United States         0  United States                  <NA>             <NA>                  <NA>
```

## What it adds

| Column | Meaning |
|---|---|
| `ebrd_coo` | `1` if the country is an EBRD Country of Operation, `0` otherwise, `<NA>` if unresolved (nullable `Int8`) |
| `ebrd_name` | EBRD-spelled English name (Czechia, Türkiye, Taipei China, Hong Kong SAR, West Bank and Gaza, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, South-eastern Europe, SEMED, Türkiye, SSA) |
| `transition_group` | The grouping used in EBRD's *Transition Report* (EBRD-EU, Western Balkans, …) |
| `combined_group` | A single collapsed grouping (EBRD-EU / EBRD Emerging Europe / advanced / IMF EMMIEs / IMF LIDCs) |

Non-COO comparator groups (Advanced Europe, Advanced Economies, the IMF aggregates,
EBRD Emerging Europe) can be placed alongside the EBRD groups, and are configurable.
Ireland is always excluded from comparators, because multinational profit-shifting
distorts its macro data. Selecting overlapping comparator groups raises an informative
error.

## Installation

The package uses [`country_converter`](https://github.com/IndEcol/country_converter) for
country-code/name harmonization. Install with [`uv`](https://docs.astral.sh/uv/) (or pip):

```bash
uv add "ebrdo @ git+https://github.com/angrahed/EBRDo#subdirectory=python"
# or, from a clone:
uv pip install ./EBRDo/python
# or with pip:
pip install "git+https://github.com/angrahed/EBRDo#subdirectory=python"
```

Requires Python ≥ 3.10, `pandas` ≥ 2.0, and `country_converter` ≥ 1.0.

## Usage

### List the EBRD Countries of Operation

`ebrd_coos()` returns the 41 country names with EBRD spellings, in the package's
canonical reference order. Each call returns a fresh list.

```python
ebrdo.ebrd_coos()
# ["Kazakhstan", "Kyrgyz Republic", "Mongolia", ..., "Senegal", "Ghana"]
```

### The `ebrdo()` umbrella

```python
ebrdo.ebrdo(
    df,                                   # a pandas DataFrame
    country=None,                         # column name; None auto-detects it
    comparators="Advanced Europe",        # non-COO comparator groups for region/transition
    advanced="Advanced Europe",           # which advanced bucket combined_group uses
    abbreviate=False,                     # shorten region labels to CEB/EEC/SEMED/SSA
    columns=("coo", "name", "region", "transition", "combined"),
    col_names=None,                       # e.g. {"name": "country_ebrd"}
    origin=None,                          # "iso3c" / "iso2c" / "iso3n" / "country.name"
    warn=True,
    inplace=False,                        # True mutates df and returns it
)
```

The country column is auto-detected (by a name hint like `iso3c`/`country`, else by
content), so `ebrdo.ebrdo(df)` usually just works. By default a **new** DataFrame is
returned and the input is left untouched; pass `inplace=True` to add the columns to `df`
directly.

### Standalone classifiers

Each accepts a scalar, list, NumPy array, or pandas Series/Categorical, and returns a
scalar or a pandas Series (same index as a Series input):

```python
ebrdo.ebrd_coo(["Kazakhstan", "Germany", "Xyz"])   # [1, 0, <NA>]  (Int8)
ebrdo.ebrd_name(["TUR", "TWN", "FRA"])              # ["Türkiye", "Taipei China", "France"]
ebrdo.ebrd_region(["DEU", "POL", "EGY"])
ebrdo.transition_group("BGR")                       # "EBRD-EU"
ebrdo.combined_group(["BGR", "UKR", "DEU", "CHN", "BGD"])
# ["EBRD-EU", "EBRD Emerging Europe", "Advanced Europe", "IMF EMMIEs", "IMF LIDCs"]
ebrdo.ebrd_comparator_groups()                      # the 7 accepted group names
```

`is_ebrd_coo` is an alias of `ebrd_coo` (matching the Julia port's predicate name).

Input is matched case- and accent-insensitively; ISO2, ISO3, ISO-numeric, and name all
resolve, and Kosovo (which has no official ISO3) is accepted as `KOS`, `XKX`, `XK`, `KV`,
the IMF's `UVK`, the World Bank's `KSV`, `"Kosovo"`, `"Kosovo*"`, and any spelling
`country_converter` recognises as Kosovo, such as `"Kosovo (under UNSCR 1244)"`. `WBG`
(the IMF's code for West Bank and Gaza) and `ROM` (Romania's ISO code until 2002) resolve
too. A numeric value is treated as ISO-numeric only when it is integer-valued and at most
three digits long (`398` → Kazakhstan and `"008"` → Albania, but `2020` and `True` do not
resolve).

## Relationship to the other ports

This port mirrors the R package's design (inline reference-data constants plus an external
harmonization engine) and produces the same EBRD classifications. The resolution engine is
[`country_converter`](https://github.com/IndEcol/country_converter), the Python analog of
R's `countrycode` / Julia's `CountryCodes.jl`.

### Known differences

* **Non-COO fallback names.** The 41 Countries of Operation and retained non-COO
  spellings (Czechia, Taipei China, Hong Kong SAR, Macao SAR) use EBRD's own spellings
  and are identical across all ports. For *other* non-COO countries, `ebrd_name` falls
  through to `country_converter`'s short English name, which may differ slightly from
  `countrycode`'s (e.g. `COD` → "DR Congo", `COG` → "Congo Republic", `SWZ` →
  "Eswatini"). This only affects the `ebrd_name` of countries outside EBRD's region.
* A handful of exotic name inputs may resolve differently than the R/Julia ports where
  `country_converter`'s regex matcher disagrees with `countrycode`'s.

## Development

```bash
cd python
uv sync            # create the venv and install deps + pytest
uv run pytest -q   # run the test suite (mirrors the R testthat suite)
```

## License

MIT © Anton Grahed. Country code and name harmonization is powered by
[`country_converter`](https://github.com/IndEcol/country_converter).
