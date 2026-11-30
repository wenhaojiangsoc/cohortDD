# Breakdown curvature

The smallest curvature bound `M` at which the bias-aware interval first
covers zero, `M0 = max(0, (|ate| - z se) / bb)`. A conclusion that an
effect is nonzero tolerates curvature up to `M0`.

## Usage

``` r
cdd_breakdown(x, conf = 0.95)
```

## Arguments

- x:

  A `cdd` object.

- conf:

  Confidence level.

## Value

`x` with a column `M0`.
