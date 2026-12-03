test_that("region and transition groups differ where expected", {
  expect_equal(ebrd_region("BGR"), "South-eastern Europe")
  expect_equal(transition_group("BGR"), "EBRD-EU")
  expect_equal(ebrd_region("ROU"), "South-eastern Europe")
  expect_equal(transition_group("ROU"), "EBRD-EU")
  expect_equal(ebrd_region("KOS"), "South-eastern Europe")
  expect_equal(transition_group("KOS"), "Western Balkans")
})

test_that("region and transition agree elsewhere", {
  expect_equal(ebrd_region("TUR"), "Türkiye")
  expect_equal(transition_group("TUR"), "Türkiye")
  expect_equal(ebrd_region("KAZ"), "Central Asia")
  expect_equal(ebrd_region("ARM"), "Eastern Europe and the Caucasus")
  expect_equal(ebrd_region("EGY"), "Southern and Eastern Mediterranean")
  expect_equal(ebrd_region("KEN"), "Sub-Saharan Africa")
  expect_equal(ebrd_region("HRV"), "Central Europe and the Baltic states")
})

test_that("abbreviation shortens only the four abbreviated labels", {
  expect_equal(ebrd_region("HRV", abbreviate = TRUE), "CEB")
  expect_equal(ebrd_region("ARM", abbreviate = TRUE), "EEC")
  expect_equal(ebrd_region("EGY", abbreviate = TRUE), "SEMED")
  expect_equal(ebrd_region("KEN", abbreviate = TRUE), "SSA")
  expect_equal(ebrd_region("KAZ", abbreviate = TRUE), "Central Asia")
  expect_equal(transition_group("BGR", abbreviate = TRUE), "EBRD-EU")
})

test_that("non-COO and unresolved groups are NA", {
  expect_true(is.na(ebrd_region("USA")))
  expect_true(is.na(transition_group("USA")))
  expect_true(is.na(ebrd_region("CZE")))
  expect_true(is.na(transition_group("CZE")))
  expect_true(is.na(suppressWarnings(ebrd_region("Wakanda"))))
})
