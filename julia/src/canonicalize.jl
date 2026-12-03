# Input → canonical ISO3 resolution. Every classifier funnels its country column through
# `_resolve`, so membership tests are independent of whether a value is ISO2, ISO3,
# ISO-numeric, or a country name.
#
# The work is done once per distinct value: `_resolve` returns the canonical ISO3 of each
# distinct input and, for every row, the position of its value among them. The classifiers
# build each column on the distinct values and `_scatter` copies it to the rows by integer
# index, so a table of a million rows costs one hash lookup per row and nothing else.
#
# Each distinct value is resolved INDEPENDENTLY in priority order (overrides → ISO3 → ISO2
# → ISO-numeric → name); the first hit wins. Nothing is inferred from a value's
# neighbours, so mixed-scheme columns, case/accent variants, and the EBRD-specific
# spellings all resolve, and an unresolvable value simply becomes `missing`.

# Integer ISO-numeric code for a value, or `nothing` if it is not numeric/all-digits.
# ISO-numeric codes have three digits, so anything outside 0:999 (a long digit string,
# a huge float) is not one; it resolves to `missing` rather than overflowing.
function _as_iso3n(v)
    if v isa AbstractString
        occursin(r"^[0-9]+$", v) || return nothing
        v = tryparse(Int, v)
    end
    (v isa Real && isinteger(v) && 0 <= v <= 999) || return nothing
    return Int(v)
end

# Text that is not an `AbstractString` (a `CategoricalValue`, a `Symbol`) is resolved by
# its string form; numbers are left for the ISO-numeric step.
_normalize(v::AbstractString) = strip(v)
_normalize(v::Real) = v
_normalize(v) = strip(string(v))

# Names go through CountryCodes: `standardize_name` (multilingual, tolerant of case,
# accents and misspellings) gives the standard English name, which is then converted to
# ISO3. Kosovo has a standard name but no ISO3 in CountryCodes, so every spelling that
# CountryCodes recognises as Kosovo ("Kosovo (under UNSCR 1244)", "Kosovo, Rep.") is
# mapped to its canonical key through `_ENGLISH_NAME_ISO3`.
function _resolve_names(vals)
    out = Vector{Union{String, Missing}}(missing, length(vals))
    idx = findall(v -> v isa AbstractString, vals)
    isempty(idx) && return out
    english = CountryCodes.standardize_name(String[vals[i] for i in idx]; warn = false)
    named = findall(!ismissing, english)
    iso3 = CountryCodes.countrycode(english[named], :country_name_en => :iso3c;
        warn = false)
    for (k, j) in enumerate(named)
        out[idx[j]] = coalesce(iso3[k], get(_ENGLISH_NAME_ISO3, english[j], missing))
    end
    return out
end

# Resolve a vector of (normalized) values under a single scheme; `missing` where unmatched.
function _resolve_scheme(vals, scheme)
    if scheme === :iso3c || scheme === :iso2c
        up = [v isa AbstractString ? uppercase(v) : v for v in vals]
        return CountryCodes.countrycode(up, scheme => :iso3c; warn = false)
    elseif scheme === :iso3n
        out = Vector{Union{String, Missing}}(missing, length(vals))
        idx = Int[]
        nums = Int[]
        for (k, v) in enumerate(vals)
            n = _as_iso3n(v)
            n === nothing || (push!(idx, k); push!(nums, n))
        end
        if !isempty(nums)
            res = CountryCodes.countrycode(nums, :iso3n => :iso3c; warn = false)
            for (j, k) in enumerate(idx)
                out[k] = res[j]
            end
        end
        return out
    else  # :country_name_en / :country_name — case- and accent-tolerant
        return _resolve_names(vals)
    end
end

# Resolve the distinct values via the per-value cascade. `origin_scheme`, when given,
# restricts the cascade to that single scheme (overrides still applied first).
function _resolve_uniques(uniques; origin_scheme = nothing, warn = true)
    n = length(uniques)
    out = Vector{Union{String, Missing}}(missing, n)
    norm = [_normalize(v) for v in uniques]

    for i in 1:n
        norm[i] isa AbstractString || continue
        o = get(_OVERRIDE_LC, lowercase(norm[i]), nothing)
        o === nothing || (out[i] = o)
    end

    schemes = origin_scheme === nothing ?
              (:iso3c, :iso2c, :iso3n, :country_name_en) : (origin_scheme,)
    for scheme in schemes
        idx = [i for i in 1:n if ismissing(out[i])]
        isempty(idx) && break
        res = _resolve_scheme(norm[idx], scheme)
        for (k, i) in enumerate(idx)
            ismissing(res[k]) || (out[i] = res[k])
        end
    end

    if warn
        bad = [uniques[i] for i in 1:n if ismissing(out[i])]
        isempty(bad) ||
            @warn "EBRDo: could not resolve $(length(bad)) value(s) to a country" unmatched=bad
    end
    return out
end

# The distinct non-missing values of `values` in order of first appearance, and for each
# row its position among them (0 for `missing`).
function _unique_index(values::AbstractVector)
    K = nonmissingtype(eltype(values))
    K === Union{} && (K = Any)          # nothing but `missing`
    return _unique_index!(K[], Dict{K, Int}(), values)
end

function _unique_index!(uniques::Vector{K}, seen::Dict{K, Int}, values) where {K}
    index = Vector{Int}(undef, length(values))
    for (i, v) in enumerate(values)
        if v === missing
            index[i] = 0
        else
            j = get(seen, v, 0)
            if j == 0
                push!(uniques, v)
                j = seen[v] = length(uniques)
            end
            index[i] = j
        end
    end
    return uniques, index
end

"""
    _resolve(values; origin_scheme=nothing, warn=true) -> (iso3, index)

Resolve a vector of country identifiers (ISO2 / ISO3 / ISO-numeric / name) once per
distinct value. `iso3` holds the canonical ISO3 (Kosovo → `"KOS"`) of each distinct
non-missing value, in order of first appearance, with `missing` where a value cannot be
resolved. `index[i]` is the position in `iso3` of row `i`, or `0` where the input is
`missing`.
"""
function _resolve(values::AbstractVector; origin_scheme = nothing, warn = true)
    uniques, index = _unique_index(values)
    return _resolve_uniques(uniques; origin_scheme, warn), index
end

# Copy a column built on the distinct values to the rows. Rows whose input is `missing`
# (index 0) are `missing`.
function _scatter(col::Vector{T}, index::Vector{Int}) where {T}
    out = Vector{T}(undef, length(index))
    @inbounds for i in eachindex(index)
        j = index[i]
        out[i] = j == 0 ? missing : col[j]
    end
    return out
end

"""
    _canonical(values; origin_scheme=nothing, warn=true)

Map a vector of country identifiers to a `Vector{Union{String,Missing}}` of canonical
ISO3, one per row. `missing` inputs propagate; unresolved values become `missing`.
"""
function _canonical(values::AbstractVector; origin_scheme = nothing, warn = true)
    iso3, index = _resolve(values; origin_scheme, warn)
    return _scatter(iso3, index)
end
