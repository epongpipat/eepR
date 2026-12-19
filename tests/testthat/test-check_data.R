test_that("check_data returns logical vector with binary flag table in attr(x, 'data') on clean data", {
  set.seed(123)
  df <- data.frame(
    id = paste0("s", 1:30),
    x = rnorm(30, mean = 10, sd = 1),
    y = rnorm(30, mean = 50, sd = 2),
    grp = rep(c("A", "B"), 15),
    stringsAsFactors = FALSE
  )

  res <- check_data(df, vars = c("x", "y", "grp"), id_col = "id")

  expect_s3_class(res, "check_data")
  expect_true(is.logical(res))
  expect_equal(length(res), 30L)
  expect_false(any(res))
  expect_identical(base::which(res), integer(0L))
  expect_false("which" %in% getNamespaceExports("eepR"))

  tbl <- as.data.frame(res)
  expect_s3_class(tbl, "data.frame")
  expect_false(tibble::is_tibble(tbl))
  expect_equal(nrow(tbl), 30L)
  expect_equal(
    colnames(tbl),
    c(
      "id",
      "x_missing", "x_outlier_uni",
      "y_missing", "y_outlier_uni",
      "grp_missing",
      "n_missing", "n_outliers_uni", "outlier_mv", "check_data"
    )
  )

  expect_true(is.integer(tbl$x_missing))
  expect_true(is.integer(tbl$x_outlier_uni))
  expect_true(is.integer(tbl$n_missing))
  expect_true(is.integer(tbl$n_outliers_uni))
  expect_true(is.integer(tbl$outlier_mv))
  expect_true(is.integer(tbl$check_data))

  expect_equal(sum(tbl$n_missing), 0L)
  expect_equal(sum(tbl$n_outliers_uni), 0L)
  expect_equal(sum(tbl$outlier_mv), 0L)
  expect_equal(sum(tbl$check_data), 0L)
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
  tbl <- as.data.frame(res)

  # Native base::which() and logical subsetting
  expect_identical(base::which(res), base::which(tbl$check_data == 1L))
  expect_true(all(c(2L, 5L, 10L, 20L) %in% base::which(res)))
  expect_equal(nrow(df[!res, ]), sum(tbl$check_data == 0L))

  # id_col automatically excluded from vars when vars = NULL
  expect_equal(
    colnames(tbl),
    c(
      "sub", "ses",
      "x_missing", "x_outlier_uni",
      "y_missing", "y_outlier_uni",
      "grp_missing",
      "n_missing", "n_outliers_uni", "outlier_mv", "check_data"
    )
  )

  # Original df is never modified (imputation is temporary)
  expect_true(is.na(df$x[2]))
  expect_true(is.na(df$x[20]))

  # Row 2: missing x, x_outlier_uni = NA, evaluated for outlier_mv via mice (normal -> 0)
  expect_equal(tbl$x_missing[2], 1L)
  expect_true(is.na(tbl$x_outlier_uni[2]))
  expect_equal(tbl$y_outlier_uni[2], 0L)
  expect_equal(tbl$n_missing[2], 1L)
  expect_equal(tbl$n_outliers_uni[2], 0L)
  expect_equal(tbl$outlier_mv[2], 0L)
  expect_equal(tbl$check_data[2], 1L)

  # Row 5: missing grp only
  expect_equal(tbl$grp_missing[5], 1L)
  expect_equal(tbl$n_missing[5], 1L)
  expect_equal(tbl$n_outliers_uni[5], 0L)
  expect_equal(tbl$outlier_mv[5], 0L)
  expect_equal(tbl$check_data[5], 1L)

  # Row 10: univariate & multivariate outlier
  expect_equal(tbl$x_missing[10], 0L)
  expect_equal(tbl$x_outlier_uni[10], 1L)
  expect_equal(tbl$n_outliers_uni[10], 1L)
  expect_equal(tbl$outlier_mv[10], 1L)
  expect_equal(tbl$check_data[10], 1L)

  # Row 20: missing x + extreme y -> flagged for missing, univariate y, AND multivariate via mice
  expect_equal(tbl$x_missing[20], 1L)
  expect_true(is.na(tbl$x_outlier_uni[20]))
  expect_equal(tbl$y_outlier_uni[20], 1L)
  expect_equal(tbl$n_missing[20], 1L)
  expect_equal(tbl$n_outliers_uni[20], 1L)
  expect_equal(tbl$outlier_mv[20], 1L)
  expect_equal(tbl$check_data[20], 1L)

  # Clean row
  expect_equal(tbl$check_data[1], 0L)
  expect_false(res[1])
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
  tbl <- as.data.frame(res)

  expect_identical(which(res), c(3L, 30L))
  expect_equal(tbl$n_outliers_uni[30], 0L)
  expect_equal(tbl$x_outlier_uni[30], 0L)
  expect_equal(tbl$y_outlier_uni[30], 0L)
  expect_equal(tbl$outlier_mv[30], 1L)
  expect_equal(tbl$check_data[30], 1L)
  expect_equal(tbl$x_missing[3], 1L)
  expect_equal(tbl$check_data[3], 1L)
})

test_that("check_data respects keep_all, tibble class, as_tibble, custom methods/thresholds, and skipping", {
  set.seed(99)
  in_tbl <- tibble::tibble(
    id = paste0("s", 1:26),
    a = c(rnorm(25, 0, 1), 15),
    b = c(rnorm(25, 0, 1), -15)
  )

  # Tibble preservation in attr(x, "data") + as_tibble() + keep_all = TRUE
  res_all <- check_data(in_tbl, vars = c("a", "b"), keep_all = TRUE)
  expect_s3_class(res_all, "check_data")
  expect_true(is.logical(res_all))
  expect_true(tibble::is_tibble(attr(res_all, "data")))
  expect_true(tibble::is_tibble(tibble::as_tibble(res_all)))
  expect_true(26L %in% which(res_all))
  expect_identical(which(res_all), which(as.data.frame(res_all)$check_data == 1L))

  df_all <- as.data.frame(res_all)
  expect_equal(colnames(df_all)[1:3], c("id", "a", "b"))
  expect_equal(df_all$a_outlier_uni[26], 1L)
  expect_equal(df_all$b_outlier_uni[26], 1L)
  expect_equal(df_all$n_outliers_uni[26], 2L)
  expect_equal(df_all$outlier_mv[26], 1L)
  expect_equal(df_all$check_data[26], 1L)

  # Multiple univariate methods + custom thresholds
  res_custom <- check_data(
    in_tbl,
    vars = c("a", "b"),
    univariate_method = c("zscore_robust", "iqr"),
    univariate_threshold = list(zscore_robust = 3, iqr = 1.5),
    multivariate_method = "mahalanobis",
    multivariate_threshold = 10
  )
  df_custom <- as.data.frame(res_custom)
  expect_equal(df_custom$a_outlier_uni[26], 1L)
  expect_equal(df_custom$outlier_mv[26], 1L)

  # Skip both univariate and multivariate checks
  res_skip <- check_data(
    in_tbl,
    vars = c("a", "b"),
    univariate_method = "none",
    multivariate_method = NULL
  )
  df_skip <- as.data.frame(res_skip)
  expect_equal(
    colnames(df_skip),
    c("a_missing", "b_missing", "n_missing", "n_outliers_uni", "outlier_mv", "check_data")
  )
  expect_true(all(is.na(df_skip$n_outliers_uni)))
  expect_true(all(is.na(df_skip$outlier_mv)))
  expect_identical(which(res_skip), integer(0L))
})

test_that("check_data handles edge cases gracefully", {
  # 1. Single numeric variable -> outlier_mv is NA, univariate still runs
  df_one <- data.frame(x = c(1, 2, 1.5, 2.2, 1.8, 2.1, 1.9, 50), grp = rep("a", 8))
  res_one <- check_data(df_one)
  tbl_one <- as.data.frame(res_one)
  expect_equal(tbl_one$x_outlier_uni[8], 1L)
  expect_true(all(is.na(tbl_one$outlier_mv)))
  expect_identical(which(res_one), 8L)

  # 2. Only non-numeric variables
  df_chr <- data.frame(a = c("x", NA, "z"), b = factor(c("u", "v", "w")), stringsAsFactors = FALSE)
  res_chr <- check_data(df_chr)
  tbl_chr <- as.data.frame(res_chr)
  expect_equal(
    colnames(tbl_chr),
    c("a_missing", "b_missing", "n_missing", "n_outliers_uni", "outlier_mv", "check_data")
  )
  expect_equal(tbl_chr$n_missing, c(0L, 1L, 0L))
  expect_identical(which(res_chr), 2L)
  expect_true(all(is.na(tbl_chr$n_outliers_uni)))
  expect_true(all(is.na(tbl_chr$outlier_mv)))

  # 3. Row with ALL numeric vars missing -> outlier_mv is NA (not fabricated), check_data is 1
  set.seed(7)
  df_allna <- data.frame(
    x = c(rnorm(14, 10, 1), NA),
    y = c(rnorm(14, 20, 1), NA)
  )
  res_allna <- check_data(df_allna)
  tbl_allna <- as.data.frame(res_allna)
  expect_equal(tbl_allna$n_missing[15], 2L)
  expect_true(is.na(tbl_allna$x_outlier_uni[15]))
  expect_true(is.na(tbl_allna$y_outlier_uni[15]))
  expect_equal(tbl_allna$n_outliers_uni[15], 0L)
  expect_true(is.na(tbl_allna$outlier_mv[15]))
  expect_true(res_allna[15])

  # 4. Infinite values do not break zscore on finite rows
  df_inf <- data.frame(
    x = c(1, 2, 1.5, 2.2, 1.8, 2.1, 1.9, 2.0, 1.7, 2.3, 1.6, 2.4, 50, Inf),
    y = c(10, 11, 10.5, 11.2, 10.8, 11.1, 10.9, 11.0, 10.7, 11.3, 10.6, 11.4, 11.0, 10.5)
  )
  res_inf <- check_data(df_inf, univariate_method = "zscore")
  tbl_inf <- as.data.frame(res_inf)
  expect_equal(tbl_inf$x_outlier_uni[13], 1L)
  expect_true(is.na(tbl_inf$x_outlier_uni[14]))

  # 5. Collinear numeric variables -> warns and sets outlier_mv to NA without crashing
  df_col <- data.frame(a = 1:15, b = (1:15) * 2)
  expect_warning(res_col <- check_data(df_col), "Multivariate outlier check failed")
  expect_true(all(is.na(as.data.frame(res_col)$outlier_mv)))
  expect_identical(which(res_col), integer(0L))

  # 6. Empty (0-row) data.frame
  df_empty <- data.frame(x = numeric(0), y = character(0), stringsAsFactors = FALSE)
  res_empty <- check_data(df_empty)
  expect_equal(length(res_empty), 0L)
  expect_identical(which(res_empty), integer(0L))
  expect_equal(
    colnames(as.data.frame(res_empty)),
    c("x_missing", "x_outlier_uni", "y_missing", "n_missing", "n_outliers_uni", "outlier_mv", "check_data")
  )
})

test_that("print.check_data displays column % summary, missing variables, and tagged outlier values for flagged rows", {
  # 1. Clean data prints OK message
  set.seed(123)
  df_clean <- data.frame(x = rnorm(20), y = rnorm(20))
  res_clean <- check_data(df_clean)
  out_clean <- capture.output(ret <- print(res_clean))
  expect_identical(ret, res_clean)
  expect_true(any(grepl("OK: No missing data or outliers detected", out_clean, fixed = TRUE)))

  # 2. Mixed flagged rows: missing-only, multivariate-only
  base_x <- seq(-2, 2, length.out = 40)
  base_y <- base_x + rep(c(-0.05, 0.05), 20)
  df_mv <- data.frame(id = paste0("p", sprintf("%02d", 1:40)), x = base_x, y = base_y, stringsAsFactors = FALSE)
  df_mv$x[3] <- NA
  df_mv$x[30] <- 1.8
  df_mv$y[30] <- -1.8
  res_mv <- check_data(df_mv, id_col = "id")
  out_mv <- capture.output(print(res_mv))
  expect_false(any(grepl("outlier_type", out_mv, fixed = TRUE)))
  expect_true(any(grepl("Column summary", out_mv, fixed = TRUE)))
  expect_true(any(grepl("x_missing", out_mv, fixed = TRUE) & grepl("2.5%", out_mv, fixed = TRUE)))
  expect_true(any(grepl("outlier_mv", out_mv, fixed = TRUE) & grepl("2.5%", out_mv, fixed = TRUE)))
  expect_true(any(grepl("p03", out_mv, fixed = TRUE) & grepl("x", out_mv, fixed = TRUE)))
  expect_true(any(grepl("p30", out_mv, fixed = TRUE) & grepl("x = 1.8 (mv), y = -1.8 (mv)", out_mv, fixed = TRUE)))

  # 3. Univariate-only (when MV skipped) and both (uni + mv)
  set.seed(42)
  df_both <- data.frame(
    id = paste0("s", sprintf("%02d", 1:20)),
    x = c(rnorm(18, 10, 1), 30, NA),
    y = c(rnorm(17, 50, 2), 50, 50, 90),
    stringsAsFactors = FALSE
  )
  res_both <- check_data(df_both, id_col = "id")
  out_both <- capture.output(print(res_both))
  expect_true(any(grepl("check_data", out_both, fixed = TRUE) & grepl("10.0%", out_both, fixed = TRUE)))
  expect_true(any(grepl("s19", out_both, fixed = TRUE) & grepl("x = 30 (uni, mv), y = 50 (mv)", out_both, fixed = TRUE)))
  expect_true(any(grepl("s20", out_both, fixed = TRUE) & grepl("x = NA (mv), y = 90 (uni, mv)", out_both, fixed = TRUE)))

  res_uni_only <- check_data(df_both, id_col = "id", multivariate_method = "none")
  out_uni_only <- capture.output(print(res_uni_only))
  expect_true(any(grepl("s19", out_uni_only, fixed = TRUE) & grepl("x = 30 (uni)", out_uni_only, fixed = TRUE)))

  # 4. Truncation (n = 1) and n = Inf
  out_trunc <- capture.output(print(res_both, n = 1))
  expect_true(any(grepl("more flagged row", out_trunc, fixed = TRUE)))
  out_inf <- capture.output(print(res_both, n = Inf))
  expect_false(any(grepl("more flagged row", out_inf, fixed = TRUE)))

  # 5. Subsetting logical vector prints cleanly without error
  expect_no_error(capture.output(print(res_both[1:3])))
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
