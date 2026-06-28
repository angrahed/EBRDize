make_input <- function() {
  data.frame(
    country = c("Kazakhstan", "Germany", "Kosovo", "XKX", "Ireland", "Wakanda"),
    stringsAsFactors = FALSE
  )
}

test_that("ebrdize() adds the expected columns on a data.frame", {
  ref <- suppressWarnings(ebrdize(make_input()))
  expect_equal(names(ref), c("country", "ebrd_coo", "ebrd_name", "ebrd_region",
                             "transition_group", "combined_group"))
  expect_equal(ref$ebrd_coo, c(1L, 0L, 1L, 1L, 0L, NA_integer_))
  expect_equal(ref$ebrd_name[1:5], c("Kazakhstan", "Germany", "Kosovo", "Kosovo", "Ireland"))
  expect_equal(ref$ebrd_region[2], "Advanced Europe")  # Germany via default comparator
  expect_true(is.na(ref$ebrd_region[5]))               # Ireland excluded
  expect_true(all(is.na(ref[6, -1])))                   # Wakanda all NA
})

test_that("results agree across tibble, data.table, and duckdb", {
  ref <- suppressWarnings(ebrdize(make_input()))

  skip_if_not_installed("tibble")
  tb <- suppressWarnings(ebrdize(tibble::as_tibble(make_input())))
  expect_s3_class(tb, "tbl_df")
  expect_equal(tb$ebrd_coo, ref$ebrd_coo)
  expect_equal(tb$ebrd_region, ref$ebrd_region)

  skip_if_not_installed("data.table")
  dt <- data.table::as.data.table(make_input())
  n0 <- ncol(dt)
  dt2 <- suppressWarnings(ebrdize(dt))
  expect_s3_class(dt2, "data.table")
  expect_equal(ncol(dt), n0)                  # original left untouched (copy)
  expect_equal(dt2$ebrd_coo, ref$ebrd_coo)
  expect_equal(dt2$combined_group, ref$combined_group)

  skip_if_not_installed("duckdb")
  skip_if_not_installed("dbplyr")
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  lazy <- dplyr::copy_to(con, make_input(), "ctry", overwrite = TRUE)
  res <- dplyr::collect(suppressWarnings(ebrdize(lazy)))
  m <- match(ref$country, res$country)
  expect_equal(res$ebrd_coo[m], ref$ebrd_coo)
  expect_equal(res$ebrd_region[m], ref$ebrd_region)
  expect_equal(res$combined_group[m], ref$combined_group)
})

test_that("country column is auto-detected or named explicitly", {
  df <- data.frame(id = 1:2, nation_code = c("KAZ", "DEU"), stringsAsFactors = FALSE)
  expect_equal(suppressWarnings(ebrdize(df))$ebrd_coo, c(1L, 0L))        # content auto-detect
  expect_equal(ebrdize(df, country = nation_code)$ebrd_coo, c(1L, 0L))   # bare symbol
  expect_equal(ebrdize(df, country = "nation_code")$ebrd_coo, c(1L, 0L)) # string
})

test_that("column subset and custom output names", {
  out <- ebrdize(data.frame(iso3c = "TUR", stringsAsFactors = FALSE),
                 columns = c("coo", "name"), col_names = c(name = "country"))
  expect_equal(names(out), c("iso3c", "ebrd_coo", "country"))
  expect_equal(out$country, "Türkiye")
})

test_that("unsupported input errors", {
  expect_error(ebrdize(1:3))
})
