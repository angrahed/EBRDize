# Input -> canonical ISO3 resolution. Every classifier funnels its country vector
# through `ebrd_to_iso3()`, so membership tests are independent of whether the input is
# ISO2, ISO3, ISO-numeric, or a country name. Resolution runs once per unique value.
#
# Each unique value is resolved INDEPENDENTLY in priority order (overrides -> ISO3 ->
# ISO2 -> ISO-numeric -> name); the first hit wins. Nothing is inferred from a value's
# neighbours, so mixed-scheme columns, case/accent variants, and the EBRD-specific
# spellings all resolve, and a value never crashes (it just becomes NA).

# Used by `auto_detect_country()` in utils.R to pick the country *column*.
guess_min_similarity <- 50

#' Map a guess_field() result to one of our origin schemes (for column auto-detection).
#' @noRd
pick_origin <- function(g) {
  if (is.null(g) || !is.data.frame(g) || nrow(g) == 0) {
    return(NULL)
  }
  g <- g[g$percent_of_unique_matched >= guess_min_similarity, , drop = FALSE]
  if (nrow(g) == 0) {
    return(NULL)
  }
  fields <- as.character(g$code)
  if ("iso3c" %in% fields) {
    return("iso3c")
  }
  if ("iso2c" %in% fields) {
    return("iso2c")
  }
  if (any(grepl("name", fields, fixed = TRUE))) {
    return("country.name")
  }
  fields[[1]]
}

# Case-insensitive override lookup (Kosovo aliases + name fixes + code aliases), keyed
# by lowercase.
override_lookup <- function() {
  m <- c(kosovo_aliases, name_overrides, code_aliases)
  m <- m[!duplicated(tolower(names(m)))]
  stats::setNames(unname(m), tolower(names(m)))
}

# Resolve a character vector under a single scheme; NA where unresolved.
resolve_scheme <- function(v, scheme) {
  if (scheme %in% c("iso3c", "iso2c")) {
    countrycode::countrycode(toupper(v), scheme, "iso3c", warn = FALSE)
  } else if (scheme == "iso3n") {
    # ISO-numeric codes have three digits, so an all-digit string outside 0..999 (a long
    # id) is not one: it stays NA, with no integer-overflow warning.
    out <- rep(NA_character_, length(v))
    num <- grepl("^[0-9]+$", v)
    num[num] <- as.numeric(v[num]) <= 999
    if (any(num)) {
      out[num] <- countrycode::countrycode(
        as.integer(v[num]), "iso3n", "iso3c", warn = FALSE
      )
    }
    out
  } else {
    # country.name / country.name.en -- countrycode's regex matcher (case/accent tolerant)
    out <- countrycode::countrycode(v, "country.name", "iso3c", warn = FALSE)
    # Kosovo has a standard name but no ISO3 in countrycode, so every spelling the
    # matcher recognises as Kosovo is mapped to its canonical key.
    miss <- is.na(out) & !is.na(v)
    if (any(miss)) {
      english <- countrycode::countrycode(
        v[miss], "country.name", "country.name.en", warn = FALSE
      )
      out[miss] <- unname(english_name_iso3[english])
    }
    out
  }
}

#' Resolve unique values to ISO3 by the per-value cascade.
#'
#' `origin` (optional) restricts the cascade to a single scheme; overrides are always
#' applied first. NA where unresolved.
#' @noRd
resolve_cascade <- function(uniques, origin = NULL) {
  norm <- trimws(as.character(uniques))
  out <- rep(NA_character_, length(norm))

  ov <- override_lookup()
  key <- tolower(norm)
  hit <- key %in% names(ov)
  out[hit] <- unname(ov[key[hit]])

  schemes <- if (is.null(origin)) {
    c("iso3c", "iso2c", "iso3n", "country.name")
  } else {
    origin
  }
  for (scheme in schemes) {
    idx <- which(is.na(out))
    if (!length(idx)) {
      break
    }
    out[idx] <- resolve_scheme(norm[idx], scheme)
  }
  out
}

#' Resolve a vector of country names to ISO3 (override-aware), NA if unresolved.
#' @noRd
resolve_name_vec <- function(x) {
  resolve_cascade(x, "country.name")
}

#' Resolve a country vector to canonical ISO3 (Kosovo -> "KOS").
#'
#' Operates on the unique non-missing values and scatters the result back. `NA` inputs
#' and unresolved values both become `NA`.
#' @noRd
ebrd_to_iso3 <- function(x, origin = NULL, warn = TRUE) {
  x <- as.character(x)
  out <- rep(NA_character_, length(x))
  ok <- !is.na(x)
  uniques <- unique(x[ok])
  if (!length(uniques)) {
    return(out)
  }
  resolved <- resolve_cascade(uniques, origin)
  if (warn) {
    bad <- uniques[is.na(resolved)]
    if (length(bad)) {
      cli::cli_warn(
        "EBRDo: could not resolve {length(bad)} value{?s} to a country: {.val {bad}}."
      )
    }
  }
  map <- stats::setNames(resolved, uniques)
  out[ok] <- unname(map[x[ok]])
  out
}
