#' Age-group, cohort-aligned, and population-average effects
#'
#' Each group is estimated once with [cdd()] at the group's midpoint age with
#' the group's half-width as the age band, so the estimate is the group-
#' averaged effect. With `align = "onset"` groups are defined by age at the
#' onset of the event and the target age advances with the wave, so that the
#' same cohorts are followed across waves (the dynamic profile); with
#' `align = "interview"` groups are defined by age at interview (the age profile).
#'
#' @inheritParams cdd
#' @param groups A data frame with columns `label`, `mid`, `hw`. The default
#'   gives four groups 20-30, 30-44, 45-59, 60-74.
#' @param align `"onset"` or `"interview"`.
#' @param waves Vector of treated waves; defaults to `wave`.
#' @param ... Further arguments passed to [cdd()].
#' @return A data frame with one row per group, wave, and level, with the
#'   columns of a `cdd` object plus `group`, `wave`, `onset`, `align`.
#' @examples
#' data(gss_ferguson)
#' d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
#' g <- cdd_groups(d, "natrace", onset = 2015, waves = c(2016, 2018), H = 5, levels = 1)
#' g[, c("group", "wave", "age", "ate", "se")]
#' @export
cdd_groups <- function(data, outcome, onset, wave = NULL, waves = wave,
                       groups = data.frame(label = c("20-30", "30-44", "45-59", "60-74"), mid = c(25, 37, 52, 67), hw = c(5, 7, 7, 7)),
                       align = c("onset", "interview"), ...) {
  align <- match.arg(align)
  if (is.null(waves)) stop("give `wave` or `waves`")
  dots <- list(...); dots$b <- NULL; dots$ages <- NULL   # the group defines its own age band
  out <- list()
  for (w in waves) for (g in seq_len(nrow(groups))) {
    mid <- groups$mid[g] + if (align == "onset") (w - onset) else 0
    f <- try(do.call(cdd, c(list(data, outcome, onset = onset, wave = w, ages = mid, b = groups$hw[g]), dots)), silent = TRUE)
    if (inherits(f, "try-error")) { warning("group ", groups$label[g], " wave ", w, ": ", conditionMessage(attr(f, "condition"))); next }
    x <- as.data.frame(f); x$group <- groups$label[g]; x$wave <- w; x$onset <- onset; x$align <- align; x$k <- w - onset
    out[[length(out) + 1]] <- x
  }
  do.call(rbind, out)
}

#' Population-average effect
#'
#' Pools all respondents aged `lo` to `hi` into a single estimate (midpoint age
#' with half-width `(hi - lo)/2`).
#'
#' @inheritParams cdd
#' @param lo,hi Age range.
#' @param waves Treated waves; defaults to `wave`.
#' @param ... Further arguments passed to [cdd()].
#' @return A data frame with one row per wave and level.
#' @export
cdd_popavg <- function(data, outcome, onset, wave = NULL, waves = wave, lo = 20, hi = 70, ...) {
  if (is.null(waves)) stop("give `wave` or `waves`")
  dots <- list(...); dots$b <- NULL; dots$ages <- NULL
  out <- lapply(waves, function(w) {
    f <- try(do.call(cdd, c(list(data, outcome, onset = onset, wave = w, ages = (lo + hi) / 2, b = (hi - lo) / 2), dots)), silent = TRUE)
    if (inherits(f, "try-error")) { warning("popavg wave ", w, ": ", conditionMessage(attr(f, "condition"))); return(NULL) }
    x <- as.data.frame(f); x$wave <- w; x$onset <- onset; x$k <- w - onset; x$group <- paste0(lo, "-", hi); x
  })
  do.call(rbind, out)
}

#' Run the full design for one outcome
#'
#' Convenience wrapper that produces, for each treated wave, the population-
#' average effect, the single-year age profile, age-at-interview groups and
#' cohort-aligned groups, and the placebo estimates for each placebo date, in
#' one tidy data frame with a `type` column.
#'
#' @inheritParams cdd
#' @param waves Treated waves.
#' @param placebos List of `c(onset, wave)` placebo pairs (may be empty).
#' @param groups Group definition, see [cdd_groups()].
#' @param lo,hi Population-average age range.
#' @param profile Logical; estimate the single-year age profile.
#' @param b Age half-width for the single-year profile (groups use their own `hw`).
#' @param ... Further arguments passed to [cdd()].
#' @return A data frame with `type` in `popavg, main, group, cgroup, placebo,
#'   placebo_popavg` and columns `outcome, onset, wave, k, group`.
#' @export
cdd_design <- function(data, outcome, onset, waves, placebos = list(), ages = 20:70, b = 5,
                       groups = data.frame(label = c("20-30", "30-44", "45-59", "60-74"), mid = c(25, 37, 52, 67), hw = c(5, 7, 7, 7)),
                       lo = 20, hi = 70, profile = TRUE, ...) {
  tag <- function(x, type, group = NA) { if (is.null(x) || nrow(x) == 0) return(NULL); x$type <- type; if (!"group" %in% names(x)) x$group <- group; x$outcome <- outcome; x }
  out <- list()
  for (w in waves) {
    out[[length(out) + 1]] <- tag(cdd_popavg(data, outcome, onset, waves = w, lo = lo, hi = hi, ...), "popavg")
    if (profile) { f <- as.data.frame(cdd(data, outcome, onset, w, ages = ages, b = b, ...)); f$wave <- w; f$onset <- onset; f$k <- w - onset; out[[length(out) + 1]] <- tag(f, "main") }
    out[[length(out) + 1]] <- tag(cdd_groups(data, outcome, onset, waves = w, groups = groups, align = "interview", ...), "group")
    out[[length(out) + 1]] <- tag(cdd_groups(data, outcome, onset, waves = w, groups = groups, align = "onset", ...), "cgroup")
  }
  for (p in placebos) {
    out[[length(out) + 1]] <- tag(cdd_popavg(data, outcome, p[1], waves = p[2], lo = lo, hi = hi, ...), "placebo_popavg")
    if (profile) { f <- try(as.data.frame(cdd(data, outcome, p[1], p[2], ages = ages, b = b, ...)), silent = TRUE); if (!inherits(f, "try-error")) { f$wave <- p[2]; f$onset <- p[1]; f$k <- p[2] - p[1]; out[[length(out) + 1]] <- tag(f, "placebo") } }
    out[[length(out) + 1]] <- tag(cdd_groups(data, outcome, p[1], waves = p[2], groups = groups, align = "onset", ...), "placebo_cgroup")
  }
  out <- Filter(Negate(is.null), out)
  cols <- Reduce(union, lapply(out, names))
  out <- lapply(out, function(x) { for (cc in setdiff(cols, names(x))) x[[cc]] <- NA; x[cols] })
  res <- do.call(rbind, out); rownames(res) <- NULL
  res
}
