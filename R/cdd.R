#' Cohort Discontinuity estimator
#'
#' Estimates the effect of a period event with onset `onset` on the cohorts
#' observed in survey wave `wave`, one target age at a time, by extrapolating
#' the cohort trend at that age from the `H` pre-event waves. Respondents aged
#' within `b` years of the target age are pooled; the survey wave is the running
#' variable within the band. With `order = 1` the extrapolant is the kernel-
#' weighted local-linear fit (the default); with `order = 0` it is the
#' kernel-weighted mean of the pre-event outcomes. Both are linear smoothers,
#' and the function returns the quantities the theory needs: the effect, its
#' plug-in standard error (treated-mean variance plus the variance of the
#' extrapolated counterfactual), the bias factor `bb` (half the sum, over
#' pre-event surveys, of the absolute smoother weight times the squared
#' distance of the survey from the target; a bound valid for any weights and
#' the one used for the bias-aware interval), the exact worst-case factor of
#' the local-linear fit `bb_star` (the same sum taken with signed weights,
#' attained by a trend of constant curvature; `bb_star <= bb`),
#' a rule-of-thumb curvature `M` from a global quadratic, the weighted mean
#' cohort distance of the smoother weights (zero for order 1), and the
#' sum of squared smoother weights.
#'
#' @param data A data frame of repeated cross-sections.
#' @param outcome Name of the outcome column. Categorical outcomes are expanded
#'   into one linear probability equation per level unless `continuous = TRUE`.
#' @param onset Onset year of the event. Pre-event waves are those strictly before it.
#' @param wave The treated survey wave (year) whose respondents are the treated sample.
#' @param H Number of pre-event waves (the bandwidth in waves).
#' @param b Age half-width; respondents aged `a - b` to `a + b` are pooled.
#' @param ages Integer vector of target ages.
#' @param order 0 for the kernel-weighted mean, 1 for the local-linear extrapolant.
#' @param kernel Kernel over wave rank, see [cdd_kernel()].
#' @param controls Character vector of regression terms (e.g. `c("factor(race)", "educ")`)
#'   entering the extrapolation additively. `NULL` for none.
#' @param reweight Character vector of terms for composition stabilization within
#'   cohorts (inverse-probability reweighting toward each cohort's pooled covariate
#'   distribution), applied to every cohort that enters an age band. The weights
#'   are built from the surveys before the window (the reference) and the surveys
#'   from the start of the window through the exposed survey `wave`; surveys
#'   fielded after `wave` do not enter, so an estimate does not change when later
#'   surveys are added to the data. Use time-invariant covariates only. `NULL` to skip.
#' @param balance Logical; also reweight the comparison sample toward the treated
#'   sample's covariate distribution (`controls`) by inverse odds.
#' @param continuous Logical; treat the outcome as continuous (single equation).
#' @param levels Optional subset of outcome levels to estimate.
#' @param permutation Logical; add a permutation test of the sharp null,
#'   conditional on the fitted trend, with `R` draws.
#' @param R Number of permutation draws.
#' @param conf Confidence level for intervals.
#' @param M Optional curvature bound used for the bias-aware interval. If `NULL`
#'   the rule-of-thumb curvature estimated at each age is used.
#' @param year,age,weight Names of the survey-year, age, and survey-weight columns.
#' @param multinomial Logical; fit a multinomial logit extrapolation instead
#'   (check only: no smoother representation, so no `se`, `bb`, or intervals).
#'
#' @return A data frame of class `cdd` with one row per target age and outcome
#'   level, columns `age, cohort, level, ate, se, lower, higher, bb, bb_star, curv,
#'   honest_lower, honest_higher, n1, n0, sum_l2, ubar, slope, sigma2`, and when
#'   `permutation = TRUE` also `p_perm, lower_perm, higher_perm`. Settings are
#'   stored in `attr(x, "settings")`.
#' @references Jiang, W., Mark, N., and Wu, L. L. (2026). The Cohort Discontinuity Design.
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' fit <- cdd(d, "natrace", onset = 2015, wave = 2016, H = 5, b = 5,
#'            ages = c(25, 45, 65), controls = c("factor(race)", "factor(sex)", "educ"),
#'            reweight = c("factor(race)", "factor(sex)"))
#' fit[fit$level == "1", c("age", "ate", "se", "bb")]
#' @export
cdd <- function(data, outcome, onset, wave, H = 5, b = 5, ages = 20:70,
                order = 1L, kernel = "triangular", controls = NULL, reweight = NULL,
                balance = FALSE, continuous = FALSE, levels = NULL,
                permutation = FALSE, R = 2000, conf = 0.95, M = NULL,
                year = "year", age = "age", weight = "weight", multinomial = FALSE) {
  stopifnot(order %in% c(0, 1), H >= 1, b >= 0)
  if (multinomial && order == 0) stop("multinomial extrapolation requires order = 1")
  needed <- unique(c(term_vars(controls), term_vars(reweight)))
  d <- prep_data(data, outcome, year, age, weight, needed)

  waves_all <- sort(unique(d$.yr), decreasing = TRUE)
  pre_waves <- waves_all[waves_all < onset]
  if (length(pre_waves) < H) stop("only ", length(pre_waves), " pre-event waves available; H = ", H)
  if (!wave %in% waves_all) stop("treated wave ", wave, " not in data")
  W <- pre_waves[seq_len(H)]; pre_start <- min(W)
  kw <- wave_weights(W, kernel)

  ## ---- composition stabilization within cohorts -------------------------
  if (!is.null(reweight)) d <- stabilize_composition(d, reweight, b, ages, pre_start, wave)

  ## ---- outcome levels ---------------------------------------------------
  y <- d[[outcome]]
  lv <- if (continuous) "y" else {
    all_lv <- sort(unique(y))
    if (is.null(levels)) all_lv else intersect(as.character(levels), as.character(all_lv))
  }

  out <- vector("list", length(ages) * length(lv)); k <- 0
  for (a in ages) {
    pre <- d[d$.age >= a - b & d$.age <= a + b & d$.yr %in% W, , drop = FALSE]
    trt <- d[d$.age >= a - b & d$.age <= a + b & d$.yr == wave, , drop = FALSE]
    if (nrow(pre) < 2 || nrow(trt) == 0) {
      for (l in lv) { k <- k + 1; out[[k]] <- empty_row(a, wave, l) }
      next
    }
    ## kernel weights over wave rank, rescaled to preserve the weight total
    pre$.kw <- unname(kw[as.character(pre$.yr)])
    pre$.w <- pre$.w * pre$.kw * (sum(pre$.w) / sum(pre$.w * pre$.kw))
    ## optional balancing of comparison toward treated covariate distribution
    if (balance && length(controls)) {
      pre$.t <- 0; trt$.t <- 1
      comb <- rbind(pre[setdiff(names(pre), ".kw")], trt)
      pm <- suppressWarnings(stats::glm(rhs_formula(".t", controls), data = comb, weights = comb$.w, family = stats::binomial()))
      ps <- stats::predict(pm, comb, type = "response")
      w0 <- sum(comb$.w[comb$.t == 0])
      comb$.w <- ifelse(comb$.t == 1, comb$.w, comb$.w * ps / (1 - ps))
      comb$.w[comb$.t == 0] <- comb$.w[comb$.t == 0] * w0 / sum(comb$.w[comb$.t == 0])
      pre <- comb[comb$.t == 0, ]; trt <- comb[comb$.t == 1, ]
    }
    ## running variable: survey year, centered so that the target wave is at uT
    pre$.u <- pre$.yr - onset - 1; trt$.u <- wave - onset - 1; uT <- wave - onset - 1
    glob <- d[d$.age >= a - b & d$.age <= a + b & d$.yr < onset, , drop = FALSE]; glob$.u <- glob$.yr - onset - 1

    if (multinomial) {
      pre$.yf <- factor(pre[[outcome]]); trt$.yf <- factor(trt[[outcome]], levels = levels(pre$.yf))
      mm <- nnet::multinom(rhs_formula(".yf", c(".u", controls)), data = pre, weights = pre$.w, maxit = 1000, trace = FALSE)
      pr <- stats::predict(mm, trt, type = "probs")
      if (is.null(dim(pr))) pr <- matrix(pr, nrow = nrow(trt), dimnames = list(NULL, levels(pre$.yf)[2]))
      om <- trt$.w / sum(trt$.w)
      for (l in lv) {
        k <- k + 1
        obs <- as.numeric(trt[[outcome]] == l)
        prl <- if (as.character(l) %in% colnames(pr)) pr[, as.character(l)] else 1 - rowSums(pr)
        r <- empty_row(a, wave, l); r$ate <- sum(om * (obs - prl)); r$n1 <- nrow(trt); r$n0 <- nrow(pre)
        out[[k]] <- r
      }
      next
    }

    for (l in lv) {
      k <- k + 1
      pre$.y <- if (continuous) pre[[outcome]] else as.numeric(pre[[outcome]] == l)
      trt$.y <- if (continuous) trt[[outcome]] else as.numeric(trt[[outcome]] == l)
      rhs <- c(if (order == 1) ".u", controls)
      m <- stats::lm(rhs_formula(".y", rhs), data = pre, weights = pre$.w)
      pred <- tryCatch(stats::predict(m, newdata = trt), error = function(e) e)
      if (inherits(pred, "error")) {   # e.g. a covariate level present in the treated band but absent from the window
        warning("age ", a, ", level ", l, ": ", conditionMessage(pred), "; cell set to NA", call. = FALSE)
        out[[k]] <- empty_row(a, wave, l); next
      }
      eff <- trt$.y - pred
      om <- trt$.w / sum(trt$.w)
      ate <- sum(om * eff)
      ## linear-smoother weights of the counterfactual
      Xp <- stats::model.matrix(m); wp <- m$weights
      Xt <- stats::model.matrix(stats::delete.response(stats::terms(m)), data = trt, xlev = m$xlevels)
      mT <- colSums(Xt * om)
      ell <- as.numeric(wp * (Xp %*% (summary(m)$cov.unscaled %*% mT)))
      u <- pre$.u - uT                       # signed distance to the target wave (negative)
      bb <- 0.5 * sum(abs(ell) * u^2)
      bb_star <- 0.5 * abs(sum(ell * u^2))  # exact worst case under |m''| <= M when the weights change sign once
      ubar <- sum(ell * u)
      vT <- sum((om * (eff - ate))^2)
      res <- stats::residuals(m)
      vU <- sum((ell * res)^2)
      se <- sqrt(vT + vU)
      sigma2 <- sum(wp * res^2) / sum(wp)
      slope <- if (order == 1) unname(stats::coef(m)[".u"]) else NA_real_
      ## rule-of-thumb curvature from a global quadratic over all pre-event waves
      glob$.y <- if (continuous) glob[[outcome]] else as.numeric(glob[[outcome]] == l)
      qm <- try(stats::lm(rhs_formula(".y", c(".u", "I(.u^2)", controls)), data = glob, weights = glob$.w), silent = TRUE)
      curv <- if (inherits(qm, "try-error")) NA_real_ else unname(abs(2 * stats::coef(qm)["I(.u^2)"]))
      ## slope of the global quadratic evaluated at the target wave: the pilot slope for the kernel mean's risk
      slope_q <- if (inherits(qm, "try-error")) NA_real_ else unname(stats::coef(qm)[".u"] + 2 * stats::coef(qm)["I(.u^2)"] * uT)
      Mi <- if (is.null(M)) curv else M
      z <- stats::qnorm(1 - (1 - conf) / 2)
      r <- data.frame(age = a, cohort = wave - a, level = as.character(l), ate = ate, se = se,
                      lower = ate - z * se, higher = ate + z * se, bb = bb, bb_star = bb_star, curv = curv,
                      honest_lower = ate - Mi * bb - z * se, honest_higher = ate + Mi * bb + z * se,
                      n1 = nrow(trt), n0 = nrow(pre), sum_l2 = sum(ell^2), ubar = ubar,
                      slope = slope, slope_q = slope_q, sigma2 = sigma2, stringsAsFactors = FALSE)
      if (permutation) {
        pt <- weighted_perm_test(eff, res, trt$.w, pre$.w, conf = conf, R = R)
        r$p_perm <- pt$p; r$lower_perm <- pt$lower; r$higher_perm <- pt$upper
      }
      out[[k]] <- r
    }
  }
  res <- do.call(rbind, out)
  rownames(res) <- NULL
  attr(res, "settings") <- list(outcome = outcome, onset = onset, wave = wave, k = wave - onset,
                                H = H, b = b, order = order, kernel = kernel, waves = W,
                                controls = controls, reweight = reweight, balance = balance,
                                continuous = continuous, conf = conf, M = M)
  class(res) <- c("cdd", "data.frame")
  res
}

empty_row <- function(a, wave, l) {
  data.frame(age = a, cohort = wave - a, level = as.character(l), ate = NA_real_, se = NA_real_,
             lower = NA_real_, higher = NA_real_, bb = NA_real_, bb_star = NA_real_, curv = NA_real_,
             honest_lower = NA_real_, honest_higher = NA_real_, n1 = 0L, n0 = 0L,
             sum_l2 = NA_real_, ubar = NA_real_, slope = NA_real_, slope_q = NA_real_, sigma2 = NA_real_,
             stringsAsFactors = FALSE)
}

## Inverse-probability reweighting of each cohort's window observations toward
## the cohort's covariate distribution pooled over the waves before the window.
## Only surveys from the start of the window through the exposed survey are reweighted
## and enter the propensity model: surveys fielded after the exposed one must not
## influence an estimate for it.
stabilize_composition <- function(d, reweight, b, ages, pre_start, wave = Inf) {
  f <- rhs_formula(".src", reweight)
  ## every cohort that can enter an age band [a - b, a + b] for some target age a
  incl <- sort(unique(d$.cohort[d$.age >= min(ages) - b & d$.age <= max(ages) + b & d$.yr >= pre_start & d$.yr <= wave]))
  for (cc in incl) {
    pooled <- d[abs(d$.cohort - cc) <= b & d$.yr < pre_start, , drop = FALSE]
    tomatch <- d[d$.cohort == cc & d$.yr >= pre_start & d$.yr <= wave, , drop = FALSE]
    if (nrow(pooled) == 0 || nrow(tomatch) == 0) next
    pooled$.src <- 1; tomatch$.src <- 0
    comb <- rbind(pooled, tomatch)
    pm <- suppressWarnings(stats::glm(f, data = comb, family = stats::binomial(), weights = comb$.w))
    ps <- stats::predict(pm, newdata = tomatch, type = "response")
    fw <- tomatch$.w / (1 - ps)
    fw <- fw * (nrow(tomatch) / sum(fw))
    d$.w[match(tomatch$.id, d$.id)] <- fw
  }
  d
}

#' @export
print.cdd <- function(x, ...) {
  s <- attr(x, "settings")
  cat(sprintf("Cohort Discontinuity estimates: %s, onset %s, exposed survey %s (k = %s), H = %d pre-event surveys (%s), b = %d, %s, %s kernel\n",
              s$outcome, s$onset, s$wave, s$k, s$H, paste(rev(s$waves), collapse = "/"), s$b, c("kernel mean", "local-linear fit")[s$order + 1], s$kernel))
  print.data.frame(as.data.frame(x)[, intersect(c("age", "cohort", "level", "ate", "se", "lower", "higher", "bb", "curv", "n1", "p_perm"), names(x))], digits = 4, row.names = FALSE, ...)
  invisible(x)
}

#' Summarize a cdd fit by outcome level
#'
#' @param object A `cdd` object.
#' @param ... Unused.
#' @return A data frame with, per level, the mean effect across ages, the
#'   share of ages whose sampling interval excludes zero, and the mean bias factor.
#' @export
summary.cdd <- function(object, ...) {
  x <- as.data.frame(object)
  sp <- split(x, x$level)
  do.call(rbind, lapply(names(sp), function(l) {
    s <- sp[[l]]
    data.frame(level = l, ages = sum(!is.na(s$ate)), mean_ate = mean(s$ate, na.rm = TRUE),
               share_signif = mean((s$lower > 0 | s$higher < 0)[!is.na(s$ate)]),
               mean_bb = mean(s$bb, na.rm = TRUE), mean_n1 = mean(s$n1), stringsAsFactors = FALSE)
  }))
}
