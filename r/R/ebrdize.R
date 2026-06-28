#' Add EBRD classification columns to a data frame
#'
#' `ebrdize()` augments a table with EBRD indicators and group variables, keyed on a
#' country column (values in ISO2, ISO3, or country-name form). The country column is
#' auto-detected, so `df %>% ebrdize()` works; pass `country` to name it explicitly.
#'
#' Columns added (default names): `ebrd_coo` (1 if an EBRD Country of Operation, 0
#' otherwise, `NA` if unresolved), `ebrd_name` (EBRD-spelled English name), `ebrd_region`
#' (official EBRD region group), `transition_group` (Transition Report group), and
#' `combined_group`.
#'
#' Works with tibbles and base data frames, `data.table` (returns a modified copy,
#' leaving the original untouched), and duckdb (a lazy `dbplyr` table -- resolution runs
#' in R on the distinct country values and the mapping is joined back in SQL -- or a
#' `duckplyr` frame).
#'
#' @param .data A data frame, tibble, `data.table`, lazy `dbplyr`/duckdb table, or
#'   `duckplyr` frame.
#' @param country The country column, as a bare name or a string. `NULL` (default)
#'   auto-detects it (a column named like `iso3c`/`country`/..., else by content).
#' @param comparators Character vector of comparator groups to place non-COO countries
#'   into, for the region and transition columns (default `"Advanced Europe"`). See
#'   [ebrd_comparator_groups()]. Overlapping selections raise an error. Ireland is
#'   always excluded.
#' @param advanced Which advanced bucket `combined_group` uses: `"Advanced Europe"`,
#'   `"Advanced Economies"`, or `"IMF Advanced Economies"`.
#' @param abbreviate If `TRUE`, shorten region labels to CEB/EEC/SEMED/SSA.
#' @param columns Which columns to add; any of `"coo"`, `"name"`, `"region"`,
#'   `"transition"`, `"combined"`.
#' @param col_names Optional named character vector overriding output column names,
#'   keyed by role, e.g. `c(name = "country_ebrd")`.
#' @param origin Optional coding scheme of the country column (`"iso3c"`, `"iso2c"`, or
#'   `"country.name"`). `NULL` (default) guesses it.
#' @param warn Warn about values that cannot be resolved to a country.
#' @param ... Unused; for method extensibility.
#'
#' @return `.data` with the classification columns added, of the same class as the
#'   input (a lazy table stays lazy).
#'
#' @examples
#' df <- data.frame(country = c("Kazakhstan", "Germany", "Kosovo", "United States"))
#' ebrdize(df)
#' ebrdize(df, comparators = c("Advanced Economies"))
#' @export
ebrdize <- function(.data, country = NULL, comparators = "Advanced Europe",
                    advanced = "Advanced Europe", abbreviate = FALSE,
                    columns = c("coo", "name", "region", "transition", "combined"),
                    col_names = NULL, origin = NULL, warn = TRUE, ...) {
  UseMethod("ebrdize")
}

#' @export
ebrdize.default <- function(.data, country = NULL, ...) {
  cli::cli_abort(c(
    "EBRDize: don't know how to {.fn ebrdize} an object of class {.cls {class(.data)}}.",
    "i" = "Supported: data frame, tibble, {.pkg data.table}, lazy {.pkg dbplyr}/duckdb table, {.pkg duckplyr} frame."
  ))
}

#' @export
ebrdize.data.frame <- function(.data, country = NULL, comparators = "Advanced Europe",
                               advanced = "Advanced Europe", abbreviate = FALSE,
                               columns = c("coo", "name", "region", "transition", "combined"),
                               col_names = NULL, origin = NULL, warn = TRUE, ...) {
  cc <- resolve_colname(.data, rlang::enquo(country))
  cols <- build_ebrd_cols(.data[[cc]], comparators, advanced, abbreviate, columns,
                          col_names, origin, warn)
  if (warn) warn_overwrite(names(.data), names(cols))
  for (nm in names(cols)) {
    .data[[nm]] <- cols[[nm]]
  }
  .data
}

# data.table: return a modified COPY; the caller's table is left untouched.
#' @export
ebrdize.data.table <- function(.data, country = NULL, comparators = "Advanced Europe",
                               advanced = "Advanced Europe", abbreviate = FALSE,
                               columns = c("coo", "name", "region", "transition", "combined"),
                               col_names = NULL, origin = NULL, warn = TRUE, ...) {
  cc <- resolve_colname(.data, rlang::enquo(country))
  cols <- build_ebrd_cols(.data[[cc]], comparators, advanced, abbreviate, columns,
                          col_names, origin, warn)
  if (warn) warn_overwrite(names(.data), names(cols))
  dt <- data.table::copy(.data)
  for (nm in names(cols)) {
    data.table::set(dt, j = nm, value = cols[[nm]])
  }
  dt[]
}

# Lazy dbplyr/duckdb table: resolve the distinct country values in R, copy the small
# mapping into the database, and left-join it back so the pipeline stays lazy.
#' @export
ebrdize.tbl_lazy <- function(.data, country = NULL, comparators = "Advanced Europe",
                             advanced = "Advanced Europe", abbreviate = FALSE,
                             columns = c("coo", "name", "region", "transition", "combined"),
                             col_names = NULL, origin = NULL, warn = TRUE, ...) {
  cc <- resolve_colname(.data, rlang::enquo(country))
  vals <- dplyr::collect(dplyr::distinct(.data, dplyr::across(dplyr::all_of(cc))))
  values <- vals[[cc]]
  cols <- build_ebrd_cols(values, comparators, advanced, abbreviate, columns,
                          col_names, origin, warn)
  if (warn) warn_overwrite(colnames(.data), names(cols))
  mapping <- as.data.frame(
    c(stats::setNames(list(values), cc), cols),
    stringsAsFactors = FALSE, check.names = FALSE
  )
  con <- dbplyr::remote_con(.data)
  .ebrd_cache$n <- (.ebrd_cache$n %||% 0L) + 1L
  tmp_name <- paste0("ebrdize_map_", .ebrd_cache$n)
  remote <- dplyr::copy_to(con, mapping, name = tmp_name, temporary = TRUE,
                           overwrite = TRUE)
  dplyr::left_join(.data, remote, by = cc)
}
