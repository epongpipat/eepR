# check_data

Check a set of variables in a data frame for missing data, univariate
outliers, and multivariate outliers, returning a row-level table of
binary flags (`0`/`1`) and summary counts. Outlier detection is powered
by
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
```

## Arguments

- data:

  A `data.frame` (or tibble) to check.

- vars:

  Optional character vector of column names in `data` to check. If
  `NULL` (default), all columns in `data` except `id_col` are checked.

- id_col:

  Optional character vector of identifier column name(s) in `data`
  (e.g., `"sub"` or `c("sub", "ses")`) to include in the output table
  when `keep_all = FALSE`. Default is `NULL`.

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

  Logical. If `FALSE` (default), returns only `id_col` (if provided) and
  the generated check columns. If `TRUE`, returns all original columns
  of `data` followed by the generated check columns.

## Value

A `data.frame` (or `tibble` if `data` is a `tibble`) with the same row
count and row order as `data`, containing `<var>_missing`,
`<var>_outlier_uni` (for numeric variables), and final summary columns
`n_missing`, `n_outliers_uni`, `outlier_mv`, and `any_flag`.

## Details

For each row in `data`, `check_data()` evaluates:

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

    - `any_flag`: binary flag (`1L` if `n_missing > 0`,
      `n_outliers_uni > 0`, or `outlier_mv == 1`; `0L` otherwise).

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
#>    n_outliers_uni outlier_mv any_flag
#> 1               0          0        0
#> 2               0          0        0
#> 3               0          0        0
#> 4               0          0        0
#> 5               0          0        0
#> 6               0          0        0
#> 7               0          0        0
#> 8               0          0        0
#> 9               0          0        0
#> 10              0          0        0
#> 11              0          0        0
#> 12              0          0        0
#> 13              0          0        0
#> 14              0          0        0
#> 15              0          0        0
#> 16              0          0        0
#> 17              0          0        0
#> 18              0          0        0
#> 19              1          1        1
#> 20              1          1        1

# Filter to rows with no missing data or outliers
clean_df <- df[flags$any_flag == 0L, ]

# Or keep all original columns alongside the check flags
check_data(df, vars = c("x", "y"), id_col = "id", keep_all = TRUE)
#>     id         x        y grp x_missing x_outlier_uni y_missing y_outlier_uni
#> 1  s01 11.370958 45.11907   A         0             0         0             0
#> 2  s02  9.435302 52.64023   B         0             0         0             0
#> 3  s03 10.363128 49.38672   A         0             0         0             0
#> 4  s04 10.632863 46.43738   B         0             0         0             0
#> 5  s05 10.404268 49.65617   A         0             0         0             0
#> 6  s06  9.893875 52.42935   B         0             0         0             0
#> 7  s07 11.511522 53.79039   A         0             0         0             0
#> 8  s08  9.905341 49.13906   B         0             0         0             0
#> 9  s09 12.018424 49.48546   A         0             0         0             0
#> 10 s10  9.937286 46.47367   B         0             0         0             0
#> 11 s11 11.304870 50.92019   A         0             0         0             0
#> 12 s12 12.286645 48.72001   B         0             0         0             0
#> 13 s13  8.611139 50.91090   A         0             0         0             0
#> 14 s14  9.721211 51.40967   B         0             0         0             0
#> 15 s15  9.866679 52.07021   A         0             0         0             0
#> 16 s16 10.635950 48.78215   B         0             0         0             0
#> 17 s17  9.715747 51.00991   A         0             0         0             0
#> 18 s18  7.343545 50.00000   B         0             0         0             0
#> 19 s19 30.000000 50.00000   A         0             1         0             0
#> 20 s20        NA 90.00000   B         1            NA         0             1
#>    n_missing n_outliers_uni outlier_mv any_flag
#> 1          0              0          0        0
#> 2          0              0          0        0
#> 3          0              0          0        0
#> 4          0              0          0        0
#> 5          0              0          0        0
#> 6          0              0          0        0
#> 7          0              0          0        0
#> 8          0              0          0        0
#> 9          0              0          0        0
#> 10         0              0          0        0
#> 11         0              0          0        0
#> 12         0              0          0        0
#> 13         0              0          0        0
#> 14         0              0          0        0
#> 15         0              0          0        0
#> 16         0              0          0        0
#> 17         0              0          0        0
#> 18         0              0          0        0
#> 19         0              1          1        1
#> 20         1              1          1        1
```
