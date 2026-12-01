#' Kernel functions over wave rank
#'
#' The design applies the kernel to the rank of a pre-event wave rather than
#' to its calendar distance, because survey waves are unequally spaced. The
#' `r`-th most recent of `H` waves is evaluated at `x = (r - 1)/H` (offset by
#' 0.001 so that the most recent wave is strictly inside the support), so the
#' most recent wave receives the largest weight and no wave receives zero.
#'
#' @param kernel One of `"triangular"`, `"rectangular"`, `"epanechnikov"`,
#'   `"gaussian"` (a Gaussian density truncated at 1). Legacy aliases
#'   `"triangle"` and `"uniform"` are accepted.
#' @return A function of `x` returning kernel values on `|x| <= 1`.
#' @examples
#' cdd_kernel("triangular")(c(0, 0.5, 1))
#' @export
cdd_kernel <- function(kernel = c("triangular", "rectangular", "epanechnikov", "gaussian")) {
  kernel <- match.arg(tolower(kernel[1]), c("triangular", "rectangular", "epanechnikov", "gaussian", "triangle", "uniform"))
  switch(kernel,
    triangular = , triangle = function(x) (1 - abs(x)) * (abs(x) <= 1),
    rectangular = , uniform = function(x) as.numeric(abs(x) <= 1),
    epanechnikov = function(x) (3 / 4 * (1 - x^2)) * (abs(x) <= 1),
    gaussian = function(x) (exp(-x^2 / 2) / sqrt(2 * pi)) * (abs(x) <= 1))
}

#' Wave weights from a kernel applied to wave rank
#'
#' @param waves Numeric vector of the pre-event waves to be used (any order).
#' @param kernel Kernel name, see [cdd_kernel()].
#' @return Named numeric vector of kernel weights, names are the waves, most
#'   recent wave first. Weights are unnormalized; [cdd()] rescales them so the
#'   survey-weight total of the comparison sample is preserved.
#' @examples
#' wave_weights(c(1998, 2000, 2002, 2004, 2006), "triangular")
#' @export
wave_weights <- function(waves, kernel = "triangular") {
  waves <- sort(unique(waves), decreasing = TRUE)
  H <- length(waves)
  K <- cdd_kernel(kernel)
  x <- seq(0.001, 1, by = 1 / H)[seq_len(H)]
  stats::setNames(K(x), waves)
}
