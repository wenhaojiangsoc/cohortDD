#' Plot an age profile of effects
#'
#' Black line: point estimates by age; grey ribbon: sampling interval; light
#' ribbon: bias-aware (honest) interval. Optionally overlays age-group
#' estimates as open circles with bars.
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
    p <- p + ggplot2::geom_errorbar(data = g, ggplot2::aes(x = .data$age, ymin = scale * .data$lower, ymax = scale * .data$higher), width = 0, colour = col_line) +
      ggplot2::geom_point(data = g, ggplot2::aes(x = .data$age, y = scale * .data$ate), shape = 21, fill = "white", colour = col_line, size = 2.2)
  }
  if (!is.null(facet)) p <- p + ggplot2::facet_wrap(stats::as.formula(paste("~", facet)))
  p + ggplot2::labs(x = "Age", y = ylab) + theme_cdd()
}

#' Plot the dynamic profile: effect by elapsed time, one line per cohort group
#'
#' @param groups Output of [cdd_groups()] with `align = "onset"` (has `k`, `group`).
#' @param level Outcome level.
#' @param focal Group label drawn in black with error bars; others in grey.
#' @param scale Multiply effects by this.
#' @param ylab Y-axis label.
#' @return A ggplot object.
#' @export
plot_dynamics <- function(groups, level = NULL, focal = "20-30", scale = 1, ylab = "Effect") {
  g <- as.data.frame(groups)
  if (is.null(level)) level <- g$level[1]
  g <- g[g$level == level & !is.na(g$ate), ]
  g$focal <- g$group == focal
  ggplot2::ggplot(g, ggplot2::aes(x = .data$k, y = scale * .data$ate, group = .data$group)) +
    ggplot2::geom_hline(yintercept = 0, linetype = "dotted") +
    ggplot2::geom_line(data = g[!g$focal, ], colour = "grey60") +
    ggplot2::geom_point(data = g[!g$focal, ], colour = "grey60", size = 1.4) +
    ggplot2::geom_errorbar(data = g[g$focal, ], ggplot2::aes(ymin = scale * .data$lower, ymax = scale * .data$higher), width = 0.3, colour = "black") +
    ggplot2::geom_line(data = g[g$focal, ], colour = "black") +
    ggplot2::geom_point(data = g[g$focal, ], colour = "black", size = 2) +
    ggplot2::labs(x = "Years since onset", y = ylab) + theme_cdd()
}

#' Plot the design at the aggregate level
#'
#' Wave means of the outcome for a given age range, the kernel-weighted
#' local-linear fit through the `H` pre-shock waves, its dotted extrapolation
#' to the treated wave, the extrapolated counterfactual (a grey filled circle),
#' and the gap between it and the observed mean (a double-headed arrow whose
#' heads stop at the edges of the two points, labeled with its value). Observed means are filled before the shock
#' and open after.
#'
#' @inheritParams cdd
#' @param lo,hi Age range of respondents to pool.
#' @param from First wave to display.
#' @param level Level of a categorical outcome to plot as a share (`NULL` for continuous).
#' @param scale Multiply by this.
#' @param col_fit Colour of the fit and its extrapolation.
#' @param col_window Fill of the pre-shock window.
#' @param col_cf Colour of the counterfactual point and the gap arrow.
#' @param col_point Colour of the survey means (filled before the onset, open after).
#' @param digits Digits for the gap label.
#' @param gap_pad Fraction of the vertical range by which the double-headed gap
#'   arrow is shortened at each end, so that its heads sit on the edges of the
#'   two points rather than inside them.
#' @return A ggplot object.
#' @export
plot_design <- function(data, outcome, onset, wave, H = 5, lo = 20, hi = 70, from = NULL, level = NULL, scale = 1,
                        kernel = "triangular", year = "year", age = "age", weight = "weight",
                        col_fit = "#00539B", col_window = "#E3ECF5", col_cf = "grey45", col_point = col_fit, digits = 1, gap_pad = 0.025) {
  d <- prep_data(data, outcome, year, age, weight)
  d <- d[d$.age >= lo & d$.age <= hi, ]
  d$.y <- if (is.null(level)) d[[outcome]] else as.numeric(d[[outcome]] == level)
  if (!is.null(from)) d <- d[d$.yr >= from, ]
  yrs <- sort(unique(d$.yr))
  means <- data.frame(year = yrs, y = sapply(yrs, function(t) wmean(d$.y[d$.yr == t], d$.w[d$.yr == t])))
  means$kind <- ifelse(means$year >= onset, "post", "pre")
  W <- rev(sort(yrs[yrs < onset]))[seq_len(H)]
  kw <- wave_weights(W, kernel)
  pre <- means[means$year %in% W, ]; pre$kw <- kw[as.character(pre$year)]
  fit <- stats::lm(y ~ year, data = pre, weights = pre$kw)
  line <- data.frame(year = seq(min(W), wave, by = 0.5)); line$y <- stats::predict(fit, line); line$ext <- line$year > max(W)
  cf <- stats::predict(fit, data.frame(year = wave)); obs <- means$y[means$year == wave]
  yr <- range(c(scale * means$y, scale * cf)); pad <- gap_pad * diff(yr) * sign(obs - cf)
  gap <- data.frame(x = wave, y = scale * cf + pad, yend = scale * obs - pad)
  pts <- rbind(means, data.frame(year = wave, y = cf, kind = "cf"))   # one point layer, so all markers share size and stroke
  ggplot2::ggplot() +
    ggplot2::annotate("rect", xmin = min(W) - 0.5, xmax = max(W) + 0.5, ymin = -Inf, ymax = Inf, fill = col_window) +
    ggplot2::geom_vline(xintercept = onset, linetype = "dashed", colour = "grey60", linewidth = 0.35) +
    ggplot2::geom_line(data = line[!line$ext, ], ggplot2::aes(.data$year, scale * .data$y), colour = col_fit, linewidth = 0.6) +
    ggplot2::geom_line(data = line[line$ext, ], ggplot2::aes(.data$year, scale * .data$y), colour = col_fit, linewidth = 0.6, linetype = "dotted") +
    ggplot2::geom_segment(data = gap, ggplot2::aes(x = .data$x, xend = .data$x, y = .data$y, yend = .data$yend), colour = col_cf, linewidth = 0.4,
                          arrow = grid::arrow(ends = "both", type = "closed", length = grid::unit(0.1, "cm"), angle = 20), linejoin = "mitre") +
    ggplot2::geom_point(data = pts, ggplot2::aes(.data$year, scale * .data$y, shape = .data$kind, colour = .data$kind), size = 2, fill = "white", stroke = 0.6) +
    ggplot2::scale_shape_manual(values = c(pre = 16, post = 21, cf = 16), guide = "none") +
    ggplot2::scale_colour_manual(values = c(pre = col_point, post = col_point, cf = col_cf), guide = "none") +
    ggplot2::annotate("text", x = wave + 0.7, y = scale * (cf + obs) / 2, label = formatC(scale * (obs - cf), format = "f", digits = digits, flag = "+"), hjust = 0, size = 3, colour = "grey25") +
    ggplot2::labs(x = "Survey year", y = outcome) + theme_cdd()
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
#' @param xlab,ylab Axis labels.
#' @param col Base colour. Further series use lighter shades of it.
#' @param dodge Horizontal offset between series.
#' @return A ggplot object.
#' @examples
#' data(gss_culture)
#' g <- cdd_groups(gss_culture, "homosex", onset = 1992, waves = 1993, H = 5, levels = 1)
#' plot_estimates(g, by = "group", scale = 100, ylab = "Effect (points)")
#' @export
plot_estimates <- function(x, by = "group", series = NULL, open = NULL, level = NULL, scale = 1, honest = TRUE, ref = NULL, vline = NULL,
                           xlab = NULL, ylab = "Effect", col = "#00539B", dodge = 0.5) {
  d <- as.data.frame(x)
  miss <- setdiff(c(by, "ate", "lower", "higher", series, open), names(d))
  if (length(miss)) stop("`x` lacks the column(s): ", paste(miss, collapse = ", "))
  if ("level" %in% names(d)) { if (is.null(level)) level <- d$level[1]; d <- d[d$level == level, ] }
  d <- d[!is.na(d$ate), ]
  honest <- honest && all(c("honest_lower", "honest_higher") %in% names(d))
  num <- is.numeric(d[[by]])
  d$.x <- if (num) d[[by]] else factor(d[[by]], levels = unique(d[[by]]))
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
  if (ns > 1) {   # a small key for the series, drawn with the same colours
    key <- data.frame(.s = factor(levels(d$.s), levels = levels(d$.s)), .col = shades, .fill = c(shades[1], rep("white", ns - 1)))
    p <- p + ggplot2::geom_point(data = key, ggplot2::aes(x = d$.x[1], y = scale * d$ate[1], shape = .data$.s), alpha = 0, inherit.aes = FALSE) +
      ggplot2::scale_shape_manual(NULL, values = rep(21, ns), guide = ggplot2::guide_legend(override.aes = list(alpha = 1, colour = key$.col, fill = key$.fill, size = 2.4, stroke = 0.7)))
  }
  p
}

#' Plot estimated mean squared error against the number of pre-shock surveys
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
    ggplot2::labs(x = "Number of pre-shock surveys H", y = "Root estimated mean squared error", linetype = NULL) +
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
