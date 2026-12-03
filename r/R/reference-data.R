# Reference data for the EBRD classification, ported verbatim from the Julia package
# EBRDo.jl (src/reference_data.jl). Country-of-Operation membership and the
# EBRD/Transition groupings are keyed by ISO3; comparator groups are authored as
# country-name lists (auditable against the IMF/EBRD source documents) and resolved to
# ISO3 once, lazily, via the countrycode package.
#
# Kosovo has no ISO3 in countrycode, so EBRDo adopts "KOS" as its canonical key and
# accepts every common Kosovo code/name as input.

# ----- EBRD Countries of Operation (ISO3) ------------------------------------

coo_iso3 <- c(
  "KAZ", "KGZ", "MNG", "TJK", "TKM", "UZB",                       # Central Asia
  "HRV", "EST", "HUN", "LVA", "LTU", "POL", "SVK", "SVN",         # CEB
  "ARM", "AZE", "GEO", "MDA", "UKR",                             # EEC
  "ALB", "BIH", "BGR", "KOS", "MNE", "MKD", "ROU", "SRB",         # South-eastern Europe
  "EGY", "JOR", "LBN", "MAR", "TUN", "PSE", "IRQ",               # SEMED
  "TUR",                                                          # Turkiye
  "NGA", "BEN", "CIV", "KEN", "SEN", "GHA"                        # SSA
)

# ----- EBRD-spelled names (ISO3 -> name) -------------------------------------
# COO spellings come straight from the spec's COO table. Czechia's spelling is retained
# after its March 2026 exit from EBRD operations, alongside the three other non-COO
# spellings the spec calls out. Everything else falls through to countrycode's
# country.name.en.

ebrd_name_map <- c(
  KAZ = "Kazakhstan", KGZ = "Kyrgyz Republic", MNG = "Mongolia",
  TJK = "Tajikistan", TKM = "Turkmenistan", UZB = "Uzbekistan",
  HRV = "Croatia", CZE = "Czechia", EST = "Estonia", HUN = "Hungary",
  LVA = "Latvia", LTU = "Lithuania", POL = "Poland", SVK = "Slovakia",
  SVN = "Slovenia", ARM = "Armenia", AZE = "Azerbaijan", GEO = "Georgia",
  MDA = "Moldova", UKR = "Ukraine", ALB = "Albania",
  BIH = "Bosnia and Herzegovina", BGR = "Bulgaria", KOS = "Kosovo",
  MNE = "Montenegro", MKD = "North Macedonia", ROU = "Romania", SRB = "Serbia",
  EGY = "Egypt", JOR = "Jordan", LBN = "Lebanon", MAR = "Morocco",
  TUN = "Tunisia", PSE = "West Bank and Gaza", TUR = "T\u00fcrkiye",
  NGA = "Nigeria", BEN = "Benin", CIV = "C\u00f4te d'Ivoire", KEN = "Kenya",
  SEN = "Senegal", IRQ = "Iraq", GHA = "Ghana",
  # non-COO special spellings
  TWN = "Taipei China", HKG = "Hong Kong SAR", MAC = "Macao SAR"
)

# ----- EBRD region groups ----------------------------------------------------

ceb <- c("HRV", "EST", "HUN", "LVA", "LTU", "POL", "SVK", "SVN")
central_asia <- c("KAZ", "KGZ", "MNG", "TJK", "TKM", "UZB")
eec <- c("ARM", "AZE", "GEO", "MDA", "UKR")
see <- c("ALB", "BIH", "BGR", "KOS", "MNE", "MKD", "ROU", "SRB")
semed <- c("EGY", "JOR", "IRQ", "LBN", "MAR", "TUN", "PSE")
ssa <- c("BEN", "CIV", "GHA", "KEN", "NGA", "SEN")

.named <- function(codes, label) stats::setNames(rep(label, length(codes)), codes)

region_map <- c(
  .named(ceb, "Central Europe and the Baltic states"),
  .named(central_asia, "Central Asia"),
  .named(eec, "Eastern Europe and the Caucasus"),
  .named(see, "South-eastern Europe"),
  .named(semed, "Southern and Eastern Mediterranean"),
  .named("TUR", "T\u00fcrkiye"),
  .named(ssa, "Sub-Saharan Africa")
)

# ----- Transition Report groups ----------------------------------------------

ebrd_eu_list <- c("BGR", "HRV", "EST", "HUN", "LVA", "LTU", "POL",
                  "ROU", "SVK", "SVN")
western_balkans <- c("ALB", "BIH", "KOS", "MNE", "MKD", "SRB")

transition_map <- c(
  .named(ebrd_eu_list, "EBRD-EU"),
  .named(central_asia, "Central Asia"),
  .named(eec, "Eastern Europe and the Caucasus"),
  .named(western_balkans, "Western Balkans"),
  .named(semed, "Southern and Eastern Mediterranean"),
  .named("TUR", "T\u00fcrkiye"),
  .named(ssa, "Sub-Saharan Africa")
)

# Region-label abbreviations (full -> short), applied when `abbreviate = TRUE`.
abbrev_map <- c(
  "Central Europe and the Baltic states" = "CEB",
  "Eastern Europe and the Caucasus" = "EEC",
  "Southern and Eastern Mediterranean" = "SEMED",
  "Sub-Saharan Africa" = "SSA"
)

# ----- Combined-column building blocks (ISO3) --------------------------------

ebrd_eu <- ebrd_eu_list
emerging_europe <- c(western_balkans, "MDA", "UKR", "TUR")

# ----- Comparator groups (authored as names; resolved to ISO3 lazily) --------

advanced_europe <- c(
  "Austria", "Denmark", "Norway", "Finland", "Iceland", "Sweden", "Germany",
  "Netherlands", "Belgium", "Luxembourg", "United Kingdom", "France", "Italy",
  "Spain", "Portugal", "Switzerland"
)

advanced_economies <- c(
  advanced_europe,
  "United States", "Canada", "Australia", "Japan", "South Korea", "New Zealand"
)

imf_advanced_economies <- c(
  "Australia", "Austria", "Belgium", "Canada", "Cyprus", "Denmark", "Finland",
  "France", "Germany", "Greece", "Iceland", "Ireland", "Israel", "Italy",
  "Japan", "Korea", "Luxembourg", "Malta", "the Netherlands", "New Zealand",
  "Norway", "Portugal", "Singapore", "Spain", "Sweden", "Switzerland",
  "United Kingdom", "United States"
)

imf_emdes <- c(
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
  "Sudan", "Suriname", "Syria", "S\u00e3o Tom\u00e9 and Pr\u00edncipe",
  "Tanzania", "Thailand", "Togo", "Tonga", "Trinidad and Tobago", "Uganda",
  "United Arab Emirates", "Uruguay", "Venezuela", "Vietnam", "Yemen", "Zambia",
  "Zimbabwe"
)

imf_emmies <- c(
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
  "Seychelles", "South Africa"
)

imf_lidcs <- c(
  "Bangladesh", "Bhutan", "Cambodia", "Kiribati", "Lao P.D.R.", "Myanmar",
  "Nepal", "Papua New Guinea", "Solomon Islands", "Timor-Leste", "Haiti",
  "Honduras", "Nicaragua", "Afghanistan", "Djibouti", "Mauritania", "Somalia",
  "Sudan", "Yemen", "Burkina Faso", "Burundi", "Cameroon",
  "Central African Republic", "Chad", "Comoros",
  "Democratic Republic of the Congo", "Republic of Congo", "Eritrea",
  "Ethiopia", "The Gambia", "Guinea", "Guinea-Bissau", "Lesotho", "Liberia",
  "Madagascar", "Malawi", "Mali", "Mozambique", "Niger", "Rwanda",
  "S\u00e3o Tom\u00e9 and Pr\u00edncipe", "Sierra Leone", "South Sudan",
  "Tanzania", "Togo", "Uganda", "Zambia", "Zimbabwe"
)

# Name-keyed comparator groups (resolved to ISO3 lazily). "EBRD Emerging Europe" is
# ISO3-defined (Western Balkans + MDA + UKR + TUR) and injected directly.
comparator_names <- list(
  "Advanced Europe" = advanced_europe,
  "Advanced Economies" = advanced_economies,
  "IMF Advanced Economies" = imf_advanced_economies,
  "IMF EMDEs" = imf_emdes,
  "IMF EMMIEs" = imf_emmies,
  "IMF LIDCs" = imf_lidcs
)

# Accepted comparator names, in display order.
comparator_order <- c(
  "Advanced Europe", "Advanced Economies", "IMF Advanced Economies",
  "IMF EMDEs", "IMF EMMIEs", "IMF LIDCs", "EBRD Emerging Europe"
)

# Always omitted from comparator groups (MNC profit-shifting distorts its macro data).
comparator_exclude <- "IRL"

# Only these advanced buckets are valid for the combined column.
advanced_groups <- c("Advanced Europe", "Advanced Economies", "IMF Advanced Economies")

# ----- Kosovo + name resolution overrides ------------------------------------
# countrycode returns NA for these; EBRDo fills them. Consulted before countrycode
# on every name path (reference lists and input).

name_overrides <- c(
  "Kosovo" = "KOS", "Micronesia" = "FSM",
  "West Bank and Gaza" = "PSE", "Taipei China" = "TWN"
)

# Kosovo code/name aliases -> canonical "KOS". UVK is an IMF code for Kosovo (the IMF's
# country list carries both UVK and KOS); KSV labels Kosovo in World Bank microdata from
# 2013, 2016 and 2019.
kosovo_aliases <- c(
  "KOS" = "KOS", "XK" = "KOS", "XKX" = "KOS", "XKK" = "KOS", "RKS" = "KOS",
  "KV" = "KOS", "UVK" = "KOS", "KSV" = "KOS", "Kosovo" = "KOS",
  "Republic of Kosovo" = "KOS", "Kosova" = "KOS", "Kosovo*" = "KOS"
)

# Codes in use for other Countries of Operation that are not current ISO codes: WBG is
# the IMF's code for West Bank and Gaza, and ROM was Romania's ISO alpha-3 code until
# 1 February 2002.
code_aliases <- c("WBG" = "PSE", "ROM" = "ROU")

# Standard English names (as countrycode spells them) that have no ISO3 there -> the
# canonical key. This is what lets every Kosovo spelling countrycode recognises resolve
# ("Kosovo (under UNSCR 1244)", "Kosovo, Rep."), not only the exact aliases above.
english_name_iso3 <- c("Kosovo" = "KOS")

# ----- Lazily-resolved comparator sets ---------------------------------------

.ebrd_cache <- new.env(parent = emptyenv())

#' Build the comparator ISO3 sets from the name lists (loud on failure).
#' @noRd
build_comparator_sets <- function() {
  failures <- character()
  sets <- list()
  for (group in names(comparator_names)) {
    iso3 <- resolve_name_vec(comparator_names[[group]])
    bad <- comparator_names[[group]][is.na(iso3)]
    if (length(bad)) {
      failures <- c(failures, paste0(group, " => \"", bad, "\""))
    }
    sets[[group]] <- setdiff(unique(iso3[!is.na(iso3)]), comparator_exclude)
  }
  if (length(failures)) {
    cli::cli_abort(c(
      "EBRDo comparator names failed to resolve to ISO3:",
      stats::setNames(failures, rep("x", length(failures)))
    ))
  }
  sets[["EBRD Emerging Europe"]] <- setdiff(emerging_europe, comparator_exclude)
  sets
}

#' Memoized accessor for the comparator ISO3 sets.
#' @noRd
comparator_sets <- function() {
  if (is.null(.ebrd_cache$sets)) {
    .ebrd_cache$sets <- build_comparator_sets()
  }
  .ebrd_cache$sets
}

#' Static-consistency guard for the reference tables (re-checked in tests).
#' @noRd
validate_reference_data <- function() {
  stopifnot(
    "region keys must equal the COO set" =
      setequal(names(region_map), coo_iso3),
    "transition keys must equal the COO set" =
      setequal(names(transition_map), coo_iso3),
    "every COO must have an EBRD name" = all(coo_iso3 %in% names(ebrd_name_map)),
    "EBRD-EU must be a subset of COOs" = all(ebrd_eu %in% coo_iso3),
    "EBRD Emerging Europe must be a subset of COOs" =
      all(emerging_europe %in% coo_iso3)
  )
  invisible(TRUE)
}
