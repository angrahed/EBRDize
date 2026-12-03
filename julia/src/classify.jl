# EBRD classifications over a canonical ISO3. Each public function accepts a scalar
# or a vector and shares the per-ISO3 logic with the `ebrdo` umbrella through the
# `_*_col` builders below. The builders run on the distinct input values that `_resolve`
# returns, never on the rows; `_scatter` then copies each column to the rows.

const _ADVANCED_GROUPS = ("Advanced Europe", "Advanced Economies",
    "IMF Advanced Economies")

"""
    ebrd_comparator_groups() -> Vector{String}

The comparator-group names accepted by `comparators`/`advanced`, in display order.
"""
ebrd_comparator_groups() = copy(_COMPARATOR_ORDER)

# ----- Comparator selection → conflict-checked plan --------------------------

"""
    _comparator_plan(selected) -> Dict{String,String}

Compile a selection of comparator group names into an `iso3 => group` map. A country
may fall into at most one selected group; overlapping selections (e.g. Advanced
Europe ⊂ Advanced Economies, or IMF EMDEs ≈ EMMIEs ∪ LIDCs) raise an error naming the
offending countries — no hand-maintained conflict matrix. Ireland is already stripped
from every group.
"""
function _comparator_plan(selected)
    sel0 = selected isa AbstractString ? [selected] : collect(selected)
    sel = unique(String[string(g) for g in sel0])   # dedup; tolerate non-string elements
    sets = _COMPARATOR_SETS[]
    for g in sel
        haskey(sets, g) || throw(ArgumentError(
            "EBRDo: unknown comparator group \"$g\". " *
            "Available: $(ebrd_comparator_groups())"))
    end
    membership = Dict{String, Vector{String}}()
    for g in sel, c in sets[g]

        push!(get!(membership, c, String[]), g)
    end
    conflicts = [(c, gs) for (c, gs) in membership if length(gs) > 1]
    if !isempty(conflicts)
        detail = join(
            ("$(_display_name(c)) ($c): " * join(gs, " & ")
            for (c, gs) in conflicts), "; ")
        throw(ArgumentError(
            "EBRDo: comparator groups overlap; each country may fall in at most " *
            "one selected group. Conflicts — $detail"))
    end
    return Dict(c => only(gs) for (c, gs) in membership)
end

function _check_advanced(advanced)
    advanced in _ADVANCED_GROUPS || throw(ArgumentError(
        "EBRDo: `advanced` must be one of $(collect(_ADVANCED_GROUPS)); got \"$advanced\"."))
end

# ----- Per-ISO3 classifications + column builders ----------------------------

_coo_one(iso3) = ismissing(iso3) ? missing : (iso3 in _COO ? 1 : 0)
_coo_col(iso3) = Union{Int, Missing}[_coo_one(i) for i in iso3]

function _region_one(iso3, plan, abbreviate)
    ismissing(iso3) && return missing
    if haskey(_REGION, iso3)
        r = _REGION[iso3]
        return abbreviate ? get(_ABBREV, r, r) : r
    end
    return get(plan, iso3, missing)
end
function _region_col(iso3, plan, abbreviate)
    Union{String, Missing}[_region_one(i, plan, abbreviate) for i in iso3]
end

function _transition_one(iso3, plan, abbreviate)
    ismissing(iso3) && return missing
    if haskey(_TRANSITION, iso3)
        t = _TRANSITION[iso3]
        return abbreviate ? get(_ABBREV, t, t) : t
    end
    return get(plan, iso3, missing)
end
function _transition_col(iso3, plan, abbreviate)
    Union{String, Missing}[_transition_one(i, plan, abbreviate) for i in iso3]
end

function _combined_col(iso3, advanced)
    _check_advanced(advanced)
    sets = _COMPARATOR_SETS[]
    adv, emm, lid = sets[advanced], sets["IMF EMMIEs"], sets["IMF LIDCs"]
    classify(i) = begin
        ismissing(i) && return missing
        i in _EBRD_EU && return "EBRD-EU"
        i in _EMERGING_EUROPE && return "EBRD Emerging Europe"
        i in adv && return advanced
        i in emm && return "IMF EMMIEs"
        i in lid && return "IMF LIDCs"
        return missing
    end
    return Union{String, Missing}[classify(i) for i in iso3]
end

# ----- Public scalar/vector classifiers --------------------------------------

"""
    is_ebrd_coo(x; origin_scheme=nothing, warn=true)

`1` if `x` is an EBRD Country of Operation, `0` if it resolves to some other country,
`missing` if it cannot be resolved. Accepts a scalar or vector of ISO2 / ISO3 / name
identifiers.

# Examples
```julia
is_ebrd_coo("Kazakhstan")              # 1
is_ebrd_coo(["KAZ", "USA", "Xyz"])     # [1, 0, missing]
```
"""
function is_ebrd_coo(x::AbstractVector; origin_scheme = nothing, warn = true)
    iso3, index = _resolve(x; origin_scheme, warn)
    return _scatter(_coo_col(iso3), index)
end
is_ebrd_coo(x; kwargs...) = only(is_ebrd_coo([x]; kwargs...))
is_ebrd_coo(::Missing; kwargs...) = missing

"""
    ebrd_region(x; comparators=["Advanced Europe"], abbreviate=false, origin_scheme=nothing, warn=true)

The official EBRD region group of `x` (CEB, Central Asia, EEC, South-eastern Europe,
SEMED, Türkiye, SSA). Non-COO countries are placed into the selected `comparators`
groups; countries in neither return `missing`. `abbreviate=true` shortens region
labels to CEB/EEC/SEMED/SSA.
"""
function ebrd_region(x::AbstractVector; comparators = ["Advanced Europe"],
        abbreviate = false, origin_scheme = nothing, warn = true)
    plan = _comparator_plan(comparators)
    iso3, index = _resolve(x; origin_scheme, warn)
    return _scatter(_region_col(iso3, plan, abbreviate), index)
end
ebrd_region(x; kwargs...) = only(ebrd_region([x]; kwargs...))
ebrd_region(::Missing; kwargs...) = missing

"""
    transition_group(x; comparators=["Advanced Europe"], abbreviate=false, origin_scheme=nothing, warn=true)

The *Transition Report* group of `x` (EBRD-EU, Central Asia, EEC, Western Balkans,
SEMED, Türkiye, SSA), with the selected `comparators` placed alongside as in
[`ebrd_region`](@ref).
"""
function transition_group(x::AbstractVector; comparators = ["Advanced Europe"],
        abbreviate = false, origin_scheme = nothing, warn = true)
    plan = _comparator_plan(comparators)
    iso3, index = _resolve(x; origin_scheme, warn)
    return _scatter(_transition_col(iso3, plan, abbreviate), index)
end
transition_group(x; kwargs...) = only(transition_group([x]; kwargs...))
transition_group(::Missing; kwargs...) = missing

"""
    combined_group(x; advanced="Advanced Europe", origin_scheme=nothing, warn=true)

The combined group column: EBRD-EU, EBRD Emerging Europe, the chosen `advanced`
comparator (one of "Advanced Europe", "Advanced Economies", "IMF Advanced
Economies"), IMF EMMIEs, or IMF LIDCs — in that precedence; `missing` otherwise.
"""
function combined_group(x::AbstractVector; advanced = "Advanced Europe",
        origin_scheme = nothing, warn = true)
    iso3, index = _resolve(x; origin_scheme, warn)
    return _scatter(_combined_col(iso3, advanced), index)
end
combined_group(x; kwargs...) = only(combined_group([x]; kwargs...))
combined_group(::Missing; kwargs...) = missing
