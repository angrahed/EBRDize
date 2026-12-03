test_that("ebrd_coos returns the canonical COO names", {
  coos <- ebrd_coos()
  expected <- unname(ebrd_name_map[coo_iso3])

  expect_identical(coos, expected)
  expect_type(coos, "character")
  expect_null(names(coos))
  expect_length(coos, 41L)
  expect_false(anyNA(coos))
  expect_equal(anyDuplicated(coos), 0L)
})

test_that("ebrd_coos uses EBRD spellings and only contains COOs", {
  coos <- ebrd_coos()

  expect_true(all(c(
    "T\u00fcrkiye", "C\u00f4te d'Ivoire", "West Bank and Gaza", "Kosovo"
  ) %in% coos))
  expect_false("Czechia" %in% coos)
  expect_true(all(ebrd_coo(coos, origin = "country.name", warn = FALSE) == 1L))
})

test_that("changing a returned COO vector does not affect later calls", {
  expected <- ebrd_coos()
  changed <- ebrd_coos()
  changed[[1]] <- "Changed"

  expect_identical(ebrd_coos(), expected)
})
