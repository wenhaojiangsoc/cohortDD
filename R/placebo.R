#' Placebo dates
#'
#' Applies [cdd()] to pretend onsets at dates when nothing relevant happened,
#' with the same settings as the main estimate, and returns the stacked
#' pseudo-effects. Each element of `dates` is a pair `c(onset, wave)`.
#'
#' @inheritParams cdd
#' @param dates A list of `c(onset, wave)` pairs.
#' @param ... Further arguments passed to [cdd()].
#' @return A data frame with the columns of a `cdd` object plus `onset` and `wave`.
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' pl <- cdd_placebo(d, "natrace", dates = list(c(2011, 2012), c(2013, 2014)),
#'                   H = 5, ages = c(30, 50), levels = 1)
#' pl[, c("onset", "wave", "age", "ate", "se")]
#' @export
cdd_placebo <- function(data, outcome, dates, ...) {
  out <- lapply(dates, function(p) {
    f <- try(cdd(data, outcome, onset = p[1], wave = p[2], ...), silent = TRUE)
    if (inherits(f, "try-error")) { warning("placebo ", p[1], "/", p[2], " skipped: ", conditionMessage(attr(f, "condition"))); return(NULL) }
    x <- as.data.frame(f); x$onset <- p[1]; x$wave <- p[2]; x
  })
  do.call(rbind, out)
}

#' Placebo adjustment for cohort-specific deviations
#'
#' Implements the placebo-adjusted estimator: for each cohort (and outcome
#' level) subtract the mean pseudo-effect across placebo dates at which the
#' cohort was estimated, and add the variance of that mean to the plug-in
#' variance. The adjustment is indexed by cohort, not age, because the
#' deviation it removes travels with the cohort across waves.
#'
#' @param main A `cdd` object (or data frame with `cohort`, `level`, `ate`, `se`).
#' @param placebo Output of [cdd_placebo()].
#' @param conf Confidence level.
#' @return `main` with added columns `delta` (mean pseudo-effect), `n_p`,
#'   `ate_adj`, `se_adj`, `lower_adj`, `higher_adj`.
#' @export
cdd_adjust <- function(main, placebo, conf = 0.95) {
  pl <- as.data.frame(placebo)
  sp <- split(pl, list(pl$level, pl$cohort), drop = TRUE)
  dl <- do.call(rbind, lapply(sp, function(s) data.frame(level = s$level[1], cohort = s$cohort[1],
    delta = mean(s$ate, na.rm = TRUE), vdelta = sum(s$se^2, na.rm = TRUE) / sum(!is.na(s$ate))^2, n_p = sum(!is.na(s$ate)))))
  x <- merge(as.data.frame(main), dl, by = c("level", "cohort"), all.x = TRUE, sort = FALSE)
  z <- stats::qnorm(1 - (1 - conf) / 2)
  x$ate_adj <- x$ate - x$delta
  x$se_adj <- sqrt(x$se^2 + x$vdelta)
  x$lower_adj <- x$ate_adj - z * x$se_adj; x$higher_adj <- x$ate_adj + z * x$se_adj
  x <- x[order(x$level, x$age), ]; rownames(x) <- NULL
  attr(x, "settings") <- attr(main, "settings")
  x
}

#' Placebo summary: dispersion of pseudo-effects
#'
#' @param placebo Output of [cdd_placebo()].
#' @return Per level: the number of pseudo-effects, their standard deviation,
#'   mean absolute value, and the 2.5 and 97.5 percent quantiles. Compare the
#'   main estimate to these to judge whether it lies outside what the design
#'   produces in ordinary times.
#' @export
cdd_placebo_summary <- function(placebo) {
  pl <- as.data.frame(placebo)
  do.call(rbind, lapply(split(pl, pl$level), function(s) data.frame(level = s$level[1], n = sum(!is.na(s$ate)),
    sd = stats::sd(s$ate, na.rm = TRUE), mean_abs = mean(abs(s$ate), na.rm = TRUE),
    q025 = stats::quantile(s$ate, 0.025, na.rm = TRUE, names = FALSE), q975 = stats::quantile(s$ate, 0.975, na.rm = TRUE, names = FALSE))))
}

#' Breakdown curvature
#'
#' The smallest curvature bound `M` at which the bias-aware interval first
#' covers zero, `M0 = max(0, (|ate| - z se) / bb)`. A conclusion that an
#' effect is nonzero tolerates curvature up to `M0`.
#'
#' @param x A `cdd` object.
#' @param conf Confidence level.
#' @return `x` with a column `M0`.
#' @export
cdd_breakdown <- function(x, conf = 0.95) {
  z <- stats::qnorm(1 - (1 - conf) / 2)
  x$M0 <- pmax(0, (abs(x$ate) - z * x$se) / x$bb)
  x
}

#' Bootstrap standard errors (resampling within cohorts)
#'
#' Resamples respondents with replacement within each birth cohort and
#' recomputes the estimator; useful when the sampling variability of the
#' composition weights matters.
#'
#' @inheritParams cdd
#' @param R Number of bootstrap replicates.
#' @param ... Further arguments passed to [cdd()].
#' @return The point estimates from [cdd()] with `se_boot`, `lower_boot`, `higher_boot` added.
#' @export
cdd_bootstrap <- function(data, outcome, onset, wave, R = 100, conf = 0.95, year = "year", age = "age", weight = "weight", ...) {
  fit <- cdd(data, outcome, onset, wave, year = year, age = age, weight = weight, ...)
  d <- as.data.frame(data); d <- d[!is.na(d[[outcome]]), ]
  coh <- d[[year]] - d[[age]]
  idx <- split(seq_len(nrow(d)), coh)
  reps <- lapply(seq_len(R), function(r) {
    ii <- unlist(lapply(idx, function(i) i[sample.int(length(i), length(i), replace = TRUE)]), use.names = FALSE)
    f <- cdd(d[ii, ], outcome, onset, wave, year = year, age = age, weight = weight, ...)
    f$ate
  })
  mat <- do.call(cbind, reps)
  z <- stats::qnorm(1 - (1 - conf) / 2)
  fit$se_boot <- apply(mat, 1, stats::sd, na.rm = TRUE)
  fit$lower_boot <- fit$ate - z * fit$se_boot; fit$higher_boot <- fit$ate + z * fit$se_boot
  fit
}
