sim <- function(n = 400, seed = 1) {
  set.seed(seed)
  yrs <- rep(c(1998, 2000, 2002, 2004, 2006, 2008, 2010), each = n)
  d <- data.frame(year = yrs, age = sample(18:80, length(yrs), TRUE), weight = runif(length(yrs), 0.5, 1.5),
                  sex = sample(1:2, length(yrs), TRUE), race = sample(1:3, length(yrs), TRUE))
  d$cohort <- d$year - d$age
  ## linear cohort trend at fixed age plus a shock of +0.3 in 2010 for everyone
  d$y <- 0.2 + 0.01 * (d$cohort - 1950) + 0.3 * (d$year >= 2010) + rnorm(nrow(d), 0, 0.5)
  d
}

test_that("order-1 smoother weights reproduce lines; order-0 weights are nonnegative", {
  d <- sim()
  f1 <- cdd(d, "y", onset = 2009, wave = 2010, H = 5, b = 5, ages = c(30, 50), continuous = TRUE)
  f0 <- cdd(d, "y", onset = 2009, wave = 2010, H = 5, b = 5, ages = c(30, 50), continuous = TRUE, order = 0)
  expect_equal(f1$ubar, c(0, 0), tolerance = 1e-8)     # sum ell_j u_j = 0 for the local-linear fit
  expect_true(all(f0$ubar < 0))                        # kernel mean leans on earlier cohorts
  expect_true(all(f0$se < f1$se))                      # and is less variable
  expect_true(all(f1$bb > 0))
})

test_that("a linear trend plus a constant shock is recovered by order 1 but biased for order 0", {
  d <- sim(n = 3000, seed = 2)
  f1 <- cdd(d, "y", onset = 2009, wave = 2010, H = 5, b = 10, ages = 45, continuous = TRUE)
  f0 <- cdd(d, "y", onset = 2009, wave = 2010, H = 5, b = 10, ages = 45, continuous = TRUE, order = 0)
  expect_lt(abs(f1$ate - 0.3), 3 * f1$se)
  ## slope 0.01/yr in cohort = 0.01/yr in survey year at fixed age; order 0 misses ~ slope * |ubar|
  expect_gt(f0$ate - 0.3, 0.01 * abs(f0$ubar) - 3 * f0$se)
})

test_that("covariates, reweighting, and permutation run and return expected columns", {
  d <- sim(n = 300, seed = 3)
  f <- cdd(d, "y", onset = 2009, wave = 2010, H = 4, b = 5, ages = c(40), continuous = TRUE,
           controls = c("factor(sex)", "factor(race)"), reweight = c("factor(sex)", "factor(race)"),
           permutation = TRUE, R = 200)
  expect_true(all(c("p_perm", "lower_perm", "higher_perm", "honest_lower", "sum_l2") %in% names(f)))
  expect_true(f$p_perm >= 0 && f$p_perm <= 1)
  expect_s3_class(f, "cdd")
})

test_that("categorical outcome gives one equation per level that sum to zero", {
  d <- sim(n = 300, seed = 4); d$cat <- cut(d$y, c(-Inf, 0.2, 0.8, Inf), labels = FALSE)
  f <- cdd(d, "cat", onset = 2009, wave = 2010, H = 4, b = 5, ages = 40)
  expect_equal(sum(f$ate), 0, tolerance = 1e-10)
  expect_equal(sort(unique(f$level)), c("1", "2", "3"))
})

test_that("bandwidth selection returns a minimizer for each order and flags the best", {
  d <- sim(n = 500, seed = 5)
  bw <- cdd_bandwidth(d, "y", onset = 2009, wave = 2010, grid = 3:5, ages = c(35, 55), b = 8, continuous = TRUE)
  expect_s3_class(bw, "cdd_bandwidth")
  expect_equal(nrow(bw$selected), 2)
  expect_equal(sum(bw$selected$best), 1)
  expect_true(all(bw$summary$risk > 0))
})

test_that("forward CV and LOO CV run", {
  d <- sim(n = 300, seed = 6)
  cv <- cdd_cv(d, "y", onset = 2009, grid = 3:4, type = "forward", ages = 40, b = 8, continuous = TRUE)
  expect_true(all(c("H", "holdout", "mse") %in% names(cv)))
  lo <- cdd_cv(d, "y", onset = 2009, grid = 3:4, type = "loo", ages = 40, b = 8, continuous = TRUE)
  expect_equal(sort(unique(lo$H)), 3:4)
})

test_that("placebo adjustment adds variance and groups/popavg/design wrappers work", {
  d <- sim(n = 300, seed = 7)
  main <- cdd(d, "y", onset = 2009, wave = 2010, H = 3, b = 5, ages = c(40, 41), continuous = TRUE)
  pl <- cdd_placebo(d, "y", dates = list(c(2005, 2006), c(2007, 2008)), H = 3, b = 5, ages = 36:45, continuous = TRUE)
  adj <- cdd_adjust(main, pl)
  expect_true(all(adj$se_adj >= adj$se, na.rm = TRUE))
  g <- cdd_groups(d, "y", onset = 2009, waves = 2010, H = 3, continuous = TRUE,
                  groups = data.frame(label = c("a", "b"), mid = c(30, 50), hw = c(5, 5)))
  expect_equal(nrow(g), 2)
  p <- cdd_popavg(d, "y", onset = 2009, waves = 2010, H = 3, continuous = TRUE)
  expect_equal(nrow(p), 1)
  des <- cdd_design(d, "y", onset = 2009, waves = 2010, placebos = list(c(2007, 2008)), H = 3, ages = 40:42, continuous = TRUE,
                    groups = data.frame(label = c("a", "b"), mid = c(30, 50), hw = c(5, 5)))
  expect_true(all(c("popavg", "main", "group", "cgroup", "placebo", "placebo_popavg", "placebo_cgroup") %in% des$type))
})

test_that("idealized risk has the stated optimal-bandwidth behaviour", {
  r <- cdd_risk_ideal(h = seq(1, 60, by = 0.25), k = 0, beta = 0.01, M = 0, sigma2 = 0.25, rho = 20)
  h0 <- attr(r, "h_star")[["order0"]]
  expect_equal(h0, (2 * 0.25 / (20 * 0.01^2))^(1/3), tolerance = 0.05)   # h* = (2 sigma^2 / (rho beta^2))^(1/3)
})


test_that("exact bias factor is bounded by the conservative one and matches its closed form", {
  f <- as.data.frame(cdd(gss_ferguson, "natrace", onset = 2015, wave = 2016, H = 5, b = 5, ages = c(30, 50), order = 1, levels = 1))
  expect_true(all(f$bb_star > 0 & f$bb_star <= f$bb + 1e-12))
  # five equally weighted annual surveys ending two years before the exposed one: B* = (ubar^2 - s_u^2)/2
  u <- -(2:6); ubar <- mean(u); s2 <- mean((u - ubar)^2); ell <- (1 - ubar * (u - ubar) / s2) / 5
  expect_equal(0.5 * abs(sum(ell * u^2)), (ubar^2 - s2) / 2)
  expect_equal(sum(ell), 1); expect_equal(sum(ell * u), 0)
})

test_that("first-order conditions give the minimizers of the closed-form mean squared errors", {
  h <- seq(0.5, 60, by = 0.01)
  r <- cdd_risk_ideal(h = h, k = 1, beta = 0.01, M = 0.002, sigma2 = 0.25, rho = 200)
  expect_equal(unname(attr(r, "h_foc")["order1"]), unname(attr(r, "h_star")["order1"]), tolerance = 0.01)
  rl <- cdd_risk_ideal(h = h, k = 1, beta = 0.01, M = 0, sigma2 = 0.25, rho = 200)   # the kernel-mean condition is for a linear trend
  expect_equal(unname(attr(rl, "h_foc")["order0"]), unname(attr(rl, "h_star")["order0"]), tolerance = 0.01)
  r0 <- cdd_risk_ideal(h = h, k = 0, beta = 0.01, M = 0.002, sigma2 = 0.25, rho = 200)
  expect_equal(unname(attr(r0, "h_foc")["order1"]), (144 * 0.25 / (200 * 0.002^2))^(1/5), tolerance = 1e-6)
  expect_equal(unname(attr(r0, "h_foc")["order0"]), (2 * 0.25 / (200 * 0.01^2))^(1/3), tolerance = 1e-6)
})

test_that("leave-one-out cross-validation is a survey-level criterion that responds to order", {
  data(gss_ferguson)
  d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
  ages <- c(30, 50)
  l1 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:5, type = "loo", order = 1, ages = ages, b = 5, levels = 1)
  l0 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:5, type = "loo", order = 0, ages = ages, b = 5, levels = 1)
  expect_equal(nrow(l1), 3 * length(ages)); expect_equal(nrow(l0), 3 * length(ages))
  expect_true(all(l1$order == 1) && all(l0$order == 0))
  expect_false(isTRUE(all.equal(l1$mse, l0$mse)))
  # error of a survey mean: far below the standard deviation of the 0/1 outcome (about 0.48)
  expect_true(all(sqrt(c(l1$mse, l0$mse)) < 0.25))
  f1 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:4, type = "forward", order = 1, ages = 30, b = 5, levels = 1)
  tab <- cdd_bandwidth_table(cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016, grid = 3:5, ages = ages, b = 5, levels = 1),
                             cv = rbind(l1, l0, f1), scale = 100)
  expect_equal(sum(tab$Quantity == "Leave-one-out error"), 2)
  expect_equal(sum(tab$Quantity == "Forward cross-validation error"), 1)
  cells <- as.matrix(tab[tab$Quantity %in% c("Leave-one-out error", "Forward cross-validation error"), -(1:2)])
  expect_true(all(rowSums(matrix(grepl("^\\*\\*", cells), nrow = nrow(cells))) == 1))   # one bold minimum per row
  plain <- cdd_bandwidth_table(cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016, grid = 3:5, ages = ages, b = 5, levels = 1),
                               cv = rbind(l1, l0, f1), scale = 100, bold = FALSE)
  expect_false(any(grepl("\\*", as.matrix(plain))))
})
