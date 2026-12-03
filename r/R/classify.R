# EBRD classifications over a canonical ISO3. Each exported helper accepts a vector of
# country identifiers (ISO2 / ISO3 / name) and returns a vector, sharing the per-ISO3
# logic with the `ebrdo()` umbrella through the `*_from_iso3()` builders.

# ----- internal per-ISO3 column builders -------------------------------------

coo_from_iso3 <- function(iso3) {
  out <- ifelse(iso3 %in% coo_iso3, 1L, 0L)
  out[is.na(iso3)] <- NA_integer_
  out
}

name_from_iso3 <- function(iso3) {
  out <- unname(ebrd_name_map[iso3])
  miss <- is.na(out) & !is.na(iso3)
  if (any(miss)) {
    out[miss] <- countrycode::countrycode(
      iso3[miss], "iso3c", "country.name.en", warn = FALSE
    )
  }
  out
}

display_name <- function(code) {
  nm <- name_from_iso3(code)
  ifelse(is.na(nm), code, nm)
}

abbreviate_labels <- function(out) {
  ab <- unname(abbrev_map[out])
  ifelse(is.na(ab), out, ab)
}

group_from_iso3 <- function(iso3, group_map, plan, abbreviate) {
  out <- unname(group_map[iso3])
  comp <- !is.na(iso3) & is.na(out)
  if (any(comp) && length(plan)) {
    out[comp] <- unname(plan[iso3[comp]])
  }
  if (abbreviate) {
    out <- abbreviate_labels(out)
  }
  out
}

combined_from_iso3 <- function(iso3, advanced) {
  check_advanced(advanced)
  sets <- comparator_sets()
  out <- rep(NA_character_, length(iso3))
  assign_if <- function(out, codes, label) {
    hit <- is.na(out) & !is.na(iso3) & iso3 %in% codes
    out[hit] <- label
    out
  }
  out <- assign_if(out, ebrd_eu, "EBRD-EU")
  out <- assign_if(out, emerging_europe, "EBRD Emerging Europe")
  out <- assign_if(out, sets[[advanced]], advanced)
  out <- assign_if(out, sets[["IMF EMMIEs"]], "IMF EMMIEs")
  out <- assign_if(out, sets[["IMF LIDCs"]], "IMF LIDCs")
  out
}

check_advanced <- function(advanced) {
  if (length(advanced) != 1 || !advanced %in% advanced_groups) {
    cli::cli_abort("{.arg advanced} must be one of {.val {advanced_groups}}; got {.val {advanced}}.")
  }
}

# ----- comparator selection -> conflict-checked plan -------------------------

#' Compile a comparator selection into an `iso3 -> group` named vector.
#'
#' A country may fall in at most one selected group; overlapping selections (e.g.
#' Advanced Europe is a subset of Advanced Economies, IMF EMDEs is the union of IMF
#' EMMIEs and IMF LIDCs) raise an error naming the offending countries.
#' @noRd
comparator_plan <- function(selected) {
  sets <- comparator_sets()
  unknown <- setdiff(selected, names(sets))
  if (length(unknown)) {
    cli::cli_abort(c(
      "Unknown comparator group{?s}: {.val {unknown}}.",
      "i" = "Available: {.val {ebrd_comparator_groups()}}."
    ))
  }
  membership <- list()
  for (g in selected) {
    for (code in sets[[g]]) {
      membership[[code]] <- c(membership[[code]], g)
    }
  }
  conflicts <- Filter(function(v) length(v) > 1L, membership)
  if (length(conflicts)) {
    detail <- vapply(names(conflicts), function(code) {
      paste0(display_name(code), " (", code, "): ",
             paste(conflicts[[code]], collapse = " & "))
    }, character(1))
    cli::cli_abort(c(
      "Comparator groups overlap; each country may fall in at most one selected group.",
      stats::setNames(detail, rep("x", length(detail)))
    ))
  }
  if (!length(membership)) {
    return(stats::setNames(character(0), character(0)))
  }
  vapply(membership, function(v) v[[1]], character(1))
}

# ----- exported vector helpers -----------------------------------------------

#' EBRD Countries of Operation
#'
#' Return the current EBRD Countries of Operation as EBRD-spelled country names,
#' in the package's canonical reference order.
#'
#' @return An unnamed character vector of country names.
#' @export
#' @examples
#' ebrd_coos()
ebrd_coos <- function() {
  unname(ebrd_name_map[coo_iso3])
}

#' Accepted comparator group names
#'
#' @return A character vector of the comparator group names accepted by the
#'   `comparators` and `advanced` arguments, in display order.
#' @export
#' @examples
#' ebrd_comparator_groups()
ebrd_comparator_groups <- function() {
  comparator_order
}

#' EBRD country classifiers
#'
#' Vectorised helpers that classify a vector of country identifiers (ISO2, ISO3, or
#' country name) in the EBRD style. They share resolution and reference data with
#' [ebrdo()] and are convenient inside `dplyr::mutate()` or `data.table` `:=`.
#'
#' @param x A vector of country identifiers (ISO2, ISO3, or country names).
#' @param origin Optional coding scheme of `x` (`"iso3c"`, `"iso2c"`, or
#'   `"country.name"`). `NULL` (default) guesses it.
#' @param comparators Character vector of comparator groups to place non-COO countries
#'   into (default `"Advanced Europe"`). See [ebrd_comparator_groups()]. Overlapping
#'   selections raise an error.
#' @param advanced Which advanced bucket `combined_group()` uses: one of
#'   `"Advanced Europe"`, `"Advanced Economies"`, or `"IMF Advanced Economies"`.
#' @param abbreviate If `TRUE`, shorten region labels to CEB/EEC/SEMED/SSA.
#' @param warn Warn about values that could not be resolved to a country.
#'
#' @return A vector the same length as `x`. `ebrd_coo()` returns integer `1`/`0`/`NA`;
#'   the others return character (the EBRD name, region, transition group, or combined
#'   group), with `NA` for unresolved or out-of-group countries.
#'
#' @examples
#' ebrd_coo(c("Kazakhstan", "Germany", "Xyz"))
#' ebrd_name(c("TUR", "TWN", "FRA"))
#' ebrd_region(c("DEU", "POL", "EGY"))
#' transition_group("BGR")
#' combined_group(c("BGR", "UKR", "DEU"))
#' @name ebrd-classifiers
NULL

#' @rdname ebrd-classifiers
#' @export
ebrd_coo <- function(x, origin = NULL, warn = TRUE) {
  coo_from_iso3(ebrd_to_iso3(x, origin = origin, warn = warn))
}

#' @rdname ebrd-classifiers
#' @export
ebrd_name <- function(x, origin = NULL, warn = TRUE) {
  name_from_iso3(ebrd_to_iso3(x, origin = origin, warn = warn))
}

#' @rdname ebrd-classifiers
#' @export
ebrd_region <- function(x, comparators = "Advanced Europe", abbreviate = FALSE,
                        origin = NULL, warn = TRUE) {
  plan <- comparator_plan(comparators)
  group_from_iso3(ebrd_to_iso3(x, origin = origin, warn = warn),
                  region_map, plan, abbreviate)
}

#' @rdname ebrd-classifiers
#' @export
transition_group <- function(x, comparators = "Advanced Europe", abbreviate = FALSE,
                             origin = NULL, warn = TRUE) {
  plan <- comparator_plan(comparators)
  group_from_iso3(ebrd_to_iso3(x, origin = origin, warn = warn),
                  transition_map, plan, abbreviate)
}

#' @rdname ebrd-classifiers
#' @export
combined_group <- function(x, advanced = "Advanced Europe", origin = NULL, warn = TRUE) {
  combined_from_iso3(ebrd_to_iso3(x, origin = origin, warn = warn), advanced)
}
