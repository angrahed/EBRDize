# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Status

Implemented. The behaviour spec in **[What the package builds](#what-the-package-builds)** below remains authoritative for *what* the columns mean; the sections below describe *how* it is built.

Public API (all exported): `ebrdo` / `ebrdo!` (the Tables.jl umbrella, modeled on `CountryCodes.add_country_codes`), plus scalar/vector classifiers `is_ebrd_coo`, `ebrd_name`, `ebrd_region`, `transition_group`, `combined_group`, and the introspectors `ebrd_coos` and `ebrd_comparator_groups`. `ebrd_coo` is `Union{Int,Missing}` (1 / 0 / `missing`); name and group columns are `Union{String,Missing}`.

Source layout (`src/`): `reference_data.jl` (all `const` tables + loud validation, resolved to ISO3 in `__init__`), `canonicalize.jl` (input → canonical ISO3, once-per-unique), `names.jl`, `classify.jl` (COO/region/transition/combined + the data-driven comparator conflict engine), `tables.jl` (the umbrella). DataFrames support is the `ext/EBRDoDataFramesExt.jl` weak-dependency extension. Internal canonical key is ISO3 with Kosovo as `"KOS"`; all common Kosovo codes/names (`XKX`, `XK`, `KV`, `RKS`, `UVK`, `KSV`, `"Kosovo"`, …, and every spelling CountryCodes' `standardize_name` maps to `"Kosovo"`) are accepted as input, as are `WBG` (West Bank and Gaza, `PSE`) and `ROM` (Romania before 2002, `ROU`). Reference-data correctness is pinned in `test/test_reference_data.jl`.

### Commands

```bash
julia --project -e 'using Pkg; Pkg.develop(path="../CountryCodes.jl"); Pkg.instantiate()'  # first time
julia --project -e 'using Pkg; Pkg.test()'                                                 # full suite (517 tests)
julia --project -e 'using TestEnv; TestEnv.activate(); include("test/test_groups.jl")'      # one file
julia -e 'using JuliaFormatter; format(".")'                                               # SciML style
```

## Purpose

`EBRDo.jl` harmonizes countries in the **EBRD** (European Bank for Reconstruction and Development) style and augments any [Tables.jl](https://github.com/JuliaData/Tables.jl)-compatible table with an EBRD-spelled country name, a Country-of-Operation indicator, and EBRD/IMF group columns. The group memberships and special spellings below are EBRD/IMF reference data and are hard-coded as such — they are not user-supplied.

## What the package builds

The input table has one country column in any of ISO2, ISO3, or country-name form. Resolve it to a canonical ISO3 via the `CountryCodes.jl` dependency first, so every membership test is input-format-agnostic. The package then adds the following columns.

### 1. `ebrd_coo` — Country-of-Operation indicator

`1` if the country is an EBRD Country of Operation (COO), else `0`. The COOs:

| ISO3 | Country |
|------|---------|
| KAZ | Kazakhstan |
| KGZ | Kyrgyz Republic |
| MNG | Mongolia |
| TJK | Tajikistan |
| TKM | Turkmenistan |
| UZB | Uzbekistan |
| HRV | Croatia |
| EST | Estonia |
| HUN | Hungary |
| LVA | Latvia |
| LTU | Lithuania |
| POL | Poland |
| SVK | Slovakia |
| SVN | Slovenia |
| ARM | Armenia |
| AZE | Azerbaijan |
| GEO | Georgia |
| MDA | Moldova |
| UKR | Ukraine |
| ALB | Albania |
| BIH | Bosnia and Herzegovina |
| BGR | Bulgaria |
| KOS | Kosovo |
| MNE | Montenegro |
| MKD | North Macedonia |
| ROU | Romania |
| SRB | Serbia |
| EGY | Egypt |
| JOR | Jordan |
| LBN | Lebanon |
| MAR | Morocco |
| TUN | Tunisia |
| PSE | West Bank and Gaza |
| TUR | Türkiye |
| NGA | Nigeria |
| BEN | Benin |
| CIV | Côte d'Ivoire |
| KEN | Kenya |
| SEN | Senegal |
| IRQ | Iraq |
| GHA | Ghana |

### 2. EBRD-spelled country name

An English country-name column derived through `CountryCodes.jl` (seamless ISO2 ↔ ISO3 ↔ country name), then overridden to EBRD's preferred spellings:

- Czech Republic → **Czechia**
- Turkey → **Türkiye**
- Taiwan → **Taipei China**
- Hong Kong → **Hong Kong SAR**
- Macao → **Macao SAR**

### 3. EBRD region group

The official EBRD grouping of its COOs (one column):

- **Central Europe and the Baltic states** (CEB): Croatia, Estonia, Hungary, Latvia, Lithuania, Poland, Slovakia, Slovenia
- **Central Asia**: Kazakhstan, Kyrgyz Republic, Mongolia, Tajikistan, Turkmenistan, Uzbekistan
- **Eastern Europe and the Caucasus** (EEC): Armenia, Azerbaijan, Georgia, Moldova, Ukraine
- **South-eastern Europe**: Albania, Bosnia and Herzegovina, Bulgaria, Kosovo, Montenegro, North Macedonia, Romania, Serbia
- **Southern and Eastern Mediterranean** (SEMED): Egypt, Jordan, Iraq, Lebanon, Morocco, Tunisia, West Bank and Gaza
- **Türkiye**: Türkiye
- **Sub-Saharan Africa** (SSA): Benin, Côte d'Ivoire, Ghana, Kenya, Nigeria, Senegal

### 4. Transition Report group

The grouping used in EBRD's flagship *Transition Report* (one column):

- **EBRD-EU**: Bulgaria, Croatia, Estonia, Hungary, Latvia, Lithuania, Poland, Romania, Slovakia, Slovenia
- **Central Asia**: Kazakhstan, Kyrgyz Republic, Mongolia, Tajikistan, Turkmenistan, Uzbekistan
- **Eastern Europe and the Caucasus** (EEC): Armenia, Azerbaijan, Georgia, Moldova, Ukraine
- **Western Balkans**: Albania, Bosnia and Herzegovina, Kosovo, Montenegro, North Macedonia, Serbia
- **Southern and Eastern Mediterranean** (SEMED): Egypt, Jordan, Iraq, Lebanon, Morocco, Tunisia, West Bank and Gaza
- **Türkiye**: Türkiye
- **Sub-Saharan Africa** (SSA): Benin, Côte d'Ivoire, Ghana, Kenya, Nigeria, Senegal

### Comparator groups (option on columns 3 and 4)

The region-group columns (3 and 4) also place non-COO **comparator** countries into a comparator group. This is user-configurable: the default adds only **Advanced Europe**; otherwise the user passes a vector of comparator-group names to include. A country in none of the selected groups is left `missing`.

Rules:

- **Ireland is always omitted** from comparator groups (its macro data is distorted by MNC profit-shifting).
- **Conflict detection is data-driven**: a country may fall into at most one selected comparator group. If a country would land in two or more of the selected groups, raise an error naming the conflicting groups. This subsumes the known overlaps automatically — Advanced Europe ⊂ Advanced Economies, both overlap IMF Advanced Economies; and IMF EMDEs ≈ IMF EMMIEs ∪ IMF LIDCs — so there is no hand-maintained conflict matrix to keep in sync.

Comparator group definitions:

- **Advanced Europe**: Austria, Denmark, Norway, Finland, Iceland, Sweden, Germany, Netherlands, Belgium, Luxembourg, United Kingdom, France, Italy, Spain, Portugal, Switzerland
- **Advanced Economies**: Advanced Europe + United States, Canada, Australia, Japan, South Korea, New Zealand
- **IMF Advanced Economies**: Australia, Austria, Belgium, Canada, Cyprus, Denmark, Finland, France, Germany, Greece, Iceland, Ireland, Israel, Italy, Japan, Korea, Luxembourg, Malta, the Netherlands, New Zealand, Norway, Portugal, Singapore, Spain, Sweden, Switzerland, United Kingdom, United States
- **IMF Emerging Market and Developing Economies (EMDEs)**: Algeria, Angola, Argentina, Bahrain, Bangladesh, Barbados, Belarus, Belize, Bhutan, Bolivia, Botswana, Brazil, Brunei Darussalam, Burkina Faso, Burundi, Cabo Verde, Cambodia, Cameroon, Central African Republic, Chad, Chile, China, Colombia, Comoros, Democratic Republic of the Congo, Republic of the Congo, Costa Rica, Djibouti, Dominican Republic, Ecuador, El Salvador, Equatorial Guinea, Eswatini, Ethiopia, Fiji, Gabon, The Gambia, Guatemala, Guinea, Guinea-Bissau, Guyana, Honduras, India, Indonesia, Iran, Jamaica, Kuwait, Lesotho, Liberia, Libya, Madagascar, Malawi, Malaysia, Maldives, Mali, Mauritania, Mauritius, Mexico, Mozambique, Myanmar, Namibia, Nepal, Nicaragua, Niger, Oman, Pakistan, Panama, Papua New Guinea, Paraguay, Peru, Philippines, Qatar, Russia, Rwanda, Saudi Arabia, Seychelles, Sierra Leone, South Africa, Sri Lanka, Sudan, Suriname, Syria, São Tomé and Príncipe, Tanzania, Thailand, Togo, Tonga, Trinidad and Tobago, Uganda, United Arab Emirates, Uruguay, Venezuela, Vietnam, Yemen, Zambia, Zimbabwe
- **IMF Emerging Market and Middle-Income Economies (EMMIEs)**: Brunei Darussalam, China, Fiji, India, Indonesia, Malaysia, Maldives, Marshall Islands, Micronesia, Nauru, Palau, Philippines, Samoa, Sri Lanka, Thailand, Tonga, Tuvalu, Vanuatu, Vietnam, Belarus, Russia, Antigua and Barbuda, Argentina, Aruba, The Bahamas, Barbados, Belize, Bolivia, Brazil, Chile, Colombia, Costa Rica, Dominica, Dominican Republic, Ecuador, El Salvador, Grenada, Guatemala, Guyana, Jamaica, Mexico, Panama, Paraguay, Peru, St. Kitts and Nevis, St. Lucia, St. Vincent and the Grenadines, Suriname, Trinidad and Tobago, Uruguay, Venezuela, Algeria, Bahrain, Iran, Kuwait, Libya, Oman, Pakistan, Qatar, Saudi Arabia, United Arab Emirates, Angola, Botswana, Cabo Verde, Equatorial Guinea, Eswatini, Gabon, Mauritius, Namibia, Seychelles, South Africa
- **IMF Low-Income Developing Countries (LIDCs)**: Bangladesh, Bhutan, Cambodia, Kiribati, Lao P.D.R., Myanmar, Nepal, Papua New Guinea, Solomon Islands, Timor-Leste, Haiti, Honduras, Nicaragua, Afghanistan, Djibouti, Mauritania, Somalia, Sudan, Yemen, Burkina Faso, Burundi, Cameroon, Central African Republic, Chad, Comoros, Democratic Republic of the Congo, Republic of Congo, Eritrea, Ethiopia, The Gambia, Guinea, Guinea-Bissau, Lesotho, Liberia, Madagascar, Malawi, Mali, Mozambique, Niger, Rwanda, São Tomé and Príncipe, Sierra Leone, South Sudan, Tanzania, Togo, Uganda, Zambia, Zimbabwe
- **EBRD Emerging Europe**: Western Balkans + Moldova + Ukraine + Türkiye

### 5. Combined group column

A single column collapsing everything into: **EBRD-EU**, **EBRD Emerging Europe**, the selected advanced comparator (**Advanced Europe** / **Advanced Economies** / **IMF Advanced Economies**), **IMF EMMIEs**, **IMF LIDCs**.

> Membership lists above are the package's reference data. When code lands, they belong in a data file / `const` tables (consistent with how `CountryCodes.jl` ships its dictionaries), not scattered through logic.

## House conventions

This package is a sibling of `../../CountryCodes.jl` and `../../WBData.jl` (under `Documents/Julia/`). Those define the house style — **read `CountryCodes.jl/src/tables.jl` before writing the Tables.jl layer here**; it is the template to follow. `CountryCodes.jl` is a hard dependency (it does all ISO2 ↔ ISO3 ↔ name harmonization). Key conventions:

- **Tables.jl in, column-table out.** Public functions accept any `Tables.istable` input, convert via `Tables.columntable`, and return a `NamedTuple` of `Vector`s that round-trips to the caller's type via `T(result)` (e.g. `DataFrame(result)`). Provide a non-mutating function and a `!` in-place sibling that writes columns back via the `table[!, name] = col` → `setproperty!` → `table[name] = col` fallback chain (see `CountryCodes.add_country_codes!`).
- **`Pair`-based API, `Symbol` columns.** Specify operations as `source_column => …`, with a keyword to override the origin scheme when the column name doesn't match. Mirror the spec-parsing pattern (`_DestSpec`, `_parse_dest`) rather than reinventing it.
- **Operate on unique values, not rows.** Resolve and classify once per unique source value, then scatter back — never broadcast row-wise over large tables. This is the package's main performance contract, and the code is built that way: `_resolve` returns the canonical ISO3 of each distinct value and each row's index among them; the classifiers build their columns on the distinct values and `_scatter` copies them to the rows.
- **Minimal hard dependencies; DataFrames is a weak dep.** Core depends on `Tables` and `CountryCodes`. DataFrames-specific support, if any, goes in a package extension under `ext/` listed in `[weakdeps]`/`[extensions]` — never a hard dep.
- **Idiomatic, functional, vectorized Julia.** snake_case functions, PascalCase types, `SCREAMING_SNAKE` constants, module-private names prefixed `_`. `missing` as the no-match / out-of-group sentinel. No AI-ish boilerplate (no emoji in code, no decorative docstrings, no defensive coding for impossible states).
- **Docstrings carry runnable examples.** Every exported function gets a docstring with signature, arguments, return type, and a worked example, in the style of `CountryCodes.jl/src/tables.jl`.
- **Formatting:** `JuliaFormatter` with SciML style (`.JuliaFormatter.toml` containing `style = "sciml"`).

## Project layout (target)

Follow the standard registered-package shape used by the siblings: `Project.toml` with `[deps]`/`[weakdeps]`/`[extensions]`/`[compat]` and a `[targets] test = [...]` block; `src/EBRDo.jl` as the module root that `include`s focused single-purpose files and declares `__init__`; `ext/` for the DataFrames extension; and `test/runtests.jl` that `include`s per-topic `test_*.jl` files inside one top-level `@testset`. Target `julia = "1.10"`.

## Development commands

Run from the package root once `Project.toml` exists.

```bash
# Resolve and install dependencies
julia --project -e 'using Pkg; Pkg.instantiate()'

# Run the full test suite (what CI runs)
julia --project -e 'using Pkg; Pkg.test()'

# Run a single test file (test deps live in [targets].test, so use TestEnv)
julia --project -e 'using TestEnv; TestEnv.activate(); include("test/test_groups.jl")'

# Format the whole package (SciML style)
julia -e 'using JuliaFormatter; format(".")'
```

Interactive development: start `julia --project`, then `using Revise, EBRDo` for hot-reloaded edits. `TestEnv`, `JuliaFormatter`, and `Revise` are expected in the global environment, not package deps.

> Tip: if you make `test/runtests.jl` filter `ARGS`, single files can be run with `Pkg.test(; test_args=["groups"])`. The siblings don't do this yet.
