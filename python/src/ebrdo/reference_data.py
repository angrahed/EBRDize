"""Reference data for the EBRD classification, ported verbatim from the R package
EBRDo (R/reference-data.R), which is itself ported from the Julia package
EBRDo.jl (src/reference_data.jl).

Country-of-Operation membership and the EBRD/Transition groupings are keyed by ISO3;
comparator groups are authored as country-name lists (auditable against the IMF/EBRD
source documents) and resolved to ISO3 once, lazily, via ``country_converter``.

Kosovo has no ISO3 in ``country_converter`` (it uses ``XKX``), so EBRDo adopts ``"KOS"``
as its canonical key and accepts every common Kosovo code/name as input.
"""

from __future__ import annotations

# ----- EBRD Countries of Operation (ISO3) ------------------------------------

COO_ISO3 = [
    "KAZ", "KGZ", "MNG", "TJK", "TKM", "UZB",                       # Central Asia
    "HRV", "EST", "HUN", "LVA", "LTU", "POL", "SVK", "SVN",         # CEB
    "ARM", "AZE", "GEO", "MDA", "UKR",                              # EEC
    "ALB", "BIH", "BGR", "KOS", "MNE", "MKD", "ROU", "SRB",         # South-eastern Europe
    "EGY", "JOR", "LBN", "MAR", "TUN", "PSE", "IRQ",                # SEMED
    "TUR",                                                          # Türkiye
    "NGA", "BEN", "CIV", "KEN", "SEN", "GHA",                       # SSA
]

# ----- EBRD-spelled names (ISO3 -> name) -------------------------------------
# COO spellings come straight from the spec's COO table. Czechia's spelling is retained
# after its March 2026 exit from EBRD operations, alongside the three other non-COO
# spellings the spec calls out. Everything else falls through to country_converter's
# short English name.

EBRD_NAME_MAP = {
    "KAZ": "Kazakhstan", "KGZ": "Kyrgyz Republic", "MNG": "Mongolia",
    "TJK": "Tajikistan", "TKM": "Turkmenistan", "UZB": "Uzbekistan",
    "HRV": "Croatia", "CZE": "Czechia", "EST": "Estonia", "HUN": "Hungary",
    "LVA": "Latvia", "LTU": "Lithuania", "POL": "Poland", "SVK": "Slovakia",
    "SVN": "Slovenia", "ARM": "Armenia", "AZE": "Azerbaijan", "GEO": "Georgia",
    "MDA": "Moldova", "UKR": "Ukraine", "ALB": "Albania",
    "BIH": "Bosnia and Herzegovina", "BGR": "Bulgaria", "KOS": "Kosovo",
    "MNE": "Montenegro", "MKD": "North Macedonia", "ROU": "Romania", "SRB": "Serbia",
    "EGY": "Egypt", "JOR": "Jordan", "LBN": "Lebanon", "MAR": "Morocco",
    "TUN": "Tunisia", "PSE": "West Bank and Gaza", "TUR": "Türkiye",
    "NGA": "Nigeria", "BEN": "Benin", "CIV": "Côte d'Ivoire", "KEN": "Kenya",
    "SEN": "Senegal", "IRQ": "Iraq", "GHA": "Ghana",
    # non-COO special spellings
    "TWN": "Taipei China", "HKG": "Hong Kong SAR", "MAC": "Macao SAR",
}

# ----- EBRD region groups ----------------------------------------------------

CEB = ["HRV", "EST", "HUN", "LVA", "LTU", "POL", "SVK", "SVN"]
CENTRAL_ASIA = ["KAZ", "KGZ", "MNG", "TJK", "TKM", "UZB"]
EEC = ["ARM", "AZE", "GEO", "MDA", "UKR"]
SEE = ["ALB", "BIH", "BGR", "KOS", "MNE", "MKD", "ROU", "SRB"]
SEMED = ["EGY", "JOR", "IRQ", "LBN", "MAR", "TUN", "PSE"]
SSA = ["BEN", "CIV", "GHA", "KEN", "NGA", "SEN"]


def _named(codes, label):
    """Return {code: label} for every code (the R `.named()` helper)."""
    return {code: label for code in codes}


REGION_MAP = {
    **_named(CEB, "Central Europe and the Baltic states"),
    **_named(CENTRAL_ASIA, "Central Asia"),
    **_named(EEC, "Eastern Europe and the Caucasus"),
    **_named(SEE, "South-eastern Europe"),
    **_named(SEMED, "Southern and Eastern Mediterranean"),
    **_named(["TUR"], "Türkiye"),
    **_named(SSA, "Sub-Saharan Africa"),
}

# ----- Transition Report groups ----------------------------------------------

EBRD_EU_LIST = ["BGR", "HRV", "EST", "HUN", "LVA", "LTU", "POL",
                "ROU", "SVK", "SVN"]
WESTERN_BALKANS = ["ALB", "BIH", "KOS", "MNE", "MKD", "SRB"]

TRANSITION_MAP = {
    **_named(EBRD_EU_LIST, "EBRD-EU"),
    **_named(CENTRAL_ASIA, "Central Asia"),
    **_named(EEC, "Eastern Europe and the Caucasus"),
    **_named(WESTERN_BALKANS, "Western Balkans"),
    **_named(SEMED, "Southern and Eastern Mediterranean"),
    **_named(["TUR"], "Türkiye"),
    **_named(SSA, "Sub-Saharan Africa"),
}

# Region-label abbreviations (full -> short), applied when ``abbreviate=True``.
ABBREV_MAP = {
    "Central Europe and the Baltic states": "CEB",
    "Eastern Europe and the Caucasus": "EEC",
    "Southern and Eastern Mediterranean": "SEMED",
    "Sub-Saharan Africa": "SSA",
}

# ----- Combined-column building blocks (ISO3) --------------------------------

EBRD_EU = list(EBRD_EU_LIST)
EMERGING_EUROPE = list(WESTERN_BALKANS) + ["MDA", "UKR", "TUR"]

# ----- Comparator groups (authored as names; resolved to ISO3 lazily) --------

ADVANCED_EUROPE = [
    "Austria", "Denmark", "Norway", "Finland", "Iceland", "Sweden", "Germany",
    "Netherlands", "Belgium", "Luxembourg", "United Kingdom", "France", "Italy",
    "Spain", "Portugal", "Switzerland",
]

ADVANCED_ECONOMIES = ADVANCED_EUROPE + [
    "United States", "Canada", "Australia", "Japan", "South Korea", "New Zealand",
]

IMF_ADVANCED_ECONOMIES = [
    "Australia", "Austria", "Belgium", "Canada", "Cyprus", "Denmark", "Finland",
    "France", "Germany", "Greece", "Iceland", "Ireland", "Israel", "Italy",
    "Japan", "Korea", "Luxembourg", "Malta", "the Netherlands", "New Zealand",
    "Norway", "Portugal", "Singapore", "Spain", "Sweden", "Switzerland",
    "United Kingdom", "United States",
]

IMF_EMDES = [
    "Algeria", "Angola", "Argentina", "Bahrain", "Bangladesh", "Barbados",
    "Belarus", "Belize", "Bhutan", "Bolivia", "Botswana", "Brazil",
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
    "Sudan", "Suriname", "Syria", "São Tomé and Príncipe",
    "Tanzania", "Thailand", "Togo", "Tonga", "Trinidad and Tobago", "Uganda",
    "United Arab Emirates", "Uruguay", "Venezuela", "Vietnam", "Yemen", "Zambia",
    "Zimbabwe",
]

IMF_EMMIES = [
    "Brunei Darussalam", "China", "Fiji", "India", "Indonesia", "Malaysia",
    "Maldives", "Marshall Islands", "Micronesia", "Nauru", "Palau", "Philippines",
    "Samoa", "Sri Lanka", "Thailand", "Tonga", "Tuvalu", "Vanuatu", "Vietnam",
    "Belarus", "Russia", "Antigua and Barbuda", "Argentina", "Aruba",
    "The Bahamas", "Barbados", "Belize", "Bolivia", "Brazil", "Chile", "Colombia",
    "Costa Rica", "Dominica", "Dominican Republic", "Ecuador", "El Salvador",
    "Grenada", "Guatemala", "Guyana", "Jamaica", "Mexico", "Panama", "Paraguay",
    "Peru", "St. Kitts and Nevis", "St. Lucia", "St. Vincent and the Grenadines",
    "Suriname", "Trinidad and Tobago", "Uruguay", "Venezuela", "Algeria",
    "Bahrain", "Iran", "Kuwait", "Libya", "Oman", "Pakistan", "Qatar",
    "Saudi Arabia", "United Arab Emirates", "Angola", "Botswana", "Cabo Verde",
    "Equatorial Guinea", "Eswatini", "Gabon", "Mauritius", "Namibia",
    "Seychelles", "South Africa",
]

IMF_LIDCS = [
    "Bangladesh", "Bhutan", "Cambodia", "Kiribati", "Lao P.D.R.", "Myanmar",
    "Nepal", "Papua New Guinea", "Solomon Islands", "Timor-Leste", "Haiti",
    "Honduras", "Nicaragua", "Afghanistan", "Djibouti", "Mauritania", "Somalia",
    "Sudan", "Yemen", "Burkina Faso", "Burundi", "Cameroon",
    "Central African Republic", "Chad", "Comoros",
    "Democratic Republic of the Congo", "Republic of Congo", "Eritrea",
    "Ethiopia", "The Gambia", "Guinea", "Guinea-Bissau", "Lesotho", "Liberia",
    "Madagascar", "Malawi", "Mali", "Mozambique", "Niger", "Rwanda",
    "São Tomé and Príncipe", "Sierra Leone", "South Sudan",
    "Tanzania", "Togo", "Uganda", "Zambia", "Zimbabwe",
]

# Name-keyed comparator groups (resolved to ISO3 lazily). "EBRD Emerging Europe" is
# ISO3-defined (Western Balkans + MDA + UKR + TUR) and injected directly.
COMPARATOR_NAMES = {
    "Advanced Europe": ADVANCED_EUROPE,
    "Advanced Economies": ADVANCED_ECONOMIES,
    "IMF Advanced Economies": IMF_ADVANCED_ECONOMIES,
    "IMF EMDEs": IMF_EMDES,
    "IMF EMMIEs": IMF_EMMIES,
    "IMF LIDCs": IMF_LIDCS,
}

# Accepted comparator names, in display order.
COMPARATOR_ORDER = [
    "Advanced Europe", "Advanced Economies", "IMF Advanced Economies",
    "IMF EMDEs", "IMF EMMIEs", "IMF LIDCs", "EBRD Emerging Europe",
]

# Always omitted from comparator groups (MNC profit-shifting distorts its macro data).
COMPARATOR_EXCLUDE = {"IRL"}

# Only these advanced buckets are valid for the combined column.
ADVANCED_GROUPS = ["Advanced Europe", "Advanced Economies", "IMF Advanced Economies"]

# ----- Kosovo + name resolution overrides ------------------------------------
# country_converter returns XKX (or nothing) for these; EBRDo fills them. Consulted
# before country_converter on every name path (reference lists and input).

NAME_OVERRIDES = {
    "Kosovo": "KOS", "Micronesia": "FSM",
    "West Bank and Gaza": "PSE", "Taipei China": "TWN",
}

# Kosovo code/name aliases -> canonical "KOS". UVK is an IMF code for Kosovo (the IMF's
# country list carries both UVK and KOS); KSV labels Kosovo in World Bank microdata from
# 2013, 2016 and 2019.
KOSOVO_ALIASES = {
    "KOS": "KOS", "XK": "KOS", "XKX": "KOS", "XKK": "KOS", "RKS": "KOS",
    "KV": "KOS", "UVK": "KOS", "KSV": "KOS", "Kosovo": "KOS",
    "Republic of Kosovo": "KOS", "Kosova": "KOS", "Kosovo*": "KOS",
}

# Codes in use for other Countries of Operation that are not current ISO codes: WBG is
# the IMF's code for West Bank and Gaza, and ROM was Romania's ISO alpha-3 code until
# 1 February 2002.
CODE_ALIASES = {"WBG": "PSE", "ROM": "ROU"}

# ISO3 codes the harmonization engine returns that differ from EBRDo's canonical key.
# country_converter knows Kosovo as XKX, so every spelling its name matcher recognises
# as Kosovo ("Kosovo (under UNSCR 1244)", "Kosovo, Rep.") must be mapped to "KOS";
# left as XKX it is not a Country of Operation.
ENGINE_ISO3_TO_CANONICAL = {"XKX": "KOS"}

# ----- Lazily-resolved comparator sets ---------------------------------------

_COMPARATOR_SETS_CACHE: "dict[str, set[str]] | None" = None


def build_comparator_sets():
    """Build the comparator ISO3 sets from the name lists (loud on failure)."""
    # Imported lazily to avoid a circular import at module load time.
    from .resolve import resolve_name_vec

    failures = []
    sets: "dict[str, set[str]]" = {}
    for group, names in COMPARATOR_NAMES.items():
        iso3 = resolve_name_vec(names)
        bad = [nm for nm, code in zip(names, iso3) if code is None]
        if bad:
            failures.extend(f'{group} => "{nm}"' for nm in bad)
        sets[group] = {code for code in iso3 if code is not None} - COMPARATOR_EXCLUDE
    if failures:
        raise ValueError(
            "EBRDo comparator names failed to resolve to ISO3:\n  "
            + "\n  ".join(failures)
        )
    sets["EBRD Emerging Europe"] = set(EMERGING_EUROPE) - COMPARATOR_EXCLUDE
    return sets


def comparator_sets():
    """Memoized accessor for the comparator ISO3 sets."""
    global _COMPARATOR_SETS_CACHE
    if _COMPARATOR_SETS_CACHE is None:
        _COMPARATOR_SETS_CACHE = build_comparator_sets()
    return _COMPARATOR_SETS_CACHE


def validate_reference_data():
    """Static-consistency guard for the reference tables (re-checked in tests)."""
    assert set(REGION_MAP) == set(COO_ISO3), "region keys must equal the COO set"
    assert set(TRANSITION_MAP) == set(COO_ISO3), "transition keys must equal the COO set"
    assert all(c in EBRD_NAME_MAP for c in COO_ISO3), "every COO must have an EBRD name"
    assert all(c in COO_ISO3 for c in EBRD_EU), "EBRD-EU must be a subset of COOs"
    assert all(c in COO_ISO3 for c in EMERGING_EUROPE), \
        "EBRD Emerging Europe must be a subset of COOs"
    return True
