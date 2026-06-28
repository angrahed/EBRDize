# Regression tests for the cross-port bug-fix pass (per-value resolution etc.).

test_that("mixed-scheme columns resolve per value", {
  expect_equal(suppressWarnings(ebrd_coo(c("KZ", "KAZ", "Kazakhstan"))), c(1L, 1L, 1L))
  expect_equal(ebrd_name(c("DE", "DEU", "Germany")), c("Germany", "Germany", "Germany"))
})

test_that("resolution is case/accent/whitespace tolerant", {
  expect_equal(ebrd_coo("kaz"), 1L)
  expect_equal(ebrd_coo("  KAZ  "), 1L)
  expect_equal(ebrd_coo("kazakhstan"), 1L)
  expect_equal(ebrd_name("cote d'ivoire"), "Côte d'Ivoire")
  expect_equal(ebrd_name("Cote d'Ivoire"), "Côte d'Ivoire")
  expect_equal(ebrd_coo("KOSOVO"), 1L)
})

test_that("no crash on names that previously hit exotic guess fields", {
  expect_no_error(suppressWarnings(ebrd_coo("Palestine")))
  expect_no_error(suppressWarnings(ebrd_name("Macau")))
  expect_equal(ebrd_coo("Palestine"), 1L) # PSE is a COO
  expect_equal(ebrd_name("Macau"), "Macao SAR")
  expect_no_error(suppressWarnings(ebrd_coo(c("Germany", "Palestine", "Macau"))))
})

test_that("EBRD spellings round-trip", {
  expect_equal(ebrd_coo("Kyrgyz Republic"), 1L)
  expect_equal(ebrd_name("Kyrgyz Republic"), "Kyrgyz Republic")
  expect_equal(ebrd_name("West Bank and Gaza"), "West Bank and Gaza")
  expect_equal(ebrd_name("Taipei China"), "Taipei China")
  expect_equal(ebrd_name("Hong Kong SAR"), "Hong Kong SAR")
  nm <- ebrd_name(c("KGZ", "PSE", "TWN", "HKG", "CZE", "TUR"))
  expect_equal(ebrd_coo(nm), c(1L, 1L, 0L, 0L, 1L, 1L))
})

test_that("numeric input resolves as ISO-numeric only", {
  expect_equal(ebrd_coo(398), 1L) # KAZ
  expect_equal(ebrd_coo(276), 0L) # DEU
  expect_true(is.na(suppressWarnings(ebrd_coo(2020)))) # a year
  expect_true(is.na(suppressWarnings(ebrd_coo(TRUE)))) # no longer CoW -> Armenia
})

test_that("auto-detect picks the country column by hint priority", {
  d1 <- data.frame(country = c("KAZ", "DEU"), iso3c = c("FRA", "USA"),
                   stringsAsFactors = FALSE)
  d2 <- data.frame(iso3c = c("FRA", "USA"), country = c("KAZ", "DEU"),
                   stringsAsFactors = FALSE)
  expect_equal(ebrdize(d1)$ebrd_coo, ebrdize(d2)$ebrd_coo) # order-independent
  expect_equal(ebrdize(d1)$ebrd_coo, c(0L, 0L)) # iso3c wins -> FRA, USA
})

test_that("overwriting an existing output column warns", {
  df <- data.frame(iso3c = "KAZ", ebrd_coo = 999L, stringsAsFactors = FALSE)
  expect_warning(ebrdize(df), "overwrit")
})

test_that("explicit origin still restricts the scheme", {
  expect_equal(ebrd_coo("TR", origin = "iso2c"), 1L)
  expect_true(is.na(suppressWarnings(ebrd_coo("Germany", origin = "iso3c"))))
})
