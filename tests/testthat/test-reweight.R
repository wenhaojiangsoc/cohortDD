test_that("an estimate does not depend on surveys fielded after the exposed one", {
  data(gss_ferguson)
  d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
  f <- function(dd) cdd_popavg(dd, "natrace", onset = 2015, waves = 2016, H = 5, order = 1, levels = 1,
                               controls = c("factor(race)", "factor(sex)", "educ"),
                               reweight = c("factor(race)", "factor(sex)"))
  full <- f(d); short <- f(subset(d, year <= 2016))
  expect_equal(full$ate, short$ate, tolerance = 1e-10)
  expect_equal(full$se, short$se, tolerance = 1e-10)
})
