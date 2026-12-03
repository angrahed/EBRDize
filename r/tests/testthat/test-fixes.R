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
  expect_equal(ebrd_coo(nm), c(1L, 1L, 0L, 0L, 0L, 1L))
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
  expect_equal(ebrdo(d1)$ebrd_coo, ebrdo(d2)$ebrd_coo) # order-independent
  expect_equal(ebrdo(d1)$ebrd_coo, c(0L, 0L)) # iso3c wins -> FRA, USA
})

test_that("overwriting an existing output column warns", {
  df <- data.frame(iso3c = "KAZ", ebrd_coo = 999L, stringsAsFactors = FALSE)
  expect_warning(ebrdo(df), "overwrit")
})

test_that("explicit origin still restricts the scheme", {
  expect_equal(ebrd_coo("TR", origin = "iso2c"), 1L)
  expect_true(is.na(suppressWarnings(ebrd_coo("Germany", origin = "iso3c"))))
})

test_that("non-ISO codes in use for Countries of Operation resolve", {
  # UVK (IMF) and KSV (World Bank microdata) for Kosovo, WBG (IMF) for West Bank and
  # Gaza, ROM (Romania's ISO alpha-3 code until 2002).
  expect_equal(
    ebrd_name(c("UVK", "KSV", "WBG", "ROM")),
    c("Kosovo", "Kosovo", "West Bank and Gaza", "Romania")
  )
  expect_equal(ebrd_coo(c("uvk", "wbg", " rom ")), c(1L, 1L, 1L))
})

test_that("every Kosovo spelling countrycode knows resolves", {
  # countrycode standardises these to "Kosovo" but has no ISO3 for it; only the exact
  # aliases used to resolve.
  for (k in c("Kosovo (under UNSCR 1244)", "Kosovo under UNSCR 1244/99",
              "Kosovo, Republic of", "Kosovo, Rep.", "Rep. of Kosovo",
              "kosovo (unscr 1244)")) {
    expect_equal(ebrd_coo(k), 1L, info = k)
    expect_equal(ebrd_name(k), "Kosovo", info = k)
    expect_equal(transition_group(k), "Western Balkans", info = k)
  }
  expect_equal(ebrd_coo("Kosovo, Rep.", origin = "country.name"), 1L)
  # Other names without an ISO3 stay unresolved.
  expect_true(is.na(suppressWarnings(ebrd_coo("Yugoslavia"))))
})

test_that("factors resolve like their labels", {
  x <- factor(c("Kazakhstan", "Germany", "XKX", "kaz", " POL "))
  expect_equal(ebrd_coo(x), c(1L, 0L, 1L, 1L, 1L))
  expect_equal(
    ebrd_name(x),
    c("Kazakhstan", "Germany", "Kosovo", "Kazakhstan", "Poland")
  )
})

test_that("out-of-range numerics are unresolved, with no error or coercion warning", {
  expect_equal(
    ebrd_coo(c("KAZ", "99999999999999999999"), warn = FALSE),
    c(1L, NA_integer_)
  )
  # No "NAs introduced by coercion to integer range" from the ISO-numeric step.
  expect_no_warning(ebrd_coo(c("KAZ", "99999999999999999999"), warn = FALSE))
  expect_true(is.na(ebrd_coo(1e30, warn = FALSE)))
  expect_true(is.na(ebrd_coo(12345, warn = FALSE)))
  expect_equal(ebrd_coo("0398"), 1L) # leading zeros still parse
})
