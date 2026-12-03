test_that("ebrd_coo flags Countries of Operation", {
  expect_equal(ebrd_coo("KAZ"), 1L)
  expect_equal(ebrd_coo("KOS"), 1L)
  expect_equal(ebrd_coo("EGY"), 1L)
  expect_equal(ebrd_coo("TUR"), 1L)
  expect_equal(ebrd_coo("CZE"), 0L)
  expect_equal(ebrd_coo("USA"), 0L)
  expect_equal(ebrd_coo("DEU"), 0L)
  expect_equal(ebrd_coo("IRL"), 0L)
  expect_true(is.na(suppressWarnings(ebrd_coo("Wakanda"))))
})

test_that("every reference COO is flagged", {
  expect_true(all(ebrd_coo(coo_iso3, origin = "iso3c") == 1L))
})
