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

test_that("plot_design draws the sampling and bias bands and stays usable without them", {
  data(gss_ferguson)
  d <- subset(gss_ferguson, year >= 2000 & post_ferguson14 == 0)
  p <- plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5, level = 1, scale = 100)
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], "")
  expect_equal(sum(geoms == "GeomRibbon"), 2)
  v <- attr(p, "values")
  expect_true(v$bias >= 0 && v$se_fit > 0 && is.finite(v$gap))
  expect_silent(ggplot2::ggplot_build(p))
  p0 <- plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5, level = 1, bands = FALSE)
  expect_equal(sum(vapply(p0$layers, function(l) class(l$geom)[1], "") == "GeomRibbon"), 0)
  pk <- plot_design(d, "natrace", onset = 2015, wave = 2016, H = 3, level = 1, order = 0, M = 0)
  expect_s3_class(pk, "ggplot")
  expect_equal(attr(pk, "values")$M, 0)
})

test_that("plot_estimates facets panels and labels sample sizes", {
  x <- data.frame(panel = rep(c("H", "order"), each = 2), spec = c("3", "5", "mean", "line"), n1 = c(100, 200, 300, 400),
                  ate = c(0.1, 0.2, 0.15, 0.17), lower = c(0, 0.1, 0.05, 0.07), higher = c(0.2, 0.3, 0.25, 0.27),
                  honest_lower = c(-0.01, 0.09, 0.04, 0.06), honest_higher = c(0.21, 0.31, 0.26, 0.28))
  p <- plot_estimates(x, by = "spec", facet = "panel", n = "n1")
  b <- ggplot2::ggplot_build(p)
  expect_equal(length(unique(b$layout$layout$PANEL)), 2)
  expect_true(any(grepl("n = 100", levels(p$data$.x))))
})

test_that("cdd_bandwidth_table lays out one column per window and marks the minimum", {
  bw <- list(summary = data.frame(H = rep(3:5, 2), order = rep(0:1, each = 3), level = "1", bias2 = c(1, 2, 3, .1, .2, .3) * 1e-4, var = c(4, 3, 2.5, 9, 6, 4) * 1e-4))
  bw$summary$risk <- bw$summary$bias2 + bw$summary$var
  est <- data.frame(H = rep(3:5, 2), order = rep(0:1, each = 3), ate = 0.17, lower = 0.12, higher = 0.22)
  tab <- cdd_bandwidth_table(bw, estimates = est, scale = 100)
  expect_equal(names(tab), c("Estimator", "Quantity", "H = 3", "H = 4", "H = 5"))
  expect_equal(nrow(tab), 10)
  expect_equal(sum(grepl("\\*\\*", unlist(tab))), 2)
  expect_equal(tab$`H = 3`[4], "17.0")
})

test_that("plot_dynamics draws plain bars for the focal group and builds", {
  data(gss_ferguson)
  d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
  g <- cdd_groups(d, "natrace", onset = 2015, waves = c(2016, 2018), H = 5, levels = 1)
  p <- plot_dynamics(g, focal = "20-30", scale = 100)
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], "")
  expect_false("GeomErrorbar" %in% geoms)
  expect_equal(sum(geoms == "GeomLinerange"), 2)
  expect_silent(ggplot2::ggplot_build(p))
})
