#' Plot an age profile of effects
#'
#' Line: point estimates by age; darker band: sampling interval; lighter
#' band: bias-aware (honest) interval. Optionally overlays age-group
#' estimates as open circles with plain bars.
#'
#' @param x A `cdd` object or a data frame with `age, ate, lower, higher,
#'   honest_lower, honest_higher`, and optionally `wave` for faceting.
#' @param level Outcome level to plot (default: first).
#' @param groups Optional output of [cdd_groups()] for the same level.
#' @param scale Multiply effects by this (100 for percentage points).
#' @param honest Logical; draw the bias-aware ribbon.
#' @param ylab Y-axis label.
#' @param facet Optional column name to facet by (e.g. `"wave"`).
#' @param col_band Colour of the interval bands. The confidence interval is drawn at
#'   22 percent opacity and the bias-aware interval at 10 percent.
#' @param col_line Colour of the estimate line and of the group markers; the band colour by default.
#' @return A ggplot object.
#' @export
plot_profile <- function(x, level = NULL, groups = NULL, scale = 1, honest = TRUE, ylab = "Effect", facet = NULL,
                         col_band = "#00539B", col_line = col_band) {
  d <- as.data.frame(x)
  if (is.null(level)) level <- d$level[1]
  d <- d[d$level == level & !is.na(d$ate), ]
  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$age))
  if (honest && all(c("honest_lower", "honest_higher") %in% names(d)))
    p <- p + ggplot2::geom_ribbon(ggplot2::aes(ymin = scale * .data$honest_lower, ymax = scale * .data$honest_higher), fill = col_band, alpha = 0.10)
  p <- p + ggplot2::geom_ribbon(ggplot2::aes(ymin = scale * .data$lower, ymax = scale * .data$higher), fill = col_band, alpha = 0.22) +
    ggplot2::geom_hline(yintercept = 0, colour = "grey55", linewidth = 0.35) +
    ggplot2::geom_line(ggplot2::aes(y = scale * .data$ate), colour = col_line, linewidth = 0.7)
  if (!is.null(groups)) {
    g <- as.data.frame(groups); g <- g[g$level == level, ]
    p <- p + ggplot2::geom_linerange(data = g, ggplot2::aes(x = .data$age, ymin = scale * .data$lower, ymax = scale * .data$higher), colour = col_line) +
      ggplot2::geom_point(data = g, ggplot2::aes(x = .data$age, y = scale * .data$ate), shape = 21, fill = "white", colour = col_line, size = 2.2)
  }
  if (!is.null(facet)) p <- p + ggplot2::facet_wrap(stats::as.formula(paste("~", facet)))
  p + ggplot2::labs(x = "Age", y = ylab) + theme_cdd()
}

#' Plot the dynamic profile: effect by elapsed time, one line per cohort group
#'
#' One line per cohort group against years since onset. The group named in
#' `focal` is drawn in the main colour with two vertical bars at each survey,
#' a thick one for the sampling interval and a thin one for the bias-aware
#' interval; the other groups are drawn in a lighter shade without bars.
#'
#' @param groups Output of [cdd_groups()] with `align = "onset"` (has `k`, `group`).
#' @param level Outcome level.
#' @param focal Group label drawn in the main colour with interval bars; others in a lighter shade.
#' @param scale Multiply effects by this.
#' @param ylab Y-axis label.
#' @param honest Logical; draw the thin bias-aware bar for the focal group when
#'   the columns `honest_lower` and `honest_higher` are present.
#' @param col Main colour.
#' @return A ggplot object.
#' @export
plot_dynamics <- function(groups, level = NULL, focal = "20-30", scale = 1, ylab = "Effect", honest = TRUE, col = "#00539B") {
  g <- as.data.frame(groups)
  if (is.null(level)) level <- g$level[1]
  g <- g[g$level == level & !is.na(g$ate), ]
  g$focal <- g$group == focal
  light <- grDevices::adjustcolor(col, alpha.f = 0.45)
  last <- do.call(rbind, lapply(split(g, g$group), function(x) x[which.max(x$k), ]))
  p <- ggplot2::ggplot(g, ggplot2::aes(x = .data$k, y = scale * .data$ate, group = .data$group)) +
    ggplot2::geom_hline(yintercept = 0, colour = "grey55", linewidth = 0.35) +
    ggplot2::geom_line(data = g[!g$focal, ], colour = light, linewidth = 0.5) +
    ggplot2::geom_point(data = g[!g$focal, ], colour = light, fill = "white", shape = 21, size = 1.8, stroke = 0.7)
  if (honest && all(c("honest_lower", "honest_higher") %in% names(g)))
    p <- p + ggplot2::geom_linerange(data = g[g$focal, ], ggplot2::aes(ymin = scale * .data$honest_lower, ymax = scale * .data$honest_higher), colour = col, linewidth = 0.35)
  p + ggplot2::geom_linerange(data = g[g$focal, ], ggplot2::aes(ymin = scale * .data$lower, ymax = scale * .data$higher), colour = col, linewidth = 1.1) +
    ggplot2::geom_line(data = g[g$focal, ], colour = col, linewidth = 0.7) +
    ggplot2::geom_point(data = g[g$focal, ], colour = col, size = 2.2) +
    ggplot2::geom_text(data = last, ggplot2::aes(label = .data$group, colour = .data$focal), hjust = 0, nudge_x = 0.08 * diff(range(g$k)) + 0.02, size = 2.9, show.legend = FALSE) +
    ggplot2::scale_colour_manual(values = c(`FALSE` = light, `TRUE` = col), guide = "none") +
    ggplot2::scale_x_continuous(breaks = sort(unique(g$k)), expand = ggplot2::expansion(mult = c(0.08, 0.2))) +
    ggplot2::labs(x = "Years since onset", y = ylab) + theme_cdd()
}

#' Plot the design at the aggregate level
#'
#' Survey means of the outcome for a given age range, each with its sampling
#' interval; the kernel-weighted fit through the `H` pre-event surveys and its
#' extension to the exposed survey; the extrapolated counterfactual (a filled
#' point); and the gap between it and the observed mean (an arrow labeled with
#' its value). Observed means are filled before the event and open after.
#'
#' With `bands = TRUE` the fit carries two bands. The darker one is its
#' sampling band. The lighter one adds the worst-case bias of the fit at each
#' point, so it widens along the extension. For the local-linear fit
#' (`order = 1`) the bias is the curvature bound `M` times the bias factor of
#' the fit at that point. For the kernel mean (`order = 0`) it is the slope
#' bias, the absolute slope of the pre-event series times the distance from
#' the weighted centre of the window, plus the curvature term. When `M` is
#' `NULL` both the curvature and the slope are calibrated as in [cdd()], from
#' a quadratic in survey year fitted to all pre-event surveys. The figure
#' uses no covariates and no composition weights, so its gap is the raw one.
#'
#' @inheritParams cdd
#' @param lo,hi Age range of respondents to pool.
#' @param from First wave to display.
#' @param level Level of a categorical outcome to plot as a share (`NULL` for continuous).
#' @param scale Multiply by this.
#' @param col_fit Colour of the fit, its bands, and the counterfactual point.
#' @param col_window Fill of the pre-event window.
#' @param col_cf Colour of the gap arrow and its label.
#' @param col_point Colour of the survey means (filled before the onset, open after).
#' @param digits Digits for the gap label.
#' @param gap_pad Fraction of the vertical range by which the gap arrow is
#'   shortened at each end, so that it stops at the edges of the two points.
#' @param bands Logical; draw the sampling band and the bias band of the fit
#'   and the sampling intervals of the survey means.
#' @return A ggplot object. The attribute `"values"` holds the counterfactual,
#'   the observed mean, the gap, the calibrated `M`, and the bias at the
#'   exposed survey.
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5, from = 2000, level = 1, scale = 100)
#' @export
plot_design <- function(data, outcome, onset, wave, H = 5, lo = 20, hi = 70, from = NULL, level = NULL, scale = 1,
                        kernel = "triangular", year = "year", age = "age", weight = "weight",
                        col_fit = "#00539B", col_window = "#EEF3F9", col_cf = "grey35", col_point = "black", digits = 1, gap_pad = 0.025,
                        order = 1, bands = TRUE, M = NULL, conf = 0.95) {
  d <- prep_data(data, outcome, year, age, weight)
  d <- d[d$.age >= lo & d$.age <= hi, ]
  d$.y <- if (is.null(level)) d[[outcome]] else as.numeric(d[[outcome]] == level)
  z <- stats::qnorm(1 - (1 - conf) / 2)
  ## curvature and slope calibrated from a quadratic over all pre-event surveys, as in cdd()
  g <- d[d$.yr < onset, ]; g$.u <- g$.yr - wave
  qm <- if (length(unique(g$.yr)) >= 3) try(stats::lm(.y ~ .u + I(.u^2), data = g, weights = g$.w), silent = TRUE) else NULL
  ok <- !is.null(qm) && !inherits(qm, "try-error")
  curv <- if (ok) unname(abs(2 * stats::coef(qm)[3])) else NA_real_
  slope <- if (ok) unname(abs(stats::coef(qm)[2])) else NA_real_
  Mi <- if (is.null(M)) curv else M
  if (!is.null(from)) d <- d[d$.yr >= from, ]
  yrs <- sort(unique(d$.yr))
  means <- do.call(rbind, lapply(yrs, function(t) { x <- d$.y[d$.yr == t]; w <- d$.w[d$.yr == t]; m <- wmean(x, w)
    data.frame(year = t, y = m, se = sqrt(sum(w^2 * (x - m)^2)) / sum(w), sw = sum(w)) }))
  means$kind <- ifelse(means$year >= onset, "post", "pre")
  W <- rev(sort(yrs[yrs < onset]))[seq_len(H)]; W <- W[!is.na(W)]
  kw <- wave_weights(W, kernel)
  pre <- means[means$year %in% W, ]; pre$om <- kw[as.character(pre$year)] * pre$sw
  ## the fit at x is a weighted sum of the pre-event survey means with weights l_j(x)
  ell <- function(x) { u <- pre$year - x; S0 <- sum(pre$om)
    if (order == 0 || nrow(pre) < 2) return(pre$om / S0)
    S1 <- sum(pre$om * u); S2 <- sum(pre$om * u^2); pre$om * (S2 - S1 * u) / (S0 * S2 - S1^2) }
  xs <- sort(unique(c(seq(min(W), wave, length.out = 60), max(W), wave)))
  line <- do.call(rbind, lapply(xs, function(x) { l <- ell(x); u <- pre$year - x
    bias <- if (order == 1) Mi * 0.5 * sum(abs(l) * u^2) else slope * abs(sum(l * u)) + Mi * 0.5 * sum(abs(l) * u^2)
    data.frame(year = x, y = sum(l * pre$y), se = sqrt(sum(l^2 * pre$se^2)), bias = if (is.na(bias)) 0 else bias) }))
  line$ext <- line$year > max(W)
  cf <- line$y[line$year == wave]; obs <- means$y[means$year == wave]
  yr <- range(c(scale * (means$y - z * means$se), scale * (means$y + z * means$se), scale * cf)); pad <- gap_pad * diff(yr) * sign(obs - cf)
  gap <- data.frame(x = wave + 0.45, y = scale * cf, yend = scale * obs - pad)
  step <- min(c(diff(yrs), 1))
  p <- ggplot2::ggplot() +
    ggplot2::annotate("rect", xmin = min(W) - 0.5 * step, xmax = max(W) + 0.5 * step, ymin = -Inf, ymax = Inf, fill = col_window) +
    ggplot2::geom_vline(xintercept = onset - 0.5 * step, linetype = "dashed", colour = "grey55", linewidth = 0.35)
  if (bands) p <- p +
    ggplot2::geom_ribbon(data = line, ggplot2::aes(.data$year, ymin = scale * (.data$y - z * .data$se - .data$bias), ymax = scale * (.data$y + z * .data$se + .data$bias)), fill = col_fit, alpha = 0.16) +
    ggplot2::geom_ribbon(data = line, ggplot2::aes(.data$year, ymin = scale * (.data$y - z * .data$se), ymax = scale * (.data$y + z * .data$se)), fill = col_fit, alpha = 0.26) +
    ggplot2::geom_linerange(data = means, ggplot2::aes(.data$year, ymin = scale * (.data$y - z * .data$se), ymax = scale * (.data$y + z * .data$se)), colour = "grey45", linewidth = 0.35)
  p <- p +
    ggplot2::geom_line(data = line[!line$ext | line$year == max(W), ], ggplot2::aes(.data$year, scale * .data$y), colour = col_fit, linewidth = 0.6) +
    ggplot2::geom_line(data = line[line$year >= max(W), ], ggplot2::aes(.data$year, scale * .data$y), colour = col_fit, linewidth = 0.6, linetype = "dashed") +
    ggplot2::geom_segment(data = gap, ggplot2::aes(x = .data$x, xend = .data$x, y = .data$y, yend = .data$yend), colour = col_cf, linewidth = 0.4,
                          arrow = grid::arrow(type = "closed", length = grid::unit(0.1, "cm"), angle = 20), linejoin = "mitre") +
    ggplot2::geom_point(data = means, ggplot2::aes(.data$year, scale * .data$y, shape = .data$kind), colour = col_point, size = 2, fill = "white", stroke = 0.6) +
    ggplot2::annotate("point", x = wave, y = scale * cf, colour = col_fit, size = 2.2) +
    ggplot2::scale_shape_manual(values = c(pre = 16, post = 21), guide = "none") +
    ggplot2::annotate("text", x = wave + 0.7, y = scale * (cf + obs) / 2, label = formatC(scale * (obs - cf), format = "f", digits = digits, flag = "+"), hjust = 0, size = 3, colour = col_cf) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0.04, 0.22))) +
    ggplot2::labs(x = "Survey year", y = outcome) + theme_cdd()
  attr(p, "values") <- list(counterfactual = cf, observed = obs, gap = obs - cf, M = Mi, slope = slope, bias = line$bias[line$year == wave], se_fit = line$se[line$year == wave])
  p
}

#' Plot a set of estimates with sampling and bias-aware intervals
#'
#' A coefficient plot for estimates that differ by group, date, or
#' specification. Each estimate is a point with two vertical bars: a thick bar
#' for the sampling interval (`lower`, `higher`) and a thin bar for the
#' bias-aware interval (`honest_lower`, `honest_higher`). Use it for cohort
#' groups ([cdd_groups()]), for placebo dates next to the exposed surveys
#' ([cdd_placebo()], [cdd_popavg()]), or for a grid of specifications.
#'
#' @param x A data frame of estimates with columns `ate, lower, higher` and,
#'   for the thin bars, `honest_lower, honest_higher`; for example the rows
#'   returned by [cdd_groups()] or [cdd_popavg()], stacked with `rbind()`.
#' @param by Name of the column placed on the horizontal axis. A numeric
#'   column (survey year, number of surveys) gives a continuous axis; any
#'   other column gives a discrete one in the order of appearance.
#' @param series Optional name of a column that splits the estimates into
#'   series drawn side by side in shades of `col` (for example the exposed
#'   survey or the extrapolant).
#' @param open Optional name of a logical column; estimates for which it is
#'   `TRUE` are drawn in grey with open markers (for example placebo dates).
#' @param level Outcome level to plot (default: first).
#' @param scale Multiply effects by this (100 for percentage points).
#' @param honest Logical; draw the thin bias-aware bars.
#' @param ref Optional single-row data frame (for example the population
#'   estimate) drawn as a dashed line with a band for its sampling interval.
#' @param vline Optional position of a dashed vertical line (for example the
#'   onset on a year axis).
#' @param facet Optional name of a column that splits the estimates into
#'   panels drawn side by side on a common vertical scale, each with its own
#'   horizontal axis (for example one panel per specification that is varied).
#'   With `facet`, the `by` column is treated as discrete.
#' @param n Optional name of a column with sample sizes, appended to the
#'   labels of a discrete axis as a second line.
#' @param ncol Number of columns of panels.
#' @param xlab,ylab Axis labels.
#' @param col Base colour. Further series use lighter shades of it.
#' @param dodge Horizontal offset between series.
#' @return A ggplot object.
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' g <- cdd_groups(d, "natrace", onset = 2015, waves = 2016, H = 5, levels = 1)
#' plot_estimates(g, by = "group", scale = 100, ylab = "Effect (points)")
#' @export
plot_estimates <- function(x, by = "group", series = NULL, open = NULL, level = NULL, scale = 1, honest = TRUE, ref = NULL, vline = NULL,
                           facet = NULL, n = NULL, ncol = NULL, xlab = NULL, ylab = "Effect", col = "#00539B", dodge = 0.5) {
  d <- as.data.frame(x)
  miss <- setdiff(c(by, "ate", "lower", "higher", series, open, facet, n), names(d))
  if (length(miss)) stop("`x` lacks the column(s): ", paste(miss, collapse = ", "))
  if ("level" %in% names(d)) { if (is.null(level)) level <- d$level[1]; d <- d[d$level == level, ] }
  d <- d[!is.na(d$ate), ]
  honest <- honest && all(c("honest_lower", "honest_higher") %in% names(d))
  num <- is.numeric(d[[by]]) && is.null(facet) && is.null(n)
  lab <- as.character(d[[by]]); if (!is.null(n)) lab <- paste0(lab, "\nn = ", format(d[[n]], big.mark = ",", trim = TRUE))
  d$.x <- if (num) d[[by]] else factor(lab, levels = unique(lab))
  if (!is.null(facet)) d$.facet <- factor(d[[facet]], levels = unique(d[[facet]]))
  d$.s <- if (is.null(series)) "all" else factor(d[[series]], levels = unique(d[[series]]))
  d$.open <- if (is.null(open)) FALSE else as.logical(d[[open]])
  ns <- length(unique(d$.s))
  shades <- grDevices::colorRampPalette(c(col, "white"))(2 * ns + 1)[seq(1, by = 2, length.out = ns)]   # the base colour, then lighter shades of it
  d$.col <- ifelse(d$.open, "grey45", shades[as.integer(factor(d$.s))])
  d$.fill <- ifelse(d$.open, "white", ifelse(as.integer(factor(d$.s)) > 1, "white", d$.col))
  width <- if (ns > 1) dodge * (if (num) min(c(diff(sort(unique(d$.x))), 1)) else 1) else 0
  pos <- ggplot2::position_dodge(width = width)
  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$.x, y = scale * .data$ate, group = .data$.s)) + ggplot2::geom_blank()
  if (!is.null(ref)) {
    r <- as.data.frame(ref)[1, ]
    p <- p + ggplot2::annotate("rect", xmin = -Inf, xmax = Inf, ymin = scale * r$lower, ymax = scale * r$higher, fill = col, alpha = 0.10) +
      ggplot2::geom_hline(yintercept = scale * r$ate, colour = col, linewidth = 0.35, linetype = "dashed")
  }
  p <- p + ggplot2::geom_hline(yintercept = 0, colour = "grey55", linewidth = 0.35)
  if (!is.null(vline)) p <- p + ggplot2::geom_vline(xintercept = vline, colour = "grey55", linewidth = 0.35, linetype = "dashed")
  if (honest) p <- p + ggplot2::geom_linerange(ggplot2::aes(ymin = scale * .data$honest_lower, ymax = scale * .data$honest_higher, colour = .data$.col), position = pos, linewidth = 0.35)
  p <- p + ggplot2::geom_linerange(ggplot2::aes(ymin = scale * .data$lower, ymax = scale * .data$higher, colour = .data$.col), position = pos, linewidth = 1.1) +
    ggplot2::geom_point(ggplot2::aes(colour = .data$.col, fill = .data$.fill), position = pos, shape = 21, size = 2.1, stroke = 0.6) +
    ggplot2::scale_colour_identity() + ggplot2::scale_fill_identity() +
    ggplot2::labs(x = if (is.null(xlab)) by else xlab, y = ylab) + theme_cdd()
  if (!is.null(facet)) p <- p + ggplot2::facet_wrap(~.facet, scales = "free_x", ncol = ncol, nrow = if (is.null(ncol)) 1 else NULL)
  if (ns > 1) {   # a small key for the series, drawn with the same colours
    key <- data.frame(.s = factor(levels(d$.s), levels = levels(d$.s)), .col = shades, .fill = c(shades[1], rep("white", ns - 1)))
    p <- p + ggplot2::geom_point(data = key, ggplot2::aes(x = d$.x[1], y = scale * d$ate[1], shape = .data$.s), alpha = 0, inherit.aes = FALSE) +
      ggplot2::scale_shape_manual(NULL, values = rep(21, ns), guide = ggplot2::guide_legend(override.aes = list(alpha = 1, colour = key$.col, fill = key$.fill, size = 2.4, stroke = 0.7)))
  }
  p
}

#' Plot estimated mean squared error against the number of pre-event surveys
#'
#' @param bw Output of [cdd_bandwidth()].
#' @param level Outcome level.
#' @param scale Multiply the root mean squared error by this (100 for percentage points).
#' @param col Colour of the lines and markers.
#' @return A ggplot object with one line per extrapolant, the selected `H` marked.
#' @export
plot_bandwidth <- function(bw, level = NULL, scale = 1, col = "#00539B") {
  s <- bw$summary; if (is.null(level)) level <- s$level[1]
  s <- s[s$level == level, ]; s$order <- factor(s$order, labels = c("kernel mean", "local-linear fit")[sort(unique(s$order)) + 1])
  sel <- bw$selected[bw$selected$level == level, ]; sel$order <- factor(sel$order, levels = c(0, 1), labels = c("kernel mean", "local-linear fit"))
  ggplot2::ggplot(s, ggplot2::aes(.data$H, scale * sqrt(.data$risk), linetype = .data$order)) +
    ggplot2::geom_line(colour = col) + ggplot2::geom_point(colour = col, size = 1.6) +
    ggplot2::geom_point(data = sel, shape = 21, fill = "white", colour = col, size = 3, stroke = 0.7) +
    ggplot2::labs(x = "Number of pre-event surveys H", y = "Root estimated mean squared error", linetype = NULL) +
    theme_cdd() + ggplot2::theme(legend.position = "bottom")
}

#' Minimal theme used by the package plots
#' @param base_size Base font size.
#' @param base_family Font family (default system sans).
#' @return A ggplot2 theme.
#' @export
theme_cdd <- function(base_size = 10, base_family = "") {
  ggplot2::theme_classic(base_size = base_size, base_family = base_family) +
    ggplot2::theme(strip.background = ggplot2::element_blank(), strip.text = ggplot2::element_text(hjust = 0, face = "bold"),
                   panel.grid.major.y = ggplot2::element_line(colour = "grey92"), legend.position = "bottom")
}
