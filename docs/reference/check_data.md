# check_data

Check a set of variables in a data frame for missing data, univariate
outliers, and multivariate outliers. Mimicking
[`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html),
`check_data()` returns a logical vector (`TRUE` when a row has missing
data or any outlier) with the full row-level binary flag table stored in
`attr(x, "data")` (accessible via
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) or
[`tibble::as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html)).
Outlier detection is powered by
[`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html),
and missing numeric values are temporarily imputed via
[`mice::mice()`](https://amices.org/mice/reference/mice.html) prior to
multivariate outlier detection.

## Usage

``` r
check_data(
  data,
  vars = NULL,
  id_col = NULL,
  univariate_method = "zscore_robust",
  univariate_threshold = NULL,
  multivariate_method = "mahalanobis",
  multivariate_threshold = NULL,
  impute_m = 5L,
  impute_seed = 123L,
  keep_all = FALSE
)

# S3 method for class 'check_data'
print(x, n = 20, ...)

# S3 method for class 'check_data'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)

# S3 method for class 'check_data'
as_tibble(x, ...)
```

## Arguments

- data:

  A `data.frame` (or tibble) to check.

- vars:

  Optional character vector of column names in `data` to check. If
  `NULL` (default), all columns in `data` except `id_col` are checked.

- id_col:

  Optional character vector of identifier column name(s) in `data`
  (e.g., `"sub"` or `c("sub", "ses")`) to include in the flag table when
  `keep_all = FALSE`. Default is `NULL`.

- univariate_method:

  Character vector of univariate outlier method(s) supported by
  [`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html):
  any subset of
  `c("zscore_robust", "zscore", "iqr", "ci", "hdi", "eti", "bci")`. Set
  to `NULL` or `"none"` to skip univariate outlier detection. Default is
  `"zscore_robust"`.

- univariate_threshold:

  Optional threshold passed to
  [`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html)
  for univariate outlier detection (`NULL` uses `performance` defaults;
  otherwise a single finite number or named list).

- multivariate_method:

  Character vector of multivariate outlier method(s) supported by
  [`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html):
  any subset of
  `c("mahalanobis", "mahalanobis_robust", "mcd", "ics", "optics", "lof")`.
  Set to `NULL` or `"none"` to skip multivariate outlier detection.
  Default is `"mahalanobis"`.

- multivariate_threshold:

  Optional threshold passed to
  [`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html)
  for multivariate outlier detection (`NULL` uses `performance`
  defaults; otherwise a single finite number or named list).

- impute_m:

  Positive integer specifying the number of temporary multiple
  imputations for
  [`mice::mice()`](https://amices.org/mice/reference/mice.html) when
  numeric variables contain missing values prior to multivariate outlier
  detection. Default is `5L`.

- impute_seed:

  Optional single integer seed passed to
  [`mice::mice()`](https://amices.org/mice/reference/mice.html) for
  reproducible temporary imputation (set to `NULL` for unseeded).
  Default is `123L`.

- keep_all:

  Logical. If `FALSE` (default), the flag table includes only `id_col`
  (if provided) and the generated check columns. If `TRUE`, the flag
  table includes all original columns of `data` followed by the
  generated check columns.

- x:

  A `"check_data"` object returned by `check_data()`.

- n:

  Maximum number of flagged rows to display. Default is `20` (use `Inf`
  to show all flagged rows).

- ...:

  Additional arguments passed to underlying methods.

- row.names:

  Passed to
  [`base::as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).

- optional:

  Passed to
  [`base::as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).

## Value

A logical vector of class `c("check_data", "logical")` with length
`nrow(data)` (`TRUE` where `check_data == 1L`, `FALSE` otherwise). The
full binary flag table (`<var>_missing`, `<var>_outlier_uni`,
`n_missing`, `n_outliers_uni`, `outlier_mv`, `check_data`) is stored in
`attr(x, "data")` and returned by `as.data.frame(x)` or
`tibble::as_tibble(x)`.

Invisibly returns `x` (for
[`print()`](https://rdrr.io/r/base/print.html)).

For [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), the
binary flag table as a `data.frame`.

For `as_tibble()`, the binary flag table as a `tibble`.

## Details

For each row in `data`, `check_data()` computes a binary (`0`/`1`) flag
table stored in `attr(x, "data")`:

1.  **Missing data** (`<var>_missing` for every variable in `vars`):
    `1L` if the value is `NA` (or `NaN`), `0L` otherwise.

2.  **Univariate outliers** (`<var>_outlier_uni` for each numeric
    variable in `vars`): computed per variable using
    [`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html)
    with `univariate_method` and `univariate_threshold`. Values are `1L`
    (outlier), `0L` (not an outlier), or `NA_integer_` when the cell is
    missing or non-finite (`Inf`/`-Inf`).

3.  **Multivariate outliers** (`outlier_mv` jointly across all numeric
    variables in `vars` with at least one finite value, when at least 2
    such variables exist): if any numeric values are missing or
    non-finite, they are temporarily imputed using
    [`mice::mice()`](https://amices.org/mice/reference/mice.html)
    (`m = impute_m`, `printFlag = FALSE`, `seed = impute_seed`) without
    modifying `data`.
    [`performance::check_outliers()`](https://easystats.github.io/performance/reference/check_outliers.html)
    is run on each imputed dataset and a row is flagged (`1L`) if
    detected as a multivariate outlier in at least half (`>= 0.5`) of
    the `impute_m` datasets (`0L` otherwise). Rows where all numeric
    variables are missing/non-finite receive `NA_integer_` for
    `outlier_mv`.

4.  **Summary columns** appended at the end of the table:

    - `n_missing`: count of missing variables in `vars` for that row.

    - `n_outliers_uni`: count of numeric variables in `vars` flagged as
      univariate outliers for that row (`NA_integer_` if skipped or no
      numeric variables).

    - `outlier_mv`: binary multivariate outlier flag (`0L`/`1L`, or
      `NA_integer_` if skipped, failed, or all numeric variables are
      missing).

    - `check_data`: binary flag (`1L` if `n_missing > 0`,
      `n_outliers_uni > 0`, or `outlier_mv == 1`; `0L` otherwise).

Because the returned object is a logical vector
(`class = c("check_data", "logical")`), base functions such as
[`base::which()`](https://rdrr.io/r/base/which.html),
[`sum()`](https://rdrr.io/r/base/sum.html),
[`mean()`](https://rdrr.io/r/base/mean.html), and logical subsetting
(`df[!flags, ]`) work natively without masking
[`base::which()`](https://rdrr.io/r/base/which.html).

Printing a `"check_data"` object displays a concise summary including
the percentage of rows flagged (`> 0`) for each generated column and a
table of all flagged rows (`check_data == 1L`), listing missing
variables and variable-level outlier values tagged with `(uni)`, `(mv)`,
or `(uni, mv)`. Use
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) or
[`tibble::as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html)
to extract the full binary flag table.

## Examples

``` r
set.seed(42)
df <- data.frame(
  id = paste0("s", sprintf("%02d", 1:20)),
  x = c(rnorm(18, 10, 1), 30, NA),
  y = c(rnorm(17, 50, 2), 50, 50, 90),
  grp = rep(c("A", "B"), 10)
)

flags <- check_data(df, vars = c("x", "y", "grp"), id_col = "id")
flags
#> 
#> === check_data Summary ===
#> Rows: 20 | Variables checked: 3 (x, y, grp) | Flagged rows: 2 (10.0%)
#> Methods: univariate = zscore_robust | multivariate = mahalanobis (mice m = 5)
#> 
#> Column summary (% of rows > 0):
#>  column         n pct  
#>  x_missing      1 5.0% 
#>  x_outlier_uni  1 5.0% 
#>  y_missing      0 0.0% 
#>  y_outlier_uni  1 5.0% 
#>  grp_missing    0 0.0% 
#>  n_missing      1 5.0% 
#>  n_outliers_uni 2 10.0%
#>  outlier_mv     2 10.0%
#>  check_data     2 10.0%
#> 
#> Flagged rows (check_data == 1):
#>  row id  missing outlier_values               
#>  19  s19 -       x = 30 (uni, mv), y = 50 (mv)
#>  20  s20 x       x = NA (mv), y = 90 (uni, mv)
#> 

# Native base::which() and logical subsetting
which(flags)
#> [1] 19 20
clean_df <- df[!flags, ]

# Extract the full binary flag table
as.data.frame(flags)
#>     id x_missing x_outlier_uni y_missing y_outlier_uni grp_missing n_missing
#> 1  s01         0             0         0             0           0         0
#> 2  s02         0             0         0             0           0         0
#> 3  s03         0             0         0             0           0         0
#> 4  s04         0             0         0             0           0         0
#> 5  s05         0             0         0             0           0         0
#> 6  s06         0             0         0             0           0         0
#> 7  s07         0             0         0             0           0         0
#> 8  s08         0             0         0             0           0         0
#> 9  s09         0             0         0             0           0         0
#> 10 s10         0             0         0             0           0         0
#> 11 s11         0             0         0             0           0         0
#> 12 s12         0             0         0             0           0         0
#> 13 s13         0             0         0             0           0         0
#> 14 s14         0             0         0             0           0         0
#> 15 s15         0             0         0             0           0         0
#> 16 s16         0             0         0             0           0         0
#> 17 s17         0             0         0             0           0         0
#> 18 s18         0             0         0             0           0         0
#> 19 s19         0             1         0             0           0         0
#> 20 s20         1            NA         0             1           0         1
#>    n_outliers_uni outlier_mv check_data
#> 1               0          0          0
#> 2               0          0          0
#> 3               0          0          0
#> 4               0          0          0
#> 5               0          0          0
#> 6               0          0          0
#> 7               0          0          0
#> 8               0          0          0
#> 9               0          0          0
#> 10              0          0          0
#> 11              0          0          0
#> 12              0          0          0
#> 13              0          0          0
#> 14              0          0          0
#> 15              0          0          0
#> 16              0          0          0
#> 17              0          0          0
#> 18              0          0          0
#> 19              1          1          1
#> 20              1          1          1
```
