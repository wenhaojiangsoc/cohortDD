#' Estimated risk and bandwidth selection for the two extrapolants
#'
#' For each number of pre-event waves `H` in `grid` and each polynomial order,
#' runs [cdd()] and evaluates the estimated mean squared error of the effect at
#' each target age. For the local-linear extrapolant (order 1) the bias term is
#' the squared worst-case bias over the curvature class, the square of `M` times the bias factor, so the
#' minimizer is the minimax-MSE window. For the kernel-weighted mean (order 0)
#' the leading bias is the slope of the cohort trend times the weighted mean distance of the window from the target,
#' which the smoothness class does not bound; it is therefore estimated
#' by plugging in a pilot slope, the slope at the target wave of the global
#' quadratic fitted to all pre-event waves (the same fit that supplies `M`), and
#' the worst-case curvature remainder, `M` times the bias factor, is added. Taking the slope at the target
#' rather than over the window matters when the trend is curved, since the
#' window's average slope then understates the slope the kernel mean confronts. The variance is the plug-in
#' variance of the effect in both cases.
#'
#' @inheritParams cdd
#' @param grid Integer vector of candidate `H` values.
#' @param orders Which extrapolants to evaluate, a subset of `c(0, 1)`.
#' @param M Curvature bound. `NULL` uses the rule-of-thumb curvature estimated
#'   at each age (a global quadratic over all pre-event waves), which does not
#'   depend on `H`.
#' @param pilot_H The window of the pilot local-linear fit whose curvature
#'   estimate is used; defaults to `max(grid)`. (The pilot slope comes from the
#'   global quadratic and does not depend on it.)
#' @param ... Further arguments passed to [cdd()] (`b`, `ages`, `kernel`,
#'   `controls`, `reweight`, `continuous`, `levels`, `year`, `age`, `weight`).
#'
#' @return A list of class `cdd_bandwidth` with elements `risk` (one row per
#'   `H`, order, level, and age with `bias2`, `var`, `risk`), `summary`
#'   (risk averaged over ages, per `H`, order, level), and `selected` (per order
#'   and level, the `H` minimizing average risk, and the order with the smaller
#'   minimized risk flagged by `best`).
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' bw <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016,
#'                     grid = 3:6, ages = c(30, 50), b = 5, levels = 1)
#' bw$selected
#' @export
cdd_bandwidth <- function(data, outcome, onset, wave, grid = 3:8, orders = c(0, 1),
                          M = NULL, pilot_H = NULL, ...) {
  if (is.null(pilot_H)) pilot_H <- max(grid)
  ## the pilot fit supplies the slope and curvature; step down if fewer pre-event surveys carry the outcome than max(grid)
  pilot <- NULL
  for (hp in seq(pilot_H, 2)) {
    pilot <- try(cdd(data, outcome, onset, wave, H = hp, order = 1, permutation = FALSE, ...), silent = TRUE)
    if (!inherits(pilot, "try-error")) { pilot_H <- hp; break }
  }
  if (is.null(pilot) || inherits(pilot, "try-error")) stop("no feasible pilot fit: fewer than two pre-event surveys carry the outcome")
  pil <- as.data.frame(pilot)[, c("age", "level", "slope_q", "curv")]
  names(pil)[3:4] <- c("slope_pilot", "curv_pilot")
  rows <- list()
  for (H in grid) for (p in orders) {
    f <- try(cdd(data, outcome, onset, wave, H = H, order = p, permutation = FALSE, ...), silent = TRUE)
    if (inherits(f, "try-error")) next
    x <- merge(as.data.frame(f), pil, by = c("age", "level"), all.x = TRUE)
    Mi <- if (is.null(M)) x$curv_pilot else M
    bias <- if (p == 1) Mi * x$bb else abs(x$slope_pilot * x$ubar) + Mi * x$bb
    rows[[length(rows) + 1]] <- data.frame(H = H, order = p, level = x$level, age = x$age,
                                           bias = bias, bias2 = bias^2, var = x$se^2, risk = bias^2 + x$se^2,
                                           bb = x$bb, ubar = x$ubar, sum_l2 = x$sum_l2, n0 = x$n0, stringsAsFactors = FALSE)
  }
  risk <- do.call(rbind, rows)
  agg <- stats::aggregate(cbind(bias2, var, risk) ~ H + order + level, data = risk, FUN = mean, na.rm = TRUE)
  agg <- agg[order(agg$level, agg$order, agg$H), ]
  sel <- do.call(rbind, lapply(split(agg, list(agg$order, agg$level), drop = TRUE), function(s) s[which.min(s$risk), ]))
  sel$best <- FALSE
  for (l in unique(sel$level)) { i <- which(sel$level == l); sel$best[i[which.min(sel$risk[i])]] <- TRUE }
  rownames(sel) <- NULL
  structure(list(risk = risk, summary = agg, selected = sel, pilot_H = pilot_H, M = M,
                 settings = attr(pilot, "settings")), class = "cdd_bandwidth")
}

#' @export
print.cdd_bandwidth <- function(x, ...) {
  cat("Estimated mean squared error by number of pre-event surveys H (averaged over ages; column `risk`)\n")
  cat("  local-linear fit (order 1): worst-case curvature bias (M B)^2 + variance\n")
  cat("  kernel mean (order 0): (|slope| |ubar| + M B)^2 + variance; slope = slope at the target of a quadratic fitted to the pre-event series\n")
  print(x$summary, digits = 4, row.names = FALSE)
  cat("\nSelected:\n"); print(x$selected, digits = 4, row.names = FALSE)
  invisible(x)
}

#' Table of the window and extrapolant selection
#'
#' Lays out the output of [cdd_bandwidth()] as a table with one column per
#' number of pre-event surveys `H` and one block of rows per extrapolant: the
#' worst-case bias, the standard error, and the root mean squared error (the
#' smallest in each block marked in bold). Estimates and cross-validation
#' errors can be added as further rows.
#'
#' @param bw Output of [cdd_bandwidth()].
#' @param estimates Optional data frame with columns `H`, `order`, `ate`,
#'   `lower`, `higher` (for example stacked rows of [cdd_popavg()]); adds the
#'   estimate and its sampling interval under each block.
#' @param cv Optional output of [cdd_cv()], or several outputs stacked with
#'   `rbind()` (both types, both values of `order`). Each extrapolant's block
#'   then gains a leave-one-out row and a forward cross-validation row, the
#'   root mean squared prediction error of each criterion, for the rows that
#'   are present.
#' @param level Outcome level.
#' @param scale Multiply by this (100 for percentage points).
#' @param digits Digits after the decimal point.
#' @param bold Logical; mark with `**`, which [knitr::kable()] renders in
#'   bold, the smallest root mean squared error of each block and, when `cv` is
#'   given, the smallest leave-one-out error and the smallest forward
#'   cross-validation error of each block. The minimum is taken on the
#'   unrounded values, so cells that tie after rounding are not both marked.
#' @return A data frame of character cells with columns `Estimator`,
#'   `Quantity`, and one column per `H`, ready for [knitr::kable()].
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' bw <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016, grid = 3:5,
#'                     ages = c(30, 50), b = 5, levels = 1)
#' cdd_bandwidth_table(bw, scale = 100)
#' @export
cdd_bandwidth_table <- function(bw, estimates = NULL, cv = NULL, level = NULL, scale = 1, digits = 1, bold = TRUE) {
  s <- bw$summary; if (is.null(level)) level <- s$level[1]
  s <- s[s$level == level, ]; Hs <- sort(unique(s$H))
  f <- function(x) formatC(scale * x, format = "f", digits = digits)
  cell <- function(o, fun) vapply(Hs, function(h) { r <- s[s$H == h & s$order == o, ]; if (nrow(r)) fun(r) else "" }, "")
  rows <- list(); nm <- c("0" = "Kernel mean", "1" = "Local-linear fit")
  for (o in sort(unique(s$order))) {
    rm <- sqrt(s$risk[s$order == o]); best <- s$H[s$order == o][which.min(rm)]
    rmse <- vapply(Hs, function(h) { r <- s[s$H == h & s$order == o, ]; if (!nrow(r)) return(""); v <- f(sqrt(r$risk)); if (bold && h == best) paste0("**", v, "**") else v }, "")
    blk <- list("Worst-case bias" = cell(o, function(r) f(sqrt(r$bias2))), "Standard error" = cell(o, function(r) f(sqrt(r$var))), "Root mean squared error" = rmse)
    if (!is.null(estimates)) {
      e <- as.data.frame(estimates); e <- e[e$order == o, ]
      blk[["Estimate"]] <- vapply(Hs, function(h) { r <- e[e$H == h, ]; if (nrow(r)) f(r$ate[1]) else "" }, "")
      blk[["95% sampling interval"]] <- vapply(Hs, function(h) { r <- e[e$H == h, ]; if (nrow(r)) paste0("(", f(r$lower[1]), ", ", f(r$higher[1]), ")") else "" }, "")
    }
    if (!is.null(cv)) {
      v <- as.data.frame(cv); if ("level" %in% names(v)) v <- v[v$level == level, ]
      if (!"order" %in% names(v)) v$order <- 1          # output of earlier versions: local-linear fit
      if (!"type" %in% names(v)) v$type <- "forward"
      v <- v[v$order == o, ]
      cvrow <- function(tp) {
        val <- vapply(Hs, function(h) { m <- v$mse[v$H == h & v$type == tp]; if (length(m)) sqrt(mean(m, na.rm = TRUE)) else NA_real_ }, 0)
        out <- ifelse(is.na(val), "", f(val)); i <- which.min(val)      # minimum of the unrounded values
        if (bold && length(i)) out[i] <- paste0("**", out[i], "**")
        out
      }
      if (any(v$type == "loo")) blk[["Leave-one-out error"]] <- cvrow("loo")
      if (any(v$type == "forward")) blk[["Forward cross-validation error"]] <- cvrow("forward")
    }
    for (q in names(blk)) rows[[length(rows) + 1]] <- c(nm[[as.character(o)]], q, blk[[q]])
  }
  out <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
  names(out) <- c("Estimator", "Quantity", paste0("H = ", Hs))
  out$Estimator[duplicated(out$Estimator)] <- ""
  out
}

#' Closed-form mean squared error and optimal window in the evenly spread design
#'
#' Evaluates the mean squared error of the two extrapolants in the evenly
#' spread design of the paper: errors with common variance `sigma2`, equal
#' weights, and `rho` comparison respondents per year spread evenly over a
#' window of `h` years that ends `k` years before the exposed survey. For each
#' extrapolant the function returns the squared bias plus the variance of the
#' extrapolated mean. For the kernel mean the bias is the slope `beta` times
#' the distance from the centre of the window to the target, plus a curvature
#' term bounded through `M`; its variance is that of a simple average of the
#' window. For the local-linear fit the bias is the worst case under the
#' curvature bound `M`, which grows with the square of `k` and with the window
#' length, and the variance is that of a regression line predicted `k` years
#' beyond the window, which grows quickly as the window shortens relative to
#' `k`. The variance of the exposed mean is the same for both and is left out.
#'
#' The attributes of the result give the window that minimizes each expression. A
#' longer window is optimal when the errors are noisy, respondents are few, or
#' the trend is close to flat (kernel mean) or close to linear (local-linear
#' fit). The closed-form expressions and their derivation are in the article
#' that accompanies the package.
#'
#' @param h Vector of window lengths (years).
#' @param k Extrapolation distance (years).
#' @param beta Slope of the cohort trend at the target.
#' @param M Curvature bound.
#' @param sigma2 Error variance.
#' @param rho Comparison respondents per year in the window.
#' @return A data frame with `h`, the two mean squared errors (`risk0`,
#'   `risk1`), and their components. The attribute `"h_star"` holds the
#'   minimizing `h` for each order over the grid supplied; the attribute
#'   `"h_foc"` holds the solutions of the two first-order conditions (`NA`
#'   when `beta = 0` or `M = 0`, where the optimal window is unbounded).
#' @examples
#' r <- cdd_risk_ideal(h = seq(2, 20, by = 0.5), k = 2, beta = 0.01, M = 0.002, sigma2 = 0.2, rho = 50)
#' attr(r, "h_star")
#' attr(r, "h_foc")
#' @export
cdd_risk_ideal <- function(h, k = 0, beta, M, sigma2, rho) {
  bias0 <- abs(beta) * (k + h / 2) + M * ((k + h / 2)^2 + h^2 / 12) / 2
  var0 <- sigma2 / (rho * h)
  bias1 <- M * (k^2 / 2 + k * h / 2 + h^2 / 12)
  var1 <- sigma2 * (4 / h + 12 * k / h^2 + 12 * k^2 / h^3) / rho
  out <- data.frame(h = h, bias0 = bias0, var0 = var0, risk0 = bias0^2 + var0,
                    bias1 = bias1, var1 = var1, risk1 = bias1^2 + var1)
  attr(out, "h_star") <- c(order0 = h[which.min(out$risk0)], order1 = h[which.min(out$risk1)])
  foc <- function(f) tryCatch(stats::uniroot(f, c(1e-8, 1e6), tol = 1e-10)$root, error = function(e) NA_real_)
  h0 <- if (beta == 0) NA_real_ else foc(function(x) x^2 * (x + 2 * k) - 2 * sigma2 / (rho * beta^2))
  h1 <- if (M == 0) NA_real_ else foc(function(x) x^4 * (x^2 + 6 * k * x + 6 * k^2) - 144 * sigma2 * (x + 3 * k) / (rho * M^2))
  attr(out, "h_foc") <- c(order0 = h0, order1 = h1)
  out
}

#' Cross-validation over the number of pre-event waves
#'
#' Two criteria. `"forward"` holds out the last `gap` pre-event waves, fits on
#' the `H` waves that precede them, and records the squared extrapolation error
#' at the held-out wave; it targets the design's own risk, extrapolation `gap`
#' waves ahead, and is computed for every feasible holdout position. `"loo"`
#' drops each of the `H` window surveys in turn, fits the extrapolant (`order`) through the
#' other `H - 1` with the kernel weights of the window, and compares the dropped survey's
#' mean with the fitted value there; the criterion is the mean squared difference over
#' surveys. It measures interpolation inside the window, whereas `"forward"` measures
#' the extrapolation the estimator performs.
#'
#' @inheritParams cdd
#' @param grid Candidate `H` values.
#' @param type `"forward"` or `"loo"`.
#' @param gap For `"forward"`, number of waves held out between the training
#'   window and the predicted wave (1 = predict the next wave).
#' @param max_pre For `"forward"`, use only the `max_pre` most recent pre-event
#'   waves as training and holdout material (default `2 * max(grid)`), so that
#'   the criterion describes extrapolation in the period near the event rather
#'   than over the whole history of the survey. `Inf` uses every pre-event wave.
#' @param ... Further arguments passed to [cdd()] for `"forward"`.
#' @return A data frame with `H`, `type`, `order`, `level`, `age`, the held-out wave
#'   (`forward`) and the mean squared prediction error `mse`; the attribute
#'   `"summary"` averages over ages and holdouts.
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' cv <- cdd_cv(d, "natrace", onset = 2015, grid = 3:5, type = "forward",
#'              ages = c(30, 50), b = 5, levels = 1)
#' attr(cv, "summary")
#' @export
cdd_cv <- function(data, outcome, onset, grid = 3:8, type = c("forward", "loo"), gap = 1, max_pre = 2 * max(grid),
                   b = 5, ages = 20:70, order = 1, kernel = "triangular", controls = NULL,
                   continuous = FALSE, levels = NULL, year = "year", age = "age", weight = "weight", ...) {
  type <- match.arg(type)
  d <- prep_data(data, outcome, year, age, weight, term_vars(controls))
  pre <- sort(unique(d$.yr[d$.yr < onset]))
  if (type == "forward" && is.finite(max_pre) && length(pre) > max_pre) pre <- utils::tail(pre, max_pre)
  rows <- list()
  if (type == "forward") {
    for (H in grid) {
      for (j in seq_along(pre)) {
        if (j - gap < H) next
        train_end <- pre[j - gap]
        f <- try(cdd(d, outcome, onset = train_end + 1e-6, wave = pre[j], H = H, b = b, ages = ages, order = order,
                     kernel = kernel, controls = controls, continuous = continuous, levels = levels,
                     year = ".yr", age = ".age", weight = ".w", ...), silent = TRUE)
        if (inherits(f, "try-error")) next
        rows[[length(rows) + 1]] <- data.frame(H = H, type = type, order = order, level = f$level, age = f$age, holdout = pre[j],
                                               k = pre[j] - train_end, mse = f$ate^2, stringsAsFactors = FALSE)
      }
    }
  } else {
    waves <- rev(pre)
    lv <- if (continuous) "y" else { al <- sort(unique(d[[outcome]])); if (is.null(levels)) al else intersect(levels, al) }
    ## Leave-one-out at the survey level: drop one of the H window surveys, fit the extrapolant
    ## (order 1: line in survey year; order 0: mean) through the other H - 1 with the kernel
    ## weights of the window, and compare the dropped survey's weighted mean with the weighted
    ## mean of its fitted values. The criterion is the mean squared difference over surveys.
    for (H in grid) {
      if (length(waves) < H) next
      use <- waves[seq_len(H)]; kw <- stats::setNames(wave_weights(use, kernel), use)
      for (a in ages) {
        band <- d[d$.age >= a - b & d$.age <= a + b & d$.yr %in% use, ]
        for (l in lv) {
          band$.y <- if (continuous) band[[outcome]] else as.numeric(band[[outcome]] == l)
          band$.u <- band$.yr; band$.kw <- band$.w * kw[as.character(band$.yr)]
          se2 <- numeric(0)
          for (w in use) {
            tr <- band[band$.yr != w & !is.na(band$.y), ]; te <- band[band$.yr == w & !is.na(band$.y), ]
            if (nrow(te) == 0 || length(unique(tr$.yr)) < (if (order == 1) 2 else 1)) next
            m <- suppressWarnings(stats::lm(rhs_formula(".y", c(if (order == 1) ".u", controls)), data = tr, weights = tr$.kw))
            pr <- tryCatch(stats::predict(m, te), error = function(e) rep(NA_real_, nrow(te)))  # unseen covariate level: skip
            ok <- !is.na(pr)
            if (!any(ok)) next
            se2 <- c(se2, (stats::weighted.mean(te$.y[ok], te$.w[ok]) - stats::weighted.mean(pr[ok], te$.w[ok]))^2)
          }
          if (length(se2)) rows[[length(rows) + 1]] <- data.frame(H = H, type = type, order = order, level = as.character(l), age = a, holdout = NA,
                                                                 k = NA, mse = mean(se2), stringsAsFactors = FALSE)
        }
      }
    }
  }
  out <- do.call(rbind, rows)
  attr(out, "summary") <- stats::aggregate(mse ~ H + type + level, data = out[!is.na(out$mse), ], FUN = mean)
  out
}
