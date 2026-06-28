test_that("overlapping comparator selections error", {
  expect_error(ebrd_region("DEU", comparators = c("Advanced Europe", "Advanced Economies")))
  expect_error(ebrd_region("DEU", comparators = c("Advanced Economies", "IMF Advanced Economies")))
  expect_error(ebrd_region("DEU", comparators = c("Advanced Europe", "IMF Advanced Economies")))
  expect_error(ebrd_region("CHN", comparators = c("IMF EMDEs", "IMF EMMIEs")))
  expect_error(ebrd_region("BGD", comparators = c("IMF EMDEs", "IMF LIDCs")))
})

test_that("disjoint comparator selections do not error", {
  expect_equal(ebrd_region("CHN", comparators = c("IMF EMMIEs", "IMF LIDCs")), "IMF EMMIEs")
  expect_equal(ebrd_region("DEU", comparators = c("Advanced Europe", "IMF LIDCs")), "Advanced Europe")
  expect_true(is.na(ebrd_region("USA", comparators = c("IMF EMMIEs", "IMF LIDCs"))))
})

test_that("conflict message names the country and groups", {
  err <- tryCatch(
    ebrd_region("DEU", comparators = c("Advanced Europe", "Advanced Economies")),
    error = function(e) e
  )
  expect_s3_class(err, "error")
  msg <- conditionMessage(err)
  expect_match(msg, "overlap")
  expect_match(msg, "Germany")
  expect_match(msg, "Advanced Europe")
})
