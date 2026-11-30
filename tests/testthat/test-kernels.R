test_that("kernel weights follow wave rank, most recent first", {
  w <- wave_weights(c(1998, 2000, 2002, 2004, 2006), "triangular")
  expect_equal(names(w), c("2006", "2004", "2002", "2000", "1998"))
  expect_true(all(diff(w) < 0))
  expect_equal(length(wave_weights(1:8, "epanechnikov")), 8)
  expect_equal(unname(wave_weights(1:4, "rectangular")), rep(1, 4))
  expect_equal(unname(cdd_kernel("epanechnikov")(c(0, 0.5, 1.5))), c(0.75, 0.5625, 0))
})
