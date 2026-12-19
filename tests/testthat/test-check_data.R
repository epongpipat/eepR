test_that("check_data returns flat binary flag table with expected column order on clean data", {
  set.seed(123)
  df <- data.frame(
    id = paste0("s", 1:30),
    x = rnorm(30, mean = 10, sd = 1),
    y = rnorm(30, mean = 50, sd = 2),
    grp = rep(c("A", "B"), 15),
    stringsAsFactors = FALSE
  )

  res <- check_data(df, vars = c("x", "y", "grp"), id_col = "id")

  expect_s3_class(res, "data.frame")
  expect_false(tibble::is_tibble(res))
  expect_equal(nrow(res), 30L)
  expect_equal(
    colnames(res),
    c(
      "id",
      "x_missing", "x_outlier_uni",
      "y_missing", "y_outlier_uni",
      "grp_missing",
      "n_missing", "n_outliers_uni", "outlier_mv", "any_flag"
    )
  )

  expect_true(is.integer(res$x_missing))
  expect_true(is.integer(res$x_outlier_uni))
  expect_true(is.integer(res$n_missing))
  expect_true(is.integer(res$n_outliers_uni))
  expect_true(is.integer(res$outlier_mv))
  expect_true(is.integer(res$any_flag))

  expect_equal(sum(res$n_missing), 0L)
  expect_equal(sum(res$n_outliers_uni), 0L)
  expect_equal(sum(res$outlier_mv), 0L)
  expect_equal(sum(res$any_flag), 0L)
})

test_that("check_data detects missing data, univariate outliers, and temporarily imputes via mice for multivariate outliers", {
  set.seed(42)
  df <- data.frame(
    sub = paste0("sub-", sprintf("%02d", 1:30)),
    ses = rep("ses-01", 30),
    x = rnorm(30, mean = 10, sd = 1),
    y = rnorm(30, mean = 50, sd = 2),
    grp = rep(c("ctrl", "tx"), 15),
    stringsAsFactors = FALSE
  )
  # Row 2: missing x, normal y
  df$x[2] <- NA
  # Row 5: missing grp (non-numeric)
  df$grp[5] <- NA
  # Row 10: extreme univariate outlier on x (also multivariate outlier)
  df$x[10] <- 35
  # Row 20: missing x AND extreme y -> mice imputes x temporarily so row 20 is still evaluated for outlier_mv!
  df$x[20] <- NA
  df$y[20] <- 110

  res <- check_data(df, id_col = c("sub", "ses"))

  # id_col automatically excluded from vars when vars = NULL
  expect_equal(
    colnames(res),
    c(
      "sub", "ses",
      "x_missing", "x_outlier_uni",
      "y_missing", "y_outlier_uni",
      "grp_missing",
      "n_missing", "n_outliers_uni", "outlier_mv", "any_flag"
    )
  )

  # Original df is never modified (imputation is temporary)
  expect_true(is.na(df$x[2]))
  expect_true(is.na(df$x[20]))

  # Row 2: missing x, x_outlier_uni = NA, evaluated for outlier_mv via mice (normal -> 0)
  expect_equal(res$x_missing[2], 1L)
  expect_true(is.na(res$x_outlier_uni[2]))
  expect_equal(res$y_outlier_uni[2], 0L)
  expect_equal(res$n_missing[2], 1L)
  expect_equal(res$n_outliers_uni[2], 0L)
  expect_equal(res$outlier_mv[2], 0L)
  expect_equal(res$any_flag[2], 1L)

  # Row 5: missing grp only
  expect_equal(res$grp_missing[5], 1L)
  expect_equal(res$n_missing[5], 1L)
  expect_equal(res$n_outliers_uni[5], 0L)
  expect_equal(res$outlier_mv[5], 0L)
  expect_equal(res$any_flag[5], 1L)

  # Row 10: univariate & multivariate outlier
  expect_equal(res$x_missing[10], 0L)
  expect_equal(res$x_outlier_uni[10], 1L)
  expect_equal(res$n_outliers_uni[10], 1L)
  expect_equal(res$outlier_mv[10], 1L)
  expect_equal(res$any_flag[10], 1L)

  # Row 20: missing x + extreme y -> flagged for missing, univariate y, AND multivariate via mice
  expect_equal(res$x_missing[20], 1L)
  expect_true(is.na(res$x_outlier_uni[20]))
  expect_equal(res$y_outlier_uni[20], 1L)
  expect_equal(res$n_missing[20], 1L)
  expect_equal(res$n_outliers_uni[20], 1L)
  expect_equal(res$outlier_mv[20], 1L)
  expect_equal(res$any_flag[20], 1L)

  # Clean row
  expect_equal(res$any_flag[1], 0L)
})

test_that("check_data detects a pure multivariate outlier that is not a univariate outlier", {
  base_x <- seq(-2, 2, length.out = 40)
  base_y <- base_x + rep(c(-0.05, 0.05), 20)

  df <- data.frame(
    id = paste0("p", sprintf("%02d", 1:40)),
    x = base_x,
    y = base_y,
    stringsAsFactors = FALSE
  )
  df$x[3] <- NA
  df$x[30] <- 1.8
  df$y[30] <- -1.8

  res <- check_data(df, id_col = "id")

  expect_equal(res$n_outliers_uni[30], 0L)
  expect_equal(res$x_outlier_uni[30], 0L)
  expect_equal(res$y_outlier_uni[30], 0L)
  expect_equal(res$outlier_mv[30], 1L)
  expect_equal(res$any_flag[30], 1L)
  expect_equal(res$x_missing[3], 1L)
  expect_equal(res$any_flag[3], 1L)
})

test_that("check_data respects keep_all, tibble class, custom methods/thresholds, and skipping", {
  set.seed(99)
  tbl <- tibble::tibble(
    id = paste0("s", 1:26),
    a = c(rnorm(25, 0, 1), 15),
    b = c(rnorm(25, 0, 1), -15)
  )

  # Tibble preservation + keep_all = TRUE
  res_all <- check_data(tbl, vars = c("a", "b"), keep_all = TRUE)
  expect_true(tibble::is_tibble(res_all))
  expect_equal(colnames(res_all)[1:3], c("id", "a", "b"))
  expect_equal(res_all$a_outlier_uni[26], 1L)
  expect_equal(res_all$b_outlier_uni[26], 1L)
  expect_equal(res_all$n_outliers_uni[26], 2L)
  expect_equal(res_all$outlier_mv[26], 1L)
  expect_equal(res_all$any_flag[26], 1L)

  # Multiple univariate methods + custom thresholds
  res_custom <- check_data(
    tbl,
    vars = c("a", "b"),
    univariate_method = c("zscore_robust", "iqr"),
    univariate_threshold = list(zscore_robust = 3, iqr = 1.5),
    multivariate_method = "mahalanobis",
    multivariate_threshold = 10
  )
  expect_equal(res_custom$a_outlier_uni[26], 1L)
  expect_equal(res_custom$outlier_mv[26], 1L)

  # Skip both univariate and multivariate checks
  res_skip <- check_data(
    tbl,
    vars = c("a", "b"),
    univariate_method = "none",
    multivariate_method = NULL
  )
  expect_equal(
    colnames(res_skip),
    c("a_missing", "b_missing", "n_missing", "n_outliers_uni", "outlier_mv", "any_flag")
  )
  expect_true(all(is.na(res_skip$n_outliers_uni)))
  expect_true(all(is.na(res_skip$outlier_mv)))
  expect_equal(sum(res_skip$any_flag), 0L)
})

test_that("check_data handles edge cases gracefully", {
  # 1. Single numeric variable -> outlier_mv is NA, univariate still runs
  df_one <- data.frame(x = c(1, 2, 1.5, 2.2, 1.8, 2.1, 1.9, 50), grp = rep("a", 8))
  res_one <- check_data(df_one)
  expect_equal(res_one$x_outlier_uni[8], 1L)
  expect_true(all(is.na(res_one$outlier_mv)))
  expect_equal(res_one$any_flag[8], 1L)
  expect_equal(res_one$any_flag[1], 0L)

  # 2. Only non-numeric variables
  df_chr <- data.frame(a = c("x", NA, "z"), b = factor(c("u", "v", "w")), stringsAsFactors = FALSE)
  res_chr <- check_data(df_chr)
  expect_equal(
    colnames(res_chr),
    c("a_missing", "b_missing", "n_missing", "n_outliers_uni", "outlier_mv", "any_flag")
  )
  expect_equal(res_chr$n_missing, c(0L, 1L, 0L))
  expect_equal(res_chr$any_flag, c(0L, 1L, 0L))
  expect_true(all(is.na(res_chr$n_outliers_uni)))
  expect_true(all(is.na(res_chr$outlier_mv)))

  # 3. Row with ALL numeric vars missing -> outlier_mv is NA (not fabricated), any_flag is 1
  set.seed(7)
  df_allna <- data.frame(
    x = c(rnorm(14, 10, 1), NA),
    y = c(rnorm(14, 20, 1), NA)
  )
  res_allna <- check_data(df_allna)
  expect_equal(res_allna$n_missing[15], 2L)
  expect_true(is.na(res_allna$x_outlier_uni[15]))
  expect_true(is.na(res_allna$y_outlier_uni[15]))
  expect_equal(res_allna$n_outliers_uni[15], 0L)
  expect_true(is.na(res_allna$outlier_mv[15]))
  expect_equal(res_allna$any_flag[15], 1L)

  # 4. Infinite values do not break zscore on finite rows
  df_inf <- data.frame(
    x = c(1, 2, 1.5, 2.2, 1.8, 2.1, 1.9, 2.0, 1.7, 2.3, 1.6, 2.4, 50, Inf),
    y = c(10, 11, 10.5, 11.2, 10.8, 11.1, 10.9, 11.0, 10.7, 11.3, 10.6, 11.4, 11.0, 10.5)
  )
  res_inf <- check_data(df_inf, univariate_method = "zscore")
  expect_equal(res_inf$x_outlier_uni[13], 1L)
  expect_true(is.na(res_inf$x_outlier_uni[14]))

  # 5. Collinear numeric variables -> warns and sets outlier_mv to NA without crashing
  df_col <- data.frame(a = 1:15, b = (1:15) * 2)
  expect_warning(res_col <- check_data(df_col), "Multivariate outlier check failed")
  expect_true(all(is.na(res_col$outlier_mv)))
  expect_equal(res_col$any_flag, rep(0L, 15L))

  # 6. Empty (0-row) data.frame
  df_empty <- data.frame(x = numeric(0), y = character(0), stringsAsFactors = FALSE)
  res_empty <- check_data(df_empty)
  expect_equal(nrow(res_empty), 0L)
  expect_equal(
    colnames(res_empty),
    c("x_missing", "x_outlier_uni", "y_missing", "n_missing", "n_outliers_uni", "outlier_mv", "any_flag")
  )
})

test_that("check_data validates inputs clearly", {
  df <- data.frame(id = 1:5, x = 1:5, y = 6:10)

  expect_error(check_data("not_a_df"), "`data` must be a data.frame")
  expect_error(check_data(df, vars = "missing_col"), "not found in `data`")
  expect_error(check_data(df, id_col = "missing_id"), "not found in `data`")
  expect_error(check_data(data.frame(id = 1:3), id_col = "id"), "No variables available")
  expect_error(check_data(df, univariate_method = "mahalanobis"), "Invalid `univariate_method`")
  expect_error(check_data(df, multivariate_method = "zscore"), "Invalid `multivariate_method`")
  expect_error(check_data(df, univariate_method = c("none", "zscore")), "cannot combine 'none'")
  expect_error(check_data(df, univariate_threshold = c(2, 3)), "single finite number")
  expect_error(check_data(df, multivariate_threshold = list(3)), "non-empty named list")
  expect_error(check_data(df, impute_m = 0), "single positive integer")
  expect_error(check_data(df, impute_seed = "abc"), "single finite integer")
  expect_error(check_data(df, keep_all = NA), "single logical value")
})
