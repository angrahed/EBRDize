# Groups & comparators

## EBRD region groups

`ebrd_region` returns the official EBRD grouping of its Countries of Operation:

| Group | Abbreviation |
|---|---|
| Central Europe and the Baltic states | CEB |
| Central Asia | — |
| Eastern Europe and the Caucasus | EEC |
| South-eastern Europe | — |
| Southern and Eastern Mediterranean | SEMED |
| Türkiye | — |
| Sub-Saharan Africa | SSA |

Pass `abbreviate = true` to get CEB/EEC/SEMED/SSA where an abbreviation exists.

## Transition Report groups

`transition_group` returns the grouping used in EBRD's *Transition Report*. It differs
from the region grouping: Bulgaria and Romania move from South-eastern Europe into
**EBRD-EU**, and the remaining South-eastern Europe economies become **Western
Balkans**.

```jldoctest
julia> using EBRDize

julia> ebrd_region("BGR"), transition_group("BGR")
("South-eastern Europe", "EBRD-EU")

julia> ebrd_region("KOS"), transition_group("KOS")
("South-eastern Europe", "Western Balkans")
```

## Comparators

Both `ebrd_region` and `transition_group` also place **non-COO comparator** countries
into a group, controlled by the `comparators` keyword (a vector of strings). The
default is `["Advanced Europe"]`. The accepted groups are:

```jldoctest
julia> using EBRDize

julia> ebrd_comparator_groups()
7-element Vector{String}:
 "Advanced Europe"
 "Advanced Economies"
 "IMF Advanced Economies"
 "IMF EMDEs"
 "IMF EMMIEs"
 "IMF LIDCs"
 "EBRD Emerging Europe"
```

A country outside every selected group is `missing`. **Ireland is always excluded**
from comparator groups (its macro data is distorted by MNC profit-shifting).

### Conflict detection

A country may fall into at most one selected comparator group. Overlapping selections
raise an error naming the offending countries — this is data-driven, so it catches
Advanced Europe ⊂ Advanced Economies ⊂≈ IMF Advanced Economies, and IMF EMDEs ≈ IMF
EMMIEs ∪ IMF LIDCs, without any hand-maintained conflict table:

```julia
julia> ebrd_region("DEU"; comparators = ["Advanced Europe", "Advanced Economies"])
ERROR: ArgumentError: EBRDize: comparator groups overlap; each country may fall in at
most one selected group. Conflicts — Germany (DEU): Advanced Europe & Advanced
Economies; ...
```

Disjoint selections are fine:

```jldoctest
julia> using EBRDize

julia> ebrd_region("CHN"; comparators = ["IMF EMMIEs", "IMF LIDCs"])
"IMF EMMIEs"
```

## Combined group

`combined_group` collapses everything into a single column with the precedence
EBRD-EU → EBRD Emerging Europe → the chosen `advanced` bucket → IMF EMMIEs → IMF
LIDCs, and `missing` otherwise:

```jldoctest
julia> using EBRDize

julia> combined_group(["BGR", "UKR", "DEU", "CHN", "BGD"])
5-element Vector{Union{Missing, String}}:
 "EBRD-EU"
 "EBRD Emerging Europe"
 "Advanced Europe"
 "IMF EMMIEs"
 "IMF LIDCs"
```
