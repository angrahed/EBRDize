# EBRDize (Stata)

> Part of the [EBRDize family](../): the same tool in
> [Julia](../julia) · [R](../r) · [Stata](../stata).

Harmonize countries in the EBRD (European Bank for Reconstruction and
Development) style and add EBRD indicators and group variables to a Stata
dataset. This is the Stata companion to the Julia (`EBRDize.jl`) and R
(`EBRDize`) packages.

The command `ebrdize` operates on the dataset in memory and adds five variables,
keyed on a country variable in ISO2, ISO3, ISO-numeric, or country-name form.
Requires Stata 14 or later.

## Installation

The most reliable route clones the repo and puts the `stata/` folder on the adopath,
which finds `ebrdize.ado`, the help file, and the bundled reference datasets:

```stata
* in a shell:  git clone https://github.com/angrahed/EBRDize.git
adopath ++ "EBRDize/stata"
help ebrdize
```

`net install` also works, but Stata treats the `.dta` reference data as *ancillary*
(not copied to the adopath by a plain install), so you must fetch and place them too:

```stata
net install ebrdize, from("https://raw.githubusercontent.com/angrahed/EBRDize/main/stata") replace
* then make the datasets findable, e.g. in your PERSONAL dir:
net get ebrdize, from("https://raw.githubusercontent.com/angrahed/EBRDize/main/stata") replace
copy ebrdize_keys.dta  "`c(sysdir_personal)'ebrdize_keys.dta",  replace
copy ebrdize_class.dta "`c(sysdir_personal)'ebrdize_class.dta", replace
```

(`ebrdize` reports a clear error telling you to add the folder to the adopath if it
cannot find its reference datasets.)

## Usage

```stata
. ebrdize country, comparators("Advanced Economies")

    country     ebrd_coo   ebrd_name      ebrd_region            transition_group       combined_group
    Kazakhstan  1          Kazakhstan     Central Asia           Central Asia
    Germany     0          Germany        Advanced Economies     Advanced Economies     Advanced Europe
    Kosovo      1          Kosovo         South-eastern Europe   Western Balkans        EBRD Emerging Europe
    Ireland     0          Ireland
    Wakanda     .
```

| Variable | Meaning |
|---|---|
| `ebrd_coo` | `1` if an EBRD Country of Operation, `0` otherwise, `.` if unresolved |
| `ebrd_name` | EBRD-spelled English name (Czechia, Türkiye, Taipei China, Hong Kong SAR, …) |
| `ebrd_region` | Official EBRD region group (CEB, Central Asia, EEC, …) |
| `transition_group` | *Transition Report* group (EBRD-EU, Western Balkans, …) |
| `combined_group` | EBRD-EU / EBRD Emerging Europe / advanced / IMF EMMIEs / IMF LIDCs |

## Options

- `comparators("...")`: space-separated, double-quoted comparator group names placed
  into the region and transition columns (default `"Advanced Europe"`). Valid:
  `"Advanced Europe"`, `"Advanced Economies"`, `"IMF Advanced Economies"`, `"IMF EMDEs"`,
  `"IMF EMMIEs"`, `"IMF LIDCs"`, `"EBRD Emerging Europe"`. Overlapping selections error;
  Ireland is always excluded.
- `advanced("...")`: which advanced bucket `combined_group` uses.
- `abbreviate`: shorten region labels to CEB/EEC/SEMED/SSA.
- `prefix(name)`: prepend `name` to the created variable names.
- `iso3(newvar)`: also save the resolved ISO3 code.
- `replace`: overwrite the created variables if they exist.

See `help ebrdize`.

## Notes

- Resolution is self-contained: it uses a bundled crosswalk (`ebrdize_xwalk.dta`,
  generated from the R `EBRDize` package via `data-raw/build_xwalk.R`), so no external
  commands such as `countrycode`/`kountry` are required. Matching is case- and
  accent-insensitive over ISO codes and about 25k alternate names, but it is exact
  rather than regex, so heavily garbled free text may not resolve.
- Kosovo has no official ISO3, so `ebrdize` adopts `KOS` and accepts `XKX`, `XK`, `KV`,
  `RKS`, `"Kosovo"`, and so on.
- Missing values are `.` for `ebrd_coo` and `""` for the string variables.
- Stata 14 or later is required for the accented EBRD spellings.

## License

MIT © Anton Grahed
