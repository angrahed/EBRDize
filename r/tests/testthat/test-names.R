test_that("EBRD spellings override countrycode defaults", {
  expect_equal(ebrd_name("CZE"), "Czechia")
  expect_equal(ebrd_name("TUR"), "Türkiye")
  expect_equal(ebrd_name("TWN"), "Taipei China")
  expect_equal(ebrd_name("HKG"), "Hong Kong SAR")
  expect_equal(ebrd_name("MAC"), "Macao SAR")
  expect_equal(ebrd_name("PSE"), "West Bank and Gaza")
  expect_equal(ebrd_name("KGZ"), "Kyrgyz Republic")
  expect_equal(ebrd_name("CIV"), "Côte d'Ivoire")
  expect_equal(ebrd_name("MKD"), "North Macedonia")
  expect_equal(ebrd_name("KOS"), "Kosovo")
})

test_that("non-overridden countries fall through to countrycode", {
  expect_equal(ebrd_name("FRA"), "France")
  expect_equal(ebrd_name("USA"), "United States")
  expect_true(is.na(suppressWarnings(ebrd_name("Wakanda"))))
})

test_that("names resolve through any input form then re-spell", {
  expect_equal(ebrd_name("Turkey"), "Türkiye")
  expect_equal(ebrd_name("TR"), "Türkiye")
  expect_equal(ebrd_name(c("TWN", "HKG", "FRA")), c("Taipei China", "Hong Kong SAR", "France"))
})
