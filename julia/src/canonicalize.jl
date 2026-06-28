# Input → canonical ISO3 resolution. Every classifier funnels its country column through
# `_canonical`, so membership tests are independent of whether a value is ISO2, ISO3,
# ISO-numeric, or a country name. Resolution runs once per unique value.
#
# Each unique value is resolved INDEPENDENTLY in priority order (overrides → ISO3 → ISO2
# → ISO-numeric → name); the first hit wins. Nothing is inferred from a value's
# neighbours, so mixed-scheme columns, case/accent variants, and the EBRD-specific
# spellings all resolve, and an unresolvable value simply becomes `missing`.

# Integer ISO-numeric code for a value, or `nothing` if it is not numeric/all-digits.
function _as_iso3n(v)
    v isa Integer && return Int(v)
    v isa Real && isinteger(v) && return Int(v)
    if v isa AbstractString && occursin(r"^[0-9]+$", v)
        return parse(Int, v)
    end
    return nothing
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
        return [v isa AbstractString ?
                CountryCodes.standardize_name(v; destination = :iso3c, warn = false) :
                missing for v in vals]
    end
end

# Resolve the unique values via the per-value cascade. `origin_scheme`, when given,
# restricts the cascade to that single scheme (overrides still applied first).
function _resolve_uniques(uniques; origin_scheme = nothing, warn = true)
    n = length(uniques)
    out = Vector{Union{String, Missing}}(missing, n)
    norm = [v isa AbstractString ? strip(v) : v for v in uniques]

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
            @warn "EBRDize: could not resolve $(length(bad)) value(s) to a country" unmatched=bad
    end
    return out
end

"""
    _canonical(values; origin_scheme=nothing, column=nothing, warn=true)

Map a vector of country identifiers (ISO2 / ISO3 / ISO-numeric / name) to a
`Vector{Union{String,Missing}}` of canonical ISO3 (Kosovo → `"KOS"`). `missing` inputs
propagate; unresolved values become `missing`. `column` is accepted for call-site
compatibility but unused (resolution is per-value, not per-column).
"""
function _canonical(values::AbstractVector; origin_scheme = nothing,
        column = nothing, warn = true)
    uniques = unique(skipmissing(values))
    isempty(uniques) && return Vector{Union{String, Missing}}(missing, length(values))
    resolved = _resolve_uniques(collect(uniques); origin_scheme, warn)
    map = Dict(u => r for (u, r) in zip(uniques, resolved))
    return [ismissing(v) ? missing : get(map, v, missing) for v in values]
end
