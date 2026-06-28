test_that("classification is independent of input format", {
  expect_equal(ebrd_coo("KZ"), ebrd_coo("KAZ"))
  expect_equal(ebrd_coo("KAZ"), ebrd_coo("Kazakhstan"))
  expect_equal(ebrd_coo("Kazakhstan"), 1L)
  expect_equal(ebrd_coo("DE"), ebrd_coo("Germany"))
  expect_equal(ebrd_coo("Germany"), 0L)
  expect_equal(ebrd_name("KZ"), "Kazakhstan")
})

test_that("Kosovo aliases all classify as Kosovo", {
  for (k in c("KOS", "XKX", "XKK", "RKS", "KV", "XK", "Kosovo", "Republic of Kosovo")) {
    expect_equal(ebrd_coo(k), 1L, info = k)
    expect_equal(ebrd_name(k), "Kosovo", info = k)
  }
})

test_that("missing and unresolved propagate to NA", {
  expect_true(is.na(ebrd_coo(NA)))
  expect_true(is.na(ebrd_name(NA_character_)))
  expect_true(is.na(suppressWarnings(ebrd_coo("Wakanda"))))
  expect_equal(
    suppressWarnings(ebrd_coo(c("KAZ", "USA", "Wakanda"))),
    c(1L, 0L, NA_integer_)
  )
})

test_that("explicit origin is respected", {
  expect_equal(ebrd_coo("TR", origin = "iso2c"), 1L)
  expect_equal(ebrd_coo("Türkiye", origin = "country.name"), 1L)
  expect_true(is.na(suppressWarnings(ebrd_coo("Wakanda", origin = "iso3c"))))
})
