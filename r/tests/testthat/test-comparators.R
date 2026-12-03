test_that("default comparator is Advanced Europe only", {
  expect_equal(ebrd_region("DEU"), "Advanced Europe")
  expect_true(is.na(ebrd_region("USA")))
  expect_equal(transition_group("FRA"), "Advanced Europe")
})

test_that("custom comparator selection works", {
  expect_equal(ebrd_region("USA", comparators = "Advanced Economies"), "Advanced Economies")
  expect_equal(ebrd_region("JPN", comparators = "Advanced Economies"), "Advanced Economies")
  expect_equal(ebrd_region("CHN", comparators = "IMF EMMIEs"), "IMF EMMIEs")
  expect_equal(ebrd_region("BGD", comparators = "IMF LIDCs"), "IMF LIDCs")
  expect_equal(ebrd_region("CHN", comparators = c("IMF EMMIEs", "IMF LIDCs")), "IMF EMMIEs")
  expect_true(is.na(ebrd_region("USA", comparators = "IMF LIDCs")))
})

test_that("Ireland is always excluded from comparators", {
  expect_true(is.na(ebrd_region("IRL", comparators = "IMF Advanced Economies")))
  expect_true(is.na(transition_group("IRL", comparators = "IMF Advanced Economies")))
  expect_equal(ebrd_coo("IRL"), 0L)
})

test_that("combined group follows the documented precedence", {
  expect_equal(combined_group("BGR"), "EBRD-EU")
  expect_equal(combined_group("UKR"), "EBRD Emerging Europe")
  expect_equal(combined_group("ALB"), "EBRD Emerging Europe")
  expect_equal(combined_group("DEU"), "Advanced Europe")
  expect_equal(combined_group("CHN"), "IMF EMMIEs")
  expect_equal(combined_group("BGD"), "IMF LIDCs")
  expect_true(is.na(suppressWarnings(combined_group("Wakanda"))))
  expect_equal(combined_group("USA", advanced = "Advanced Economies"), "Advanced Economies")
  expect_true(is.na(combined_group("USA")))
  expect_error(combined_group("USA", advanced = "IMF EMMIEs"))
})

test_that("unknown comparator group errors", {
  expect_error(ebrd_region("DEU", comparators = "Not A Group"))
})
