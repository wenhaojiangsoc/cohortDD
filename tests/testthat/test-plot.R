test_that("plot_estimates draws both intervals and validates its input", {
  x <- data.frame(group = c("20-30", "30-44", "20-30", "30-44"), wave = c(2016, 2016, 2018, 2018), level = "1",
                  ate = c(0.19, 0.14, 0.24, 0.26), lower = c(0.07, 0.04, 0.10, 0.14), higher = c(0.30, 0.24, 0.37, 0.39),
                  honest_lower = c(0.06, 0.03, 0.08, 0.12), honest_higher = c(0.31, 0.25, 0.39, 0.40))
  p <- plot_estimates(x, by = "group", series = "wave", scale = 100)
  expect_s3_class(p, "ggplot")
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], "")
  expect_equal(sum(geoms == "GeomLinerange"), 2)          # thick sampling bar and thin bias-aware bar
  expect_false(any(geoms == "GeomErrorbar"))              # no end caps
  expect_silent(ggplot2::ggplot_build(p))
  p1 <- plot_estimates(x[1:2, ], by = "group", honest = FALSE)
  expect_equal(sum(vapply(p1$layers, function(l) class(l$geom)[1], "") == "GeomLinerange"), 1)
  expect_error(plot_estimates(x, by = "nothing"), "lacks the column")
})

test_that("plot_estimates accepts a numeric axis, open markers and a reference band", {
  x <- data.frame(wave = c(2006, 2012, 2014, 2016), placebo = c(TRUE, TRUE, TRUE, FALSE), ate = c(0.02, 0.015, 0.018, 0.17),
                  lower = c(-0.02, -0.04, -0.04, 0.12), higher = c(0.07, 0.07, 0.07, 0.23), honest_lower = c(-0.03, -0.05, -0.04, 0.11), honest_higher = c(0.07, 0.08, 0.08, 0.23))
  p <- plot_estimates(x, by = "wave", open = "placebo", vline = 2014.6, ref = x[4, ])
  expect_s3_class(p, "ggplot")
  b <- ggplot2::ggplot_build(p)
  expect_true(is.numeric(b$data[[length(b$data)]]$x))
})
