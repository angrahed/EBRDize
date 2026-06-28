# Helpers shared by the ebrdize() methods: country-column detection, output-name
# resolution, and the backend-agnostic column builder.

default_out_names <- c(
  coo = "ebrd_coo", name = "ebrd_name", region = "ebrd_region",
  transition = "transition_group", combined = "combined_group"
)

resolve_out_names <- function(col_names) {
  out <- default_out_names
  if (!is.null(col_names)) {
    out[names(col_names)] <- col_names
  }
  out
}

# Warn when an output column name would overwrite an existing column.
warn_overwrite <- function(existing, new_names) {
  clash <- intersect(new_names, existing)
  if (length(clash)) {
    cli::cli_warn("EBRDize: overwriting existing column{?s} {.val {clash}}.")
  }
}

# Resolve the country column name from an explicit `country` quosure (a string or a
# bare symbol), or auto-detect it.
resolve_colname <- function(.data, country_quo) {
  if (rlang::quo_is_null(country_quo)) {
    return(auto_detect_country(.data))
  }
  expr <- rlang::quo_get_expr(country_quo)
  if (is.character(expr)) {
    return(expr)
  }
  rlang::as_name(country_quo)
}

# Column names that conventionally hold a country identifier.
country_name_hints <- c("iso3c", "iso3", "iso2c", "iso2", "country", "country_name",
                        "countryname", "country.name", "economy", "nation", "ccode")

# Collect up to `n` rows of the character/factor columns as a named list of vectors.
candidate_values <- function(.data, n = 1000) {
  if (inherits(.data, "tbl_lazy")) {
    df <- dplyr::collect(utils::head(.data, n))
  } else {
    df <- utils::head(as.data.frame(.data, stringsAsFactors = FALSE), n)
  }
  is_chr <- vapply(df, function(col) is.character(col) || is.factor(col), logical(1))
  lapply(df[is_chr], as.character)
}

auto_detect_country <- function(.data) {
  nms <- colnames(.data)
  lc <- tolower(nms)
  # Match by hint PRIORITY (iso3c > iso2c > country > ...), not column position, so the
  # choice is deterministic when several columns look like country identifiers.
  for (h in country_name_hints) {
    m <- which(lc == h)
    if (length(m)) {
      return(nms[m[[1]]])
    }
  }
  cand <- candidate_values(.data)
  best <- NULL
  best_score <- -1
  for (nm in names(cand)) {
    g <- tryCatch(
      countrycode::guess_field(cand[[nm]], min_similarity = guess_min_similarity),
      error = function(e) NULL
    )
    if (!is.null(pick_origin(g))) {
      score <- max(g$percent_of_unique_matched)
      if (score > best_score) {
        best_score <- score
        best <- nm
      }
    }
  }
  if (is.null(best)) {
    cli::cli_abort(c(
      "EBRDize: could not detect a country column.",
      "i" = "Pass {.arg country} naming the column that holds country identifiers."
    ))
  }
  best
}

# Build the requested EBRD classification columns from a vector of country identifiers.
# Returns a named list of column vectors keyed by their output names.
build_ebrd_cols <- function(values, comparators, advanced, abbreviate, columns,
                            col_names, origin, warn) {
  columns <- match.arg(
    columns, c("coo", "name", "region", "transition", "combined"), several.ok = TRUE
  )
  out_names <- resolve_out_names(col_names)
  iso3 <- ebrd_to_iso3(values, origin = origin, warn = warn)
  plan <- comparator_plan(comparators)
  check_advanced(advanced)
  builders <- list(
    coo = function() coo_from_iso3(iso3),
    name = function() name_from_iso3(iso3),
    region = function() group_from_iso3(iso3, region_map, plan, abbreviate),
    transition = function() group_from_iso3(iso3, transition_map, plan, abbreviate),
    combined = function() combined_from_iso3(iso3, advanced)
  )
  cols <- list()
  for (key in columns) {
    cols[[out_names[[key]]]] <- builders[[key]]()
  }
  cols
}
