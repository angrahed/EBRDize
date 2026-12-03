# EBRD-spelled country names. Keyed by canonical ISO3, so the messy CountryCodes
# English spellings ("Hong Kong SAR China", "Turkey", …) never need string surgery —
# the override Dict simply assigns the EBRD form per code, and everything else falls
# through to CountryCodes `country_name_en`.

# EBRD spelling for a single canonical ISO3 (or `missing`).
function _ebrd_name_one(iso3)
    ismissing(iso3) && return missing
    haskey(_EBRD_NAME, iso3) && return _EBRD_NAME[iso3]
    return CountryCodes.countrycode(iso3, :iso3c => :country_name_en; warn = false)
end

"""
    ebrd_coos() -> Vector{String}

Return the EBRD-spelled country names of all 41 EBRD Countries of Operation, in
the package's canonical reference order. Each call returns a new vector.

# Examples
```julia
ebrd_coos()[1:3]                      # ["Kazakhstan", "Kyrgyz Republic", "Mongolia"]
```
"""
ebrd_coos() = [_EBRD_NAME[iso3] for iso3 in _COO_LIST]

# Display name for error messages: EBRD name if known, else the raw code.
_display_name(iso3) = something(_ebrd_name_one(iso3), iso3)

# Consistently `Union{String,Missing}`-typed column (matches the other classifiers).
_name_col(iso3) = Union{String, Missing}[_ebrd_name_one(i) for i in iso3]

"""
    ebrd_name(x; origin_scheme=nothing, warn=true)

EBRD-spelled English country name for `x` (a scalar or vector of ISO2 / ISO3 / name
identifiers). Uses EBRD's preferred forms — `Czechia`, `Türkiye`, `Taipei China`,
`Hong Kong SAR`, `Macao SAR`, `West Bank and Gaza` — and falls back to the standard
English name otherwise. Unresolved input returns `missing`.

# Examples
```julia
ebrd_name("TUR")                       # "Türkiye"
ebrd_name(["TWN", "HKG", "FRA"])       # ["Taipei China", "Hong Kong SAR", "France"]
ebrd_name("Kazakhstan")                # "Kazakhstan"
```
"""
function ebrd_name(x::AbstractVector; origin_scheme = nothing, warn = true)
    iso3, index = _resolve(x; origin_scheme, warn)
    return _scatter(_name_col(iso3), index)
end

ebrd_name(x; kwargs...) = only(ebrd_name([x]; kwargs...))
ebrd_name(::Missing; kwargs...) = missing
