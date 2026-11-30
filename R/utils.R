## Internal helpers --------------------------------------------------------

## weighted mean that tolerates NA
wmean <- function(x, w) {
  ok <- !is.na(x) & !is.na(w)
  sum(x[ok] * w[ok]) / sum(w[ok])
}

## build a formula string from a response and right-hand-side terms
rhs_formula <- function(lhs, terms, env = parent.frame()) {
  if (length(terms) == 0) return(stats::as.formula(paste(lhs, "~ 1"), env = env))
  stats::as.formula(paste(lhs, "~", paste(terms, collapse = " + ")), env = env)
}

## variables referenced in a vector of formula terms such as "factor(race)"
term_vars <- function(terms) {
  if (length(terms) == 0) return(character(0))
  all.vars(stats::as.formula(paste("~", paste(terms, collapse = "+"))))
}

## Vectorised weighted permutation test of a mean difference.
## Labels are permuted; the statistic is the weighted mean difference; the
## interval inverts the permutation quantiles (quantile shift).
weighted_perm_test <- function(xA, xB, wA, wB, conf = 0.95, R = 2000) {
  okA <- stats::complete.cases(xA, wA); okB <- stats::complete.cases(xB, wB)
  xA <- xA[okA]; wA <- wA[okA]; xB <- xB[okB]; wB <- wB[okB]
  obs <- wmean(xA, wA) - wmean(xB, wB)
  x <- c(xA, xB); w <- c(wA, wB); xw <- x * w
  n <- length(x); nA <- length(xA)
  if (nA == 0 || n - nA == 0) return(list(diff = obs, p = NA_real_, lower = NA_real_, upper = NA_real_))
  idx <- replicate(R, sample.int(n, nA))
  sAx <- colSums(matrix(xw[idx], nrow = nA)); sAw <- colSums(matrix(w[idx], nrow = nA))
  perm <- sAx / sAw - (sum(xw) - sAx) / (sum(w) - sAw)
  qlo <- stats::quantile(perm, (1 - conf) / 2, names = FALSE)
  qhi <- stats::quantile(perm, 1 - (1 - conf) / 2, names = FALSE)
  list(diff = obs, p = (1 + sum(abs(perm) >= abs(obs))) / (R + 1),
       lower = obs - qhi, upper = obs - qlo)
}

## standardize the input data frame: returns a data.frame with .yr .age .w .cohort
prep_data <- function(data, outcome, year, age, weight, needed = character(0)) {
  for (v in c(outcome, year, age, weight, needed))
    if (!v %in% names(data)) stop("column '", v, "' not found in data", call. = FALSE)
  d <- as.data.frame(data)
  keep <- stats::complete.cases(d[, unique(c(outcome, year, age, weight, needed)), drop = FALSE])
  d <- d[keep, , drop = FALSE]
  d$.yr <- as.numeric(d[[year]]); d$.age <- as.numeric(d[[age]]); d$.w <- as.numeric(d[[weight]])
  d$.cohort <- d$.yr - d$.age
  d$.id <- seq_len(nrow(d))
  d
}
