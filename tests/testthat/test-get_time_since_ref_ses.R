test_that("get_time_since_ref_ses calculates intervals from dates correctly", {
  df <- data.frame(
    sub = c("s1", "s1", "s1", "s2", "s2"),
    ses = c("BL", "M03", "M06", "BL", "M03"),
    date = as.Date(c("2020-01-01", "2020-04-01", "2020-07-01", "2021-01-01", "2022-01-01")),
    extra = 1:5,
    stringsAsFactors = FALSE
  )

  res <- get_time_since_ref_ses(df, ref_ses = "M03")

  # Default keeps all columns + adds 3 unit columns
  expect_equal(
    colnames(res),
    c(
      "sub", "ses", "date", "extra",
      "time_since_M03_years", "time_since_M03_months", "time_since_M03_days"
    )
  )
  expect_equal(nrow(res), nrow(df))

  # 2020 is a leap year: Jan 1 -> Apr 1 is 91 days; Apr 1 -> Jul 1 is 91 days
  # 2021-01-01 -> 2022-01-01 is 365 days
  expected_days <- c(-91, 0, 91, -365, 0)
  expect_equal(res$time_since_M03_days, expected_days)
  expect_equal(res$time_since_M03_years, expected_days / 365.25)
  expect_equal(res$time_since_M03_months, expected_days / (365.25 / 12))
})

test_that("get_time_since_ref_ses calculates intervals from age correctly", {
  df <- data.frame(
    sub = c("s1", "s1", "s1", "s2", "s2"),
    ses = c("BL", "M03", "M06", "BL", "M03"),
    age = c(25.0, 25.25, 26.25, 30.0, 31.0),
    stringsAsFactors = FALSE
  )

  # Auto picks age when date column is absent
  res <- get_time_since_ref_ses(df, ref_ses = "M03")
  expect_equal(res$time_since_M03_years, c(-0.25, 0, 1.0, -1.0, 0))
  expect_equal(res$time_since_M03_months, c(-3, 0, 12, -12, 0))
  expect_equal(res$time_since_M03_days, c(-0.25, 0, 1.0, -1.0, 0) * 365.25)
})

test_that("get_time_since_ref_ses selects date or age for the whole data.frame without mixing", {
  df_partial <- data.frame(
    sub = c("s1", "s1", "s1", "s2", "s2"),
    ses = c("BL", "M03", "M06", "BL", "M03"),
    date = as.Date(c("2020-01-01", "2020-04-01", NA, "2020-01-01", NA)),
    age = c(25.0, 25.5, 26.5, 30.0, 30.5),
    stringsAsFactors = FALSE
  )

  # by = "auto" with populated dates: uses date for the ENTIRE data.frame (does NOT mix age into NA rows)
  res_auto <- get_time_since_ref_ses(df_partial, ref_ses = "M03", by = "auto")
  expect_equal(res_auto$time_since_M03_days, c(-91, 0, NA, NA, NA))
  expect_equal(res_auto$time_since_M03_years, c(-91 / 365.25, 0, NA, NA, NA))

  # by = "date": identical to auto here
  res_date <- get_time_since_ref_ses(df_partial, ref_ses = "M03", by = "date")
  expect_equal(res_date$time_since_M03_days, c(-91, 0, NA, NA, NA))

  # by = "age": uses age for the ENTIRE data.frame
  res_age <- get_time_since_ref_ses(df_partial, ref_ses = "M03", by = "age")
  expect_equal(res_age$time_since_M03_years, c(-0.5, 0, 1.0, -0.5, 0))
  expect_equal(res_age$time_since_M03_days, c(-0.5, 0, 1.0, -0.5, 0) * 365.25)

  # by = "auto" when date column is all NA (or yields all-NA intervals): falls back to age for whole data.frame
  df_all_na_date <- df_partial
  df_all_na_date$date <- as.Date(NA)
  res_fallback <- get_time_since_ref_ses(df_all_na_date, ref_ses = "M03", by = "auto")
  expect_equal(res_fallback$time_since_M03_years, c(-0.5, 0, 1.0, -0.5, 0))

  # by = "date" does NOT fall back to age even when date is all NA
  res_strict_date <- get_time_since_ref_ses(df_all_na_date, ref_ses = "M03", by = "date")
  expect_true(all(is.na(res_strict_date$time_since_M03_years)))
})

test_that("get_time_since_ref_ses handles subjects missing ref_ses and NA sub/ses", {
  df <- data.frame(
    sub = c("s1", "s1", "s2", "s2", NA, "s1"),
    ses = c("BL", "M03", "BL", "M06", "M03", NA),
    date = as.Date(c("2020-01-01", "2020-04-01", "2020-01-01", "2020-07-01", "2020-04-01", "2020-05-01")),
    stringsAsFactors = FALSE
  )

  res <- get_time_since_ref_ses(df, ref_ses = "M03")
  # s2 has no M03 -> NA; NA sub does not match -> NA; s1 with NA ses still matches s1's ref_ses
  expect_equal(res$time_since_M03_days, c(-91, 0, NA, NA, NA, 30))
})

test_that("get_time_since_ref_ses supports custom columns, keep_all, units, and tibbles", {
  df <- tibble::tibble(
    participant = c("p2", "p1", "p1"),
    session = factor(c("M03", "BL", "M03"), levels = c("BL", "M03", "M06")),
    mri_date = c("2020-06-01", "2020-01-01", "2020-04-01"),
    score = c(10, 20, 30)
  )

  res <- get_time_since_ref_ses(
    df,
    ref_ses = "M03",
    sub_col = "participant",
    ses_col = "session",
    date_col = "mri_date",
    units = c("years", "months"),
    keep_all = FALSE
  )

  expect_s3_class(res, "tbl_df")
  expect_equal(
    colnames(res),
    c("participant", "session", "time_since_M03_years", "time_since_M03_months")
  )
  # Row order preserved
  expect_equal(res$participant, c("p2", "p1", "p1"))
  expect_equal(res$time_since_M03_years, c(0, -91 / 365.25, 0))
})

test_that("get_time_since_ref_ses handles POSIXct and factor dates", {
  df_posix <- data.frame(
    sub = c("s1", "s1"),
    ses = c("BL", "M01"),
    date = as.POSIXct(c("2020-01-01 00:00:00", "2020-01-31 00:00:00"), tz = "UTC")
  )
  res_posix <- get_time_since_ref_ses(df_posix, ref_ses = "BL", units = "days")
  expect_equal(res_posix$time_since_BL_days, c(0, 30))

  df_fac <- data.frame(
    sub = c("s1", "s1"),
    ses = c("BL", "M01"),
    date = factor(c("2020-01-01", "2020-01-31"))
  )
  res_fac <- expect_no_warning(
    get_time_since_ref_ses(df_fac, ref_ses = "BL", units = "days")
  )
  expect_equal(res_fac$time_since_BL_days, c(0, 30))
})

test_that("get_time_since_ref_ses handles duplicate ref_ses rows safely", {
  # Identical values or one valid + one NA in duplicate ref_ses rows -> allowed, no row duplication
  df_ok <- data.frame(
    sub = c("s1", "s1", "s1", "s2", "s2", "s2"),
    ses = c("BL", "M03", "M03", "BL", "M03", "M03"),
    date = as.Date(c("2020-01-01", "2020-04-01", "2020-04-01", "2020-01-01", "2020-04-01", NA)),
    run = c(1, 1, 2, 1, 1, 2),
    stringsAsFactors = FALSE
  )
  res_ok <- get_time_since_ref_ses(df_ok, ref_ses = "M03", units = "days")
  expect_equal(nrow(res_ok), nrow(df_ok))
  expect_equal(res_ok$time_since_M03_days, c(-91, 0, 0, -91, 0, NA))

  # Conflicting values in duplicate ref_ses rows -> error
  df_bad <- data.frame(
    sub = c("s1", "s1", "s1"),
    ses = c("BL", "M03", "M03"),
    date = as.Date(c("2020-01-01", "2020-04-01", "2020-04-15")),
    stringsAsFactors = FALSE
  )
  expect_error(
    get_time_since_ref_ses(df_bad, ref_ses = "M03"),
    "Multiple conflicting 'date' values"
  )
})

test_that("get_time_since_ref_ses validates inputs clearly", {
  df <- data.frame(
    sub = c("s1", "s1"),
    ses = c("BL", "M03"),
    date = as.Date(c("2020-01-01", "2020-04-01")),
    age = c(25, 25.25),
    stringsAsFactors = FALSE
  )

  expect_error(get_time_since_ref_ses("not_a_df", ref_ses = "M03"), "data.frame")
  expect_error(get_time_since_ref_ses(df), "ref_ses")
  expect_error(get_time_since_ref_ses(df, ref_ses = c("BL", "M03")), "ref_ses")
  expect_error(get_time_since_ref_ses(df, ref_ses = "M99"), "not found in `ses`")
  expect_error(get_time_since_ref_ses(df, ref_ses = "M03", sub_col = "missing"), "sub_col")
  expect_error(get_time_since_ref_ses(df, ref_ses = "M03", ses_col = "missing"), "ses_col")

  # Explicitly passed typo in date_col/age_col errors even when the other column exists
  expect_error(get_time_since_ref_ses(df, ref_ses = "M03", date_col = "mri_dte"), "date_col")
  expect_error(get_time_since_ref_ses(df, ref_ses = "M03", age_col = "age_yrs"), "age_col")

  # Missing required columns
  df_no_date <- df[, c("sub", "ses", "age")]
  expect_error(get_time_since_ref_ses(df_no_date, ref_ses = "M03", by = "date"), "by = 'date'")
  df_no_age <- df[, c("sub", "ses", "date")]
  expect_error(get_time_since_ref_ses(df_no_age, ref_ses = "M03", by = "age"), "by = 'age'")
  df_neither <- df[, c("sub", "ses")]
  expect_error(get_time_since_ref_ses(df_neither, ref_ses = "M03"), "Neither")

  # Invalid column types
  df_num_date <- data.frame(sub = c("s1", "s1"), ses = c("BL", "M03"), date = c(20200101, 20200401))
  expect_error(get_time_since_ref_ses(df_num_date, ref_ses = "M03"), "must be a Date")

  df_chr_age <- data.frame(sub = c("s1", "s1"), ses = c("BL", "M03"), age = c("25", "26"))
  expect_error(get_time_since_ref_ses(df_chr_age, ref_ses = "M03"), "must be numeric")

  # Invalid units / keep_all
  expect_error(get_time_since_ref_ses(df, ref_ses = "M03", units = "weeks"), "should be one of")
  expect_error(get_time_since_ref_ses(df, ref_ses = "M03", keep_all = NA), "keep_all")
})
