# Closed-form mean squared error and optimal window in the evenly spread design

Evaluates the mean squared error of the two extrapolants in the evenly
spread design of the paper: errors with common variance `sigma2`, equal
weights, and `rho` comparison respondents per year spread evenly over a
window of `h` years that ends `k` years before the exposed survey. For
the kernel mean the bias is \\\beta (k + h/2)\\ plus a curvature term of
at most \\M \\(k + h/2)^2 + h^2/12\\/2\\, and the variance is
\\\sigma^2/(\rho h)\\. For the local-linear fit the worst-case bias is
\\M (k^2/2 + kh/2 + h^2/12)\\ and the variance is
\\(\sigma^2/\rho)(4/h + 12k/h^2 + 12k^2/h^3)\\. The variance of the
exposed mean is the same for both and is left out.

## Usage

``` r
cdd_risk_ideal(h, k = 0, beta, M, sigma2, rho)
```

## Arguments

- h:

  Vector of window lengths (years).

- k:

  Extrapolation distance (years).

- beta:

  Slope of the cohort trend at the target.

- M:

  Curvature bound.

- sigma2:

  Error variance.

- rho:

  Comparison respondents per year in the window.

## Value

A data frame with `h`, the two mean squared errors (`risk0`, `risk1`),
and their components. The attribute `"h_star"` holds the minimizing `h`
for each order over the grid supplied; the attribute `"h_foc"` holds the
solutions of the two first-order conditions (`NA` when `beta = 0` or
`M = 0`, where the optimal window is unbounded).

## Details

The optimal windows solve the first-order conditions \\h^4 (h^2 + 6kh +
6k^2) = 144\\\sigma^2 (h + 3k)/(\rho M^2)\\ (local-linear fit, worst
case) and \\h^2 (h + 2k) = 2\sigma^2/(\rho \beta^2)\\ (kernel mean,
linear trend). At \\k = 0\\ these give \\\\144\\\sigma^2/(\rho
M^2)\\^{1/5}\\ and \\\\2\sigma^2/(\rho \beta^2)\\^{1/3}\\.

## Examples

``` r
r <- cdd_risk_ideal(h = seq(2, 20, by = 0.5), k = 2, beta = 0.01, M = 0.002, sigma2 = 0.2, rho = 50)
attr(r, "h_star")
#> order0 order1 
#>    2.5   10.0 
attr(r, "h_foc")
#>   order0   order1 
#> 3.308498 9.878342 
```
