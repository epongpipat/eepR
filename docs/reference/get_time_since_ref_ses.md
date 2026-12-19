# get_time_since_ref_ses

Calculate elapsed time (in years, months, and/or days) for each session
relative to a specified reference session, using session dates and/or
participant ages.

## Usage

``` r
get_time_since_ref_ses(
  data,
  ref_ses,
  sub_col = "sub",
  ses_col = "ses",
  date_col = "date",
  age_col = "age",
  by = c("auto", "date", "age"),
  units = c("years", "months", "days"),
  keep_all = TRUE
)
```

## Arguments

- data:

  A `data.frame` (or tibble) containing longitudinal participant session
  data.

- ref_ses:

  Scalar value specifying the reference session in `ses_col` (e.g.,
  `"M03"`, `"baseline"`, `"ses-01"`). Used in the output column names as
  `time_since_<ref_ses>_<unit>`.

- sub_col:

  Character string specifying the participant ID column name. Default is
  `"sub"`.

- ses_col:

  Character string specifying the session column name. Default is
  `"ses"`.

- date_col:

  Character string (or `NULL`) specifying the date column name. Default
  is `"date"`. Accepts `Date`, `POSIXt`, or character/factor ISO-8601
  dates.

- age_col:

  Character string (or `NULL`) specifying the numeric age column name
  (in years). Default is `"age"`.

- by:

  Character string specifying how to compute time intervals for the
  entire `data.frame`: `"auto"` (default; use `date_col` when available
  and populated, otherwise fall back to `age_col` for the whole
  `data.frame` without mixing sources), `"date"` (use `date_col` only),
  or `"age"` (use `age_col` only).

- units:

  Character vector of time units to compute. Any non-empty subset of
  `c("years", "months", "days")`. Default is
  `c("years", "months", "days")`.

- keep_all:

  Logical. If `TRUE` (default), returns all original columns in `data`
  along with the new `time_since_<ref_ses>_*` columns. If `FALSE`,
  returns only `sub_col`, `ses_col`, and the new
  `time_since_<ref_ses>_*` columns.

## Value

A `data.frame` (preserving the input class, row count, and row order)
containing the calculated `time_since_<ref_ses>_years`,
`time_since_<ref_ses>_months`, and/or `time_since_<ref_ses>_days`
columns.

## Details

For each participant (`sub_col`), the function identifies the reference
session (`ref_ses`) in `ses_col` and computes signed time intervals from
that reference session to every session in `data` (negative values
indicate sessions occurring prior to `ref_ses`, zero at `ref_ses`, and
positive values after `ref_ses`).

When computing intervals from dates (`date_col`), exact duration units
from `lubridate` are used:

- `years`: `lubridate::interval(ref_date, date) / lubridate::dyears(1)`

- `months`:
  `lubridate::interval(ref_date, date) / lubridate::dmonths(1)`

- `days`: `lubridate::interval(ref_date, date) / lubridate::ddays(1)`

When computing intervals from ages (`age_col`, assumed to be in years),
the equivalent conversion factors are used (`years = age - ref_age`,
`months = (age - ref_age) * 12`, `days = (age - ref_age) * 365.25`),
matching `lubridate`'s duration definitions
(`dyears(1) / dmonths(1) == 12` and `dyears(1) / ddays(1) == 365.25`).

With `by = "auto"` (default), a single source is selected for the entire
`data.frame` (date and age inputs are never mixed): `date_col` is used
whenever it is present and yields at least one non-`NA` interval;
otherwise, the function falls back to `age_col` for the entire
`data.frame` (if present).

## Examples

``` r
df <- data.frame(
  sub = c("s1", "s1", "s1", "s2", "s2"),
  ses = c("BL", "M03", "M06", "BL", "M03"),
  date = as.Date(c("2020-01-01", "2020-04-01", "2020-07-01", "2020-02-01", NA)),
  age = c(25.0, 25.25, 25.5, 30.0, 30.25)
)

# Default: uses date for the entire data.frame (missing dates remain NA)
get_time_since_ref_ses(df, ref_ses = "M03")
#>   sub ses       date   age time_since_M03_years time_since_M03_months
#> 1  s1  BL 2020-01-01 25.00           -0.2491444             -2.989733
#> 2  s1 M03 2020-04-01 25.25            0.0000000              0.000000
#> 3  s1 M06 2020-07-01 25.50            0.2491444              2.989733
#> 4  s2  BL 2020-02-01 30.00                   NA                    NA
#> 5  s2 M03       <NA> 30.25                   NA                    NA
#>   time_since_M03_days
#> 1                 -91
#> 2                   0
#> 3                  91
#> 4                  NA
#> 5                  NA

# Return only sub, ses, and the new time_since_* columns
get_time_since_ref_ses(df, ref_ses = "M03", keep_all = FALSE)
#>   sub ses time_since_M03_years time_since_M03_months time_since_M03_days
#> 1  s1  BL           -0.2491444             -2.989733                 -91
#> 2  s1 M03            0.0000000              0.000000                   0
#> 3  s1 M06            0.2491444              2.989733                  91
#> 4  s2  BL                   NA                    NA                  NA
#> 5  s2 M03                   NA                    NA                  NA

# Use age for the entire data.frame
get_time_since_ref_ses(df, ref_ses = "M03", by = "age")
#>   sub ses       date   age time_since_M03_years time_since_M03_months
#> 1  s1  BL 2020-01-01 25.00                -0.25                    -3
#> 2  s1 M03 2020-04-01 25.25                 0.00                     0
#> 3  s1 M06 2020-07-01 25.50                 0.25                     3
#> 4  s2  BL 2020-02-01 30.00                -0.25                    -3
#> 5  s2 M03       <NA> 30.25                 0.00                     0
#>   time_since_M03_days
#> 1            -91.3125
#> 2              0.0000
#> 3             91.3125
#> 4            -91.3125
#> 5              0.0000

# Use age automatically when date column is absent, with custom column names
df_custom <- data.frame(
  id = c("s1", "s1"),
  visit = c("V1", "V2"),
  age_yrs = c(40.0, 41.5)
)
get_time_since_ref_ses(
  df_custom,
  ref_ses = "V1",
  sub_col = "id",
  ses_col = "visit",
  age_col = "age_yrs"
)
#>   id visit age_yrs time_since_V1_years time_since_V1_months time_since_V1_days
#> 1 s1    V1    40.0                 0.0                    0              0.000
#> 2 s1    V2    41.5                 1.5                   18            547.875
```
