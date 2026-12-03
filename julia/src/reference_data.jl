# Reference data for the EBRD classification, authored directly from the spec in
# CLAUDE.md. Country-of-Operation membership and the EBRD/Transition groupings are
# keyed by ISO3 (the spec gives them as ISO3); comparator groups are authored as
# country-name lists (auditable against the IMF/EBRD source documents) and resolved
# to ISO3 once at load time via CountryCodes.
#
# Kosovo has no ISO3 in CountryCodes, so EBRDo adopts "KOS" as its canonical key
# (matching the spec's COO table) and accepts every common Kosovo code/name as input.

# ----- EBRD Countries of Operation (ISO3, spec table order) ------------------

const _COO_LIST = ["KAZ", "KGZ", "MNG", "TJK", "TKM", "UZB",                      # Central Asia
    "HRV", "EST", "HUN", "LVA", "LTU", "POL", "SVK", "SVN",        # CEB
    "ARM", "AZE", "GEO", "MDA", "UKR",                             # EEC
    "ALB", "BIH", "BGR", "KOS", "MNE", "MKD", "ROU", "SRB",        # South-eastern Europe
    "EGY", "JOR", "LBN", "MAR", "TUN", "PSE", "IRQ",               # SEMED
    "TUR",                                                          # Türkiye
    "NGA", "BEN", "CIV", "KEN", "SEN", "GHA"]                       # SSA

const _COO = Set(_COO_LIST)

# ----- EBRD-spelled names (ISO3 => name) -------------------------------------
# COO spellings come straight from the spec's COO table. Czechia's spelling is
# retained after its March 2026 exit from EBRD operations, alongside the three other
# non-COO spellings the spec calls out. Everything else falls through to CountryCodes
# `country_name_en`.

const _EBRD_NAME = Dict("KAZ" => "Kazakhstan", "KGZ" => "Kyrgyz Republic",
    "MNG" => "Mongolia", "TJK" => "Tajikistan", "TKM" => "Turkmenistan",
    "UZB" => "Uzbekistan", "HRV" => "Croatia", "CZE" => "Czechia",
    "EST" => "Estonia", "HUN" => "Hungary", "LVA" => "Latvia",
    "LTU" => "Lithuania", "POL" => "Poland", "SVK" => "Slovakia",
    "SVN" => "Slovenia", "ARM" => "Armenia", "AZE" => "Azerbaijan",
    "GEO" => "Georgia", "MDA" => "Moldova", "UKR" => "Ukraine", "ALB" => "Albania",
    "BIH" => "Bosnia and Herzegovina", "BGR" => "Bulgaria", "KOS" => "Kosovo",
    "MNE" => "Montenegro", "MKD" => "North Macedonia", "ROU" => "Romania",
    "SRB" => "Serbia", "EGY" => "Egypt", "JOR" => "Jordan", "LBN" => "Lebanon",
    "MAR" => "Morocco", "TUN" => "Tunisia", "PSE" => "West Bank and Gaza",
    "TUR" => "Türkiye", "NGA" => "Nigeria", "BEN" => "Benin",
    "CIV" => "Côte d'Ivoire", "KEN" => "Kenya", "SEN" => "Senegal",
    "IRQ" => "Iraq", "GHA" => "Ghana",
    # non-COO special spellings (CLAUDE.md §2)
    "TWN" => "Taipei China", "HKG" => "Hong Kong SAR", "MAC" => "Macao SAR")

# ----- Official EBRD region groups (ISO3 => region) --------------------------

const _CEB = ["HRV", "EST", "HUN", "LVA", "LTU", "POL", "SVK", "SVN"]
const _CENTRAL_ASIA = ["KAZ", "KGZ", "MNG", "TJK", "TKM", "UZB"]
const _EEC = ["ARM", "AZE", "GEO", "MDA", "UKR"]
const _SEE = ["ALB", "BIH", "BGR", "KOS", "MNE", "MKD", "ROU", "SRB"]
const _SEMED = ["EGY", "JOR", "IRQ", "LBN", "MAR", "TUN", "PSE"]
const _SSA = ["BEN", "CIV", "GHA", "KEN", "NGA", "SEN"]

const _REGION = Dict{String, String}(
    vcat([c => "Central Europe and the Baltic states" for c in _CEB],
    [c => "Central Asia" for c in _CENTRAL_ASIA],
    [c => "Eastern Europe and the Caucasus" for c in _EEC],
    [c => "South-eastern Europe" for c in _SEE],
    [c => "Southern and Eastern Mediterranean" for c in _SEMED],
    ["TUR" => "Türkiye"],
    [c => "Sub-Saharan Africa" for c in _SSA]))

# ----- Transition Report groups (ISO3 => group) ------------------------------

const _EBRD_EU_LIST = ["BGR", "HRV", "EST", "HUN", "LVA", "LTU", "POL",
    "ROU", "SVK", "SVN"]
const _WESTERN_BALKANS = ["ALB", "BIH", "KOS", "MNE", "MKD", "SRB"]

const _TRANSITION = Dict{String, String}(
    vcat([c => "EBRD-EU" for c in _EBRD_EU_LIST],
    [c => "Central Asia" for c in _CENTRAL_ASIA],
    [c => "Eastern Europe and the Caucasus" for c in _EEC],
    [c => "Western Balkans" for c in _WESTERN_BALKANS],
    [c => "Southern and Eastern Mediterranean" for c in _SEMED],
    ["TUR" => "Türkiye"],
    [c => "Sub-Saharan Africa" for c in _SSA]))

# Region-label abbreviations (full => short), applied when `abbreviate=true`.
const _ABBREV = Dict("Central Europe and the Baltic states" => "CEB",
    "Eastern Europe and the Caucasus" => "EEC",
    "Southern and Eastern Mediterranean" => "SEMED",
    "Sub-Saharan Africa" => "SSA")

# ----- Combined-column building blocks (ISO3) --------------------------------

const _EBRD_EU = Set(_EBRD_EU_LIST)
const _EMERGING_EUROPE = Set(vcat(_WESTERN_BALKANS, ["MDA", "UKR", "TUR"]))

# ----- Comparator groups (authored as names; resolved at load) ---------------

const _ADVANCED_EUROPE = ["Austria", "Denmark", "Norway", "Finland", "Iceland",
    "Sweden", "Germany", "Netherlands", "Belgium", "Luxembourg",
    "United Kingdom", "France", "Italy", "Spain", "Portugal", "Switzerland"]

const _ADVANCED_ECONOMIES = vcat(_ADVANCED_EUROPE,
    ["United States", "Canada", "Australia", "Japan", "South Korea", "New Zealand"])

const _IMF_ADVANCED_ECONOMIES = ["Australia", "Austria", "Belgium", "Canada",
    "Cyprus", "Denmark", "Finland", "France", "Germany", "Greece", "Iceland",
    "Ireland", "Israel", "Italy", "Japan", "Korea", "Luxembourg", "Malta",
    "the Netherlands", "New Zealand", "Norway", "Portugal", "Singapore", "Spain",
    "Sweden", "Switzerland", "United Kingdom", "United States"]

const _IMF_EMDES = ["Algeria", "Angola", "Argentina", "Bahrain", "Bangladesh",
    "Barbados", "Belarus", "Belize", "Bhutan", "Bolivia", "Botswana", "Brazil",
    "Brunei Darussalam", "Burkina Faso", "Burundi", "Cabo Verde", "Cambodia",
    "Cameroon", "Central African Republic", "Chad", "Chile", "China", "Colombia",
    "Comoros", "Democratic Republic of the Congo", "Republic of the Congo",
    "Costa Rica", "Djibouti", "Dominican Republic", "Ecuador", "El Salvador",
    "Equatorial Guinea", "Eswatini", "Ethiopia", "Fiji", "Gabon", "The Gambia",
    "Guatemala", "Guinea", "Guinea-Bissau", "Guyana", "Honduras", "India",
    "Indonesia", "Iran", "Jamaica", "Kuwait", "Lesotho", "Liberia", "Libya",
    "Madagascar", "Malawi", "Malaysia", "Maldives", "Mali", "Mauritania",
    "Mauritius", "Mexico", "Mozambique", "Myanmar", "Namibia", "Nepal",
    "Nicaragua", "Niger", "Oman", "Pakistan", "Panama", "Papua New Guinea",
    "Paraguay", "Peru", "Philippines", "Qatar", "Russia", "Rwanda",
    "Saudi Arabia", "Seychelles", "Sierra Leone", "South Africa", "Sri Lanka",
    "Sudan", "Suriname", "Syria", "São Tomé and Príncipe", "Tanzania", "Thailand",
    "Togo", "Tonga", "Trinidad and Tobago", "Uganda", "United Arab Emirates",
    "Uruguay", "Venezuela", "Vietnam", "Yemen", "Zambia", "Zimbabwe"]

const _IMF_EMMIES = ["Brunei Darussalam", "China", "Fiji", "India", "Indonesia",
    "Malaysia", "Maldives", "Marshall Islands", "Micronesia", "Nauru", "Palau",
    "Philippines", "Samoa", "Sri Lanka", "Thailand", "Tonga", "Tuvalu", "Vanuatu",
    "Vietnam", "Belarus", "Russia", "Antigua and Barbuda", "Argentina", "Aruba",
    "The Bahamas", "Barbados", "Belize", "Bolivia", "Brazil", "Chile", "Colombia",
    "Costa Rica", "Dominica", "Dominican Republic", "Ecuador", "El Salvador",
    "Grenada", "Guatemala", "Guyana", "Jamaica", "Mexico", "Panama", "Paraguay",
    "Peru", "St. Kitts and Nevis", "St. Lucia", "St. Vincent and the Grenadines",
    "Suriname", "Trinidad and Tobago", "Uruguay", "Venezuela", "Algeria",
    "Bahrain", "Iran", "Kuwait", "Libya", "Oman", "Pakistan", "Qatar",
    "Saudi Arabia", "United Arab Emirates", "Angola", "Botswana", "Cabo Verde",
    "Equatorial Guinea", "Eswatini", "Gabon", "Mauritius", "Namibia",
    "Seychelles", "South Africa"]

const _IMF_LIDCS = ["Bangladesh", "Bhutan", "Cambodia", "Kiribati", "Lao P.D.R.",
    "Myanmar", "Nepal", "Papua New Guinea", "Solomon Islands", "Timor-Leste",
    "Haiti", "Honduras", "Nicaragua", "Afghanistan", "Djibouti", "Mauritania",
    "Somalia", "Sudan", "Yemen", "Burkina Faso", "Burundi", "Cameroon",
    "Central African Republic", "Chad", "Comoros",
    "Democratic Republic of the Congo", "Republic of Congo", "Eritrea",
    "Ethiopia", "The Gambia", "Guinea", "Guinea-Bissau", "Lesotho", "Liberia",
    "Madagascar", "Malawi", "Mali", "Mozambique", "Niger", "Rwanda",
    "São Tomé and Príncipe", "Sierra Leone", "South Sudan", "Tanzania", "Togo",
    "Uganda", "Zambia", "Zimbabwe"]

# Name-keyed comparator groups (resolved to ISO3 Sets in __init__). "EBRD Emerging
# Europe" is ISO3-defined (Western Balkans + MDA + UKR + TUR) and injected directly.
const _COMPARATOR_NAMES = Dict("Advanced Europe" => _ADVANCED_EUROPE,
    "Advanced Economies" => _ADVANCED_ECONOMIES,
    "IMF Advanced Economies" => _IMF_ADVANCED_ECONOMIES,
    "IMF EMDEs" => _IMF_EMDES, "IMF EMMIEs" => _IMF_EMMIES,
    "IMF LIDCs" => _IMF_LIDCS)

# The accepted comparator names (display order).
const _COMPARATOR_ORDER = ["Advanced Europe", "Advanced Economies",
    "IMF Advanced Economies", "IMF EMDEs", "IMF EMMIEs", "IMF LIDCs",
    "EBRD Emerging Europe"]

# Always omitted from comparator groups (MNC profit-shifting distorts its macro data).
const _COMPARATOR_EXCLUDE = Set(["IRL"])

# ----- Kosovo + name resolution overrides ------------------------------------
# CountryCodes returns `missing` for these; EBRDo fills them. `_NAME_OVERRIDES`
# is consulted before CountryCodes on every name path (reference lists and input).

const _NAME_OVERRIDES = Dict("Kosovo" => "KOS", "Micronesia" => "FSM",
    "West Bank and Gaza" => "PSE", "Taipei China" => "TWN")

# Kosovo code/name aliases → canonical "KOS" (used as `custom_match` on code paths
# and for direct iso3c normalization). UVK is an IMF code for Kosovo (the IMF's country
# list carries both UVK and KOS); KSV labels Kosovo in World Bank microdata from 2013,
# 2016 and 2019.
const _KOSOVO = Dict("KOS" => "KOS", "XK" => "KOS", "XKX" => "KOS", "XKK" => "KOS",
    "RKS" => "KOS", "KV" => "KOS", "UVK" => "KOS", "KSV" => "KOS", "Kosovo" => "KOS",
    "Republic of Kosovo" => "KOS", "Kosova" => "KOS", "Kosovo*" => "KOS")

# Codes in use for other Countries of Operation that are not current ISO codes: WBG is
# the IMF's code for West Bank and Gaza, and ROM was Romania's ISO alpha-3 code until
# 1 February 2002.
const _CODE_ALIASES = Dict("WBG" => "PSE", "ROM" => "ROU")

# Standard English names (as CountryCodes spells them) that have no ISO3 there → the
# canonical key. This is what lets every Kosovo spelling CountryCodes recognises resolve,
# not only the exact aliases above.
const _ENGLISH_NAME_ISO3 = Dict("Kosovo" => "KOS")

# Case-insensitive override lookup (Kosovo aliases ∪ name fixes ∪ code aliases), keyed
# by lowercase. Applied first, per value, by the resolution cascade in `canonicalize.jl`.
const _OVERRIDE_LC = let
    d = Dict{String, String}()
    for (k, v) in merge(_KOSOVO, _NAME_OVERRIDES, _CODE_ALIASES)
        lk = lowercase(k)
        haskey(d, lk) || (d[lk] = v)
    end
    d
end

# ----- Resolved comparator sets (filled in __init__) -------------------------

const _COMPARATOR_SETS = Ref{Dict{String, Set{String}}}()

"""
    _resolve_name(name) -> Union{String,Missing}

Resolve a single country name to canonical ISO3. `_NAME_OVERRIDES` wins over
CountryCodes; otherwise defer to `standardize_name` (multilingual / misspelling
tolerant). Returns `missing` if nothing resolves.
"""
function _resolve_name(name)
    haskey(_KOSOVO, name) && return _KOSOVO[name]
    haskey(_NAME_OVERRIDES, name) && return _NAME_OVERRIDES[name]
    return CountryCodes.standardize_name(name; destination = :iso3c, warn = false)
end

"""
    _build_comparator_sets() -> Dict{String,Set{String}}

Resolve every name-keyed comparator list to a Set of ISO3 codes, add the
ISO3-defined `"EBRD Emerging Europe"`, and strip the always-excluded countries
(Ireland). Throws naming the offending `(group, name)` pairs if any name fails to
resolve — this is the loud guard against silent drops. Called once from `__init__`.
"""
function _build_comparator_sets()
    sets = Dict{String, Set{String}}()
    failures = Tuple{String, String}[]
    for (group, names) in _COMPARATOR_NAMES
        codes = Set{String}()
        for n in names
            iso3 = _resolve_name(n)
            ismissing(iso3) ? push!(failures, (group, n)) : push!(codes, iso3)
        end
        sets[group] = setdiff(codes, _COMPARATOR_EXCLUDE)
    end
    isempty(failures) ||
        error("EBRDo: comparator names failed to resolve to ISO3: " *
              join(("$g => \"$n\"" for (g, n) in failures), ", "))
    sets["EBRD Emerging Europe"] = setdiff(_EMERGING_EUROPE, _COMPARATOR_EXCLUDE)
    return sets
end

"""
    _validate_reference_data()

Assert the static ISO3 tables are internally consistent: the region/transition
keys are exactly the COO set, every COO has an EBRD name, and the combined-column
sets are COO subsets. (Comparator-name resolution is validated by
[`_build_comparator_sets`](@ref).) Run at `__init__` and re-checked in the tests.
"""
function _validate_reference_data()
    Set(keys(_REGION)) == _COO ||
        error("EBRDo: _REGION keys do not match the COO set")
    Set(keys(_TRANSITION)) == _COO ||
        error("EBRDo: _TRANSITION keys do not match the COO set")
    issubset(_COO, keys(_EBRD_NAME)) ||
        error("EBRDo: every COO must have an EBRD name: missing " *
              string(setdiff(_COO, keys(_EBRD_NAME))))
    issubset(_EBRD_EU, _COO) || error("EBRDo: _EBRD_EU must be a subset of COOs")
    issubset(_EMERGING_EUROPE, _COO) ||
        error("EBRDo: _EMERGING_EUROPE must be a subset of COOs")
    return nothing
end

"""
    _ensure_loaded!()

Idempotently populate `_COMPARATOR_SETS`. Used by both `__init__` and the
precompile workload (which runs before `__init__`).
"""
function _ensure_loaded!()
    isassigned(_COMPARATOR_SETS) && return nothing
    _COMPARATOR_SETS[] = _build_comparator_sets()
    return nothing
end
