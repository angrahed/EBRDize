# Generate ebrdo_xwalk.dta, the bundled reference crosswalk for the Stata `ebrdo`
# command. Reuses the installed R `EBRDo` package so the Stata data stays in sync with
# the Julia and R ports. Run with: Rscript data-raw/build_xwalk.R
#
# To build from the R port's source tree instead of the installed package (so the
# crosswalk reflects edits not yet installed), run from the stata/ folder:
#   Rscript -e 'pkgload::load_all("../r"); source("data-raw/build_xwalk.R")'
#
# Output: one row per normalized lookup key -> ISO3 + the per-country classification.

suppressMessages({
  library(EBRDo)
  library(countrycode)
  library(dplyr)
})

# The Stata package directory is the parent of this script's data-raw/ folder.
.args <- commandArgs(trailingOnly = FALSE)
.script <- sub("^--file=", "", .args[grep("^--file=", .args)])
pkg_dir <- if (length(.script)) {
  normalizePath(file.path(dirname(.script), ".."))
} else {
  getwd()
}
out_keys <- file.path(pkg_dir, "ebrdo_keys.dta")   # normalized key -> ISO3
out_class <- file.path(pkg_dir, "ebrdo_class.dta")  # ISO3 -> classification

`%notin%` <- function(x, t) !(x %in% t)
blank_na <- function(x) ifelse(is.na(x), "", x)

# ---- universe of ISO3 codes -------------------------------------------------
cl <- codelist |>
  filter(!is.na(iso3c)) |>
  transmute(iso3 = iso3c, iso2 = iso2c, iso3n = iso3n, name_en = country.name.en)
universe <- union(cl$iso3, "KOS")

# ---- per-ISO3 classification (one row per country) --------------------------
sets <- EBRDo:::comparator_sets()
inset <- function(iso3, s) as.integer(iso3 %in% s)

cls <- tibble(iso3 = universe) |>
  mutate(
    xw_coo       = inset(iso3, EBRDo:::coo_iso3),
    xw_name      = EBRDo::ebrd_name(iso3, origin = "iso3c", warn = FALSE),
    xw_region    = unname(EBRDo:::region_map[iso3]),
    xw_trans     = unname(EBRDo:::transition_map[iso3]),
    xw_adv_eur   = inset(iso3, sets[["Advanced Europe"]]),
    xw_adv_econ  = inset(iso3, sets[["Advanced Economies"]]),
    xw_imf_ae    = inset(iso3, sets[["IMF Advanced Economies"]]),
    xw_imf_emde  = inset(iso3, sets[["IMF EMDEs"]]),
    xw_imf_emmie = inset(iso3, sets[["IMF EMMIEs"]]),
    xw_imf_lidc  = inset(iso3, sets[["IMF LIDCs"]]),
    xw_ebrd_eu   = inset(iso3, EBRDo:::ebrd_eu),
    xw_emerg_eur = inset(iso3, sets[["EBRD Emerging Europe"]]),
    xw_region    = blank_na(xw_region),
    xw_trans     = blank_na(xw_trans)
  )

# ---- lookup keys -> ISO3, with a source priority ----------------------------
mk <- function(key, iso3, prio) {
  tibble(key = as.character(key), iso3 = as.character(iso3), prio = prio)
}
# English names that have no ISO3 in countrycode but a canonical key in EBRDo (Kosovo),
# so their alternate spellings become keys too.
no_iso3 <- tibble(
  iso3 = unname(EBRDo:::english_name_iso3), name_en = names(EBRDo:::english_name_iso3)
)
alt <- countryname_dict |>
  inner_join(bind_rows(cl |> select(iso3, name_en), no_iso3),
             by = c("country.name.en" = "name_en"))

# Additional official / multilingual name columns from the codelist, stacked as keys
# (priority 6, below ISO codes and canonical names) so e.g. "Republic of Korea",
# "Russian Federation", "Lao People's Democratic Republic" resolve.
name_cols <- intersect(
  c("iso.name.en", "un.name.en", "cow.name", "p4.name", "vdem.name",
    "country.name.de", "country.name.fr", "country.name.it"),
  names(codelist)
)
row_iso3 <- ifelse(
  is.na(codelist$iso3c),
  unname(EBRDo:::english_name_iso3[codelist$country.name.en]),
  codelist$iso3c
)
extra_keys <- bind_rows(lapply(name_cols, function(nm) {
  mk(codelist[[nm]], row_iso3, 6L)
}))
extra_keys <- extra_keys[!is.na(extra_keys$iso3) & !is.na(extra_keys$key), ]

# Curated common short/colloquial aliases that countrycode resolves via its regex
# matcher but that may be absent from the exact-match dictionary (so the Stata port
# matches the R/Julia ports on these everyday inputs).
extra_aliases <- c(
  "Palestine" = "PSE", "Gaza" = "PSE", "West Bank" = "PSE",
  "Ivory Coast" = "CIV", "Cape Verde" = "CPV", "Swaziland" = "SWZ",
  "Burma" = "MMR", "Laos" = "LAO", "Brunei" = "BRN", "Russia" = "RUS",
  "South Korea" = "KOR", "North Korea" = "PRK", "Vietnam" = "VNM",
  "Syria" = "SYR", "Iran" = "IRN", "Macedonia" = "MKD",
  "Czech Republic" = "CZE", "UK" = "GBR", "USA" = "USA", "UAE" = "ARE",
  # Kosovo spellings that the R/Julia/Python name matchers recognise by pattern. Stata
  # matches exact keys, so the common long forms are listed.
  "Kosovo (under UNSCR 1244)" = "KOS", "Kosovo under UNSCR 1244" = "KOS",
  "Kosovo (under UNSCR 1244/99)" = "KOS", "Kosovo under UNSCR 1244/99" = "KOS",
  "Kosovo (UNSCR 1244)" = "KOS", "Kosovo (UNSCR 1244/99)" = "KOS",
  "Kosovo, Republic of" = "KOS", "Kosovo, Rep." = "KOS", "Kosovo, Rep. of" = "KOS",
  "Rep. of Kosovo" = "KOS", "Kosovo (Republic of)" = "KOS"
)
extra_keys <- bind_rows(
  extra_keys, mk(names(extra_aliases), unname(extra_aliases), 4L)
)

keys <- bind_rows(
  mk(cl$iso3, cl$iso3, 1L),                                  # ISO3
  mk(cl$iso2, cl$iso3, 2L),                                  # ISO2
  mk(cl$iso3n, cl$iso3, 3L),                                 # ISO numeric
  with(cl[!is.na(cl$iso3n), ],                               # ... zero-padded ("008")
       mk(sprintf("%03d", as.integer(iso3n)), iso3, 3L)),
  mk(cl$name_en, cl$iso3, 4L),                               # canonical English name
  mk(cls$xw_name, cls$iso3, 5L),                             # EBRD-spelled name
  mk(alt$country.name.alt, alt$iso3, 6L),                    # 24.7k alternates
  mk(names(EBRDo:::kosovo_aliases), unname(EBRDo:::kosovo_aliases), 2L),
  mk(names(EBRDo:::code_aliases), unname(EBRDo:::code_aliases), 2L),
  mk(names(EBRDo:::name_overrides), unname(EBRDo:::name_overrides), 4L),
  # broaden matching: additional official/English name columns from the codelist
  extra_keys
)

# Normalize (lowercase + trim) and add an ASCII-folded variant so accented and
# unaccented spellings both resolve.
keys <- keys |>
  filter(!is.na(key), key != "") |>
  mutate(key = tolower(trimws(key)))
folded <- keys |>
  mutate(key = tolower(stringi::stri_trans_general(key, "Latin-ASCII")))
all_keys <- bind_rows(keys, folded) |>
  filter(key != "") |>
  distinct(key, iso3, prio)

# Dedupe: each key resolves to the highest-priority source; drop keys that remain
# ambiguous at that priority.
resolved <- all_keys |>
  group_by(key) |>
  summarise(
    iso3 = {
      m <- min(prio)
      u <- unique(iso3[prio == m])
      if (length(u) == 1L) u else NA_character_
    },
    .groups = "drop"
  )
n_ambiguous <- sum(is.na(resolved$iso3))
resolved <- filter(resolved, !is.na(iso3))

# ---- write two slim files ---------------------------------------------------
# Keys file: normalized key -> ISO3 (the bulk; ~29k rows, 2 columns).
keys_out <- resolved |>
  transmute(ebrdo_key = key, xw_iso3 = iso3) |>
  arrange(ebrdo_key)
stopifnot(!anyDuplicated(keys_out$ebrdo_key))

# Class file: ISO3 -> classification (one row per country).
class_out <- cls |>
  transmute(
    xw_iso3 = iso3, xw_coo, xw_name = blank_na(xw_name), xw_region, xw_trans,
    xw_adv_eur, xw_adv_econ, xw_imf_ae, xw_imf_emde, xw_imf_emmie, xw_imf_lidc,
    xw_ebrd_eu, xw_emerg_eur
  ) |>
  arrange(xw_iso3)

haven::write_dta(keys_out, out_keys, version = 14)
haven::write_dta(class_out, out_class, version = 14)

cat(sprintf(
  "Wrote:\n  %s (%d keys)\n  %s (%d countries)\n  ambiguous keys dropped: %d\n  COOs: %d\n",
  out_keys, nrow(keys_out), out_class, nrow(class_out), n_ambiguous, sum(cls$xw_coo)
))
