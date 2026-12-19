#' @title check_data
#' @concept data_wrangle
#' @concept stats
#' @md
#' @description Check a set of variables in a data frame for missing data,
#'   univariate outliers, and multivariate outliers. Mimicking
#'   [performance::check_outliers()], `check_data()` returns a logical vector
#'   (`TRUE` when a row has missing data or any outlier) with the full
#'   row-level binary flag table stored in `attr(x, "data")` (accessible via
#'   `as.data.frame()` or `tibble::as_tibble()`). Outlier detection is powered
#'   by [performance::check_outliers()], and missing numeric values are
#'   temporarily imputed via [mice::mice()] prior to multivariate outlier
#'   detection.
#'
#' @details
#' For each row in `data`, `check_data()` computes a binary (`0`/`1`) flag
#' table stored in `attr(x, "data")`:
#'
#' 1. **Missing data** (`<var>_missing` for every variable in `vars`): `1L` if
#'    the value is `NA` (or `NaN`), `0L` otherwise.
#' 2. **Univariate outliers** (`<var>_outlier_uni` for each numeric variable in
#'    `vars`): computed per variable using [performance::check_outliers()] with
#'    `univariate_method` and `univariate_threshold`. Values are `1L` (outlier),
#'    `0L` (not an outlier), or `NA_integer_` when the cell is missing or
#'    non-finite (`Inf`/`-Inf`).
#' 3. **Multivariate outliers** (`outlier_mv` jointly across all numeric
#'    variables in `vars` with at least one finite value, when at least 2 such
#'    variables exist): if any numeric values are missing or non-finite, they
#'    are temporarily imputed using [mice::mice()] (`m = impute_m`,
#'    `printFlag = FALSE`, `seed = impute_seed`) without modifying `data`.
#'    [performance::check_outliers()] is run on each imputed dataset and a row
#'    is flagged (`1L`) if detected as a multivariate outlier in at least half
#'    (`>= 0.5`) of the `impute_m` datasets (`0L` otherwise). Rows where all
#'    numeric variables are missing/non-finite receive `NA_integer_` for
#'    `outlier_mv`.
#' 4. **Summary columns** appended at the end of the table:
#'    - `n_missing`: count of missing variables in `vars` for that row.
#'    - `n_outliers_uni`: count of numeric variables in `vars` flagged as
#'      univariate outliers for that row (`NA_integer_` if skipped or no
#'      numeric variables).
#'    - `outlier_mv`: binary multivariate outlier flag (`0L`/`1L`, or
#'      `NA_integer_` if skipped, failed, or all numeric variables are missing).
#'    - `check_data`: binary flag (`1L` if `n_missing > 0`, `n_outliers_uni > 0`,
#'      or `outlier_mv == 1`; `0L` otherwise).
#'
#' Because the returned object is a logical vector (`class = c("check_data",
#' "logical")`), base functions such as [base::which()], `sum()`, `mean()`, and
#' logical subsetting (`df[!flags, ]`) work natively without masking
#' `base::which()`.
#'
#' Printing a `"check_data"` object displays a concise summary including the
#' percentage of rows flagged (`> 0`) for each generated column and a table of
#' all flagged rows (`check_data == 1L`), listing missing variables and
#' variable-level outlier values tagged with `(uni)`, `(mv)`, or `(uni, mv)`.
#' Use `as.data.frame()` or `tibble::as_tibble()` to extract the full binary
#' flag table.
#'
#' @param data A `data.frame` (or tibble) to check.
#' @param vars Optional character vector of column names in `data` to check.
#'   If `NULL` (default), all columns in `data` except `id_col` are checked.
#' @param id_col Optional character vector of identifier column name(s) in
#'   `data` (e.g., `"sub"` or `c("sub", "ses")`) to include in the flag table
#'   when `keep_all = FALSE`. Default is `NULL`.
#' @param univariate_method Character vector of univariate outlier method(s)
#'   supported by [performance::check_outliers()]: any subset of
#'   `c("zscore_robust", "zscore", "iqr", "ci", "hdi", "eti", "bci")`. Set to
#'   `NULL` or `"none"` to skip univariate outlier detection. Default is
#'   `"zscore_robust"`.
#' @param univariate_threshold Optional threshold passed to
#'   [performance::check_outliers()] for univariate outlier detection (`NULL`
#'   uses `performance` defaults; otherwise a single finite number or named
#'   list).
#' @param multivariate_method Character vector of multivariate outlier method(s)
#'   supported by [performance::check_outliers()]: any subset of
#'   `c("mahalanobis", "mahalanobis_robust", "mcd", "ics", "optics", "lof")`.
#'   Set to `NULL` or `"none"` to skip multivariate outlier detection. Default
#'   is `"mahalanobis"`.
#' @param multivariate_threshold Optional threshold passed to
#'   [performance::check_outliers()] for multivariate outlier detection (`NULL`
#'   uses `performance` defaults; otherwise a single finite number or named
#'   list).
#' @param impute_m Positive integer specifying the number of temporary multiple
#'   imputations for [mice::mice()] when numeric variables contain missing
#'   values prior to multivariate outlier detection. Default is `5L`.
#' @param impute_seed Optional single integer seed passed to [mice::mice()] for
#'   reproducible temporary imputation (set to `NULL` for unseeded). Default is
#'   `123L`.
#' @param keep_all Logical. If `FALSE` (default), the flag table includes only
#'   `id_col` (if provided) and the generated check columns. If `TRUE`, the
#'   flag table includes all original columns of `data` followed by the
#'   generated check columns.
#'
#' @return A logical vector of class `c("check_data", "logical")` with length
#'   `nrow(data)` (`TRUE` where `check_data == 1L`, `FALSE` otherwise). The
#'   full binary flag table (`<var>_missing`, `<var>_outlier_uni`, `n_missing`,
#'   `n_outliers_uni`, `outlier_mv`, `check_data`) is stored in
#'   `attr(x, "data")` and returned by `as.data.frame(x)` or
#'   `tibble::as_tibble(x)`.
#'
#' @export
#' @importFrom mice complete mice
#' @importFrom performance check_outliers
#' @importFrom tibble as_tibble is_tibble
#'
#' @examples
#' set.seed(42)
#' df <- data.frame(
#'   id = paste0("s", sprintf("%02d", 1:20)),
#'   x = c(rnorm(18, 10, 1), 30, NA),
#'   y = c(rnorm(17, 50, 2), 50, 50, 90),
#'   grp = rep(c("A", "B"), 10)
#' )
#'
#' flags <- check_data(df, vars = c("x", "y", "grp"), id_col = "id")
#' flags
#'
#' # Native base::which() and logical subsetting
#' which(flags)
#' clean_df <- df[!flags, ]
#'
#' # Extract the full binary flag table
#' as.data.frame(flags)
check_data <- function(data,
                       vars = NULL,
                       id_col = NULL,
                       univariate_method = "zscore_robust",
                       univariate_threshold = NULL,
                       multivariate_method = "mahalanobis",
                       multivariate_threshold = NULL,
                       impute_m = 5L,
                       impute_seed = 123L,
                       keep_all = FALSE) {
  if (!is.data.frame(data)) {
    stop("`data` must be a data.frame.", call. = FALSE)
  }

  was_tibble <- tibble::is_tibble(data)
  col_names <- colnames(data)

  # Validate id_col
  if (!is.null(id_col)) {
    if (!is.character(id_col) || length(id_col) == 0L || anyNA(id_col)) {
      stop("`id_col` must be NULL or a non-empty character vector without NA.", call. = FALSE)
    }
    id_col <- unique(id_col)
    missing_id <- setdiff(id_col, col_names)
    if (length(missing_id) > 0L) {
      stop(
        sprintf("`id_col` column(s) not found in `data`: %s", paste(missing_id, collapse = ", ")),
        call. = FALSE
      )
    }
  }

  # Validate vars
  if (is.null(vars)) {
    vars <- setdiff(col_names, id_col)
  } else {
    if (!is.character(vars) || length(vars) == 0L || anyNA(vars)) {
      stop("`vars` must be NULL or a non-empty character vector without NA.", call. = FALSE)
    }
    vars <- unique(vars)
    missing_vars <- setdiff(vars, col_names)
    if (length(missing_vars) > 0L) {
      stop(
        sprintf("`vars` column(s) not found in `data`: %s", paste(missing_vars, collapse = ", ")),
        call. = FALSE
      )
    }
  }

  if (length(vars) == 0L) {
    stop("No variables available to check in `data`.", call. = FALSE)
  }

  # Validate methods and thresholds
  uni_choices <- c("zscore_robust", "zscore", "iqr", "ci", "hdi", "eti", "bci")
  multi_choices <- c("mahalanobis", "mahalanobis_robust", "mcd", "ics", "optics", "lof")

  univariate_method <- .validate_outlier_method(
    univariate_method,
    choices = uni_choices,
    arg_name = "univariate_method"
  )
  multivariate_method <- .validate_outlier_method(
    multivariate_method,
    choices = multi_choices,
    arg_name = "multivariate_method"
  )

  .validate_outlier_threshold(univariate_threshold, "univariate_threshold")
  .validate_outlier_threshold(multivariate_threshold, "multivariate_threshold")

  if (!is.numeric(impute_m) || length(impute_m) != 1L || is.na(impute_m) ||
      !is.finite(impute_m) || impute_m < 1 || impute_m != as.integer(impute_m)) {
    stop("`impute_m` must be a single positive integer.", call. = FALSE)
  }
  impute_m <- as.integer(impute_m)

  if (!is.null(impute_seed)) {
    if (!is.numeric(impute_seed) || length(impute_seed) != 1L || is.na(impute_seed) ||
        !is.finite(impute_seed) || impute_seed != as.integer(impute_seed)) {
      stop("`impute_seed` must be NULL or a single finite integer.", call. = FALSE)
    }
    impute_seed <- as.integer(impute_seed)
  }

  if (!is.logical(keep_all) || length(keep_all) != 1L || is.na(keep_all)) {
    stop("`keep_all` must be a single logical value (TRUE or FALSE).", call. = FALSE)
  }

  n_rows <- nrow(data)
  is_num <- vapply(data[vars], is.numeric, logical(1))
  numeric_vars <- vars[is_num]

  # ---------------------------------------------------------------------------
  # 1 & 2. Per-variable missingness and univariate outliers
  # ---------------------------------------------------------------------------
  check_cols <- list()
  miss_mat <- matrix(0L, nrow = n_rows, ncol = length(vars))
  colnames(miss_mat) <- vars

  run_uni <- !is.null(univariate_method) && length(numeric_vars) > 0L
  uni_mat <- matrix(NA_integer_, nrow = n_rows, ncol = length(numeric_vars))
  colnames(uni_mat) <- numeric_vars

  for (j in seq_along(vars)) {
    v <- vars[j]
    col_j <- data[[v]]

    miss_flag <- if (n_rows > 0L) as.integer(is.na(col_j)) else integer(0L)
    miss_mat[, j] <- miss_flag
    check_cols[[paste0(v, "_missing")]] <- miss_flag

    if (is_num[[v]] && !is.null(univariate_method)) {
      uni_flag <- rep(NA_integer_, n_rows)

      if (n_rows > 0L) {
        raw_vec <- as.numeric(col_j)
        eval_vec <- raw_vec
        is_inf <- is.infinite(raw_vec)
        if (any(is_inf)) {
          eval_vec[is_inf] <- NA_real_
        }

        if (sum(!is.na(eval_vec)) > 0L) {
          chk <- tryCatch(
            suppressWarnings(
              performance::check_outliers(
                eval_vec,
                method = univariate_method,
                threshold = univariate_threshold
              )
            ),
            error = function(e) e
          )

          if (inherits(chk, "error")) {
            warning(
              sprintf("Univariate outlier check failed for `%s`: %s", v, conditionMessage(chk)),
              call. = FALSE
            )
          } else {
            flags_lgl <- as.logical(chk)
            flags_lgl[is.na(eval_vec)] <- NA
            uni_flag <- as.integer(flags_lgl)
          }
        }
      }

      uni_mat[, v] <- uni_flag
      check_cols[[paste0(v, "_outlier_uni")]] <- uni_flag
    }
  }

  # ---------------------------------------------------------------------------
  # 3. Multivariate outliers (with temporary mice::mice() imputation if needed)
  # ---------------------------------------------------------------------------
  outlier_mv <- rep(NA_integer_, n_rows)
  mv_vars <- character(0L)
  mv_imputed <- FALSE

  if (!is.null(multivariate_method) && n_rows > 0L && length(numeric_vars) >= 2L) {
    num_df <- as.data.frame(
      lapply(data[numeric_vars], function(col) {
        x <- as.numeric(col)
        x[is.infinite(x)] <- NA_real_
        x
      }),
      stringsAsFactors = FALSE
    )
    colnames(num_df) <- numeric_vars

    # Exclude numeric variables that are completely missing
    has_any_obs <- vapply(num_df, function(x) any(!is.na(x)), logical(1))
    mv_vars <- numeric_vars[has_any_obs]

    if (length(mv_vars) >= 2L && n_rows > length(mv_vars)) {
      mv_df <- num_df[, mv_vars, drop = FALSE]
      row_all_na <- rowSums(!is.na(mv_df)) == 0L

      if (!anyNA(mv_df)) {
        m_chk <- tryCatch(
          suppressWarnings(
            performance::check_outliers(
              mv_df,
              method = multivariate_method,
              threshold = multivariate_threshold
            )
          ),
          error = function(e) e
        )

        if (inherits(m_chk, "error")) {
          warning(
            sprintf("Multivariate outlier check failed: %s", conditionMessage(m_chk)),
            call. = FALSE
          )
        } else {
          outlier_mv <- as.integer(as.logical(m_chk))
        }
      } else {
        # Temporarily impute missing numeric data with mice::mice()
        imp <- tryCatch(
          suppressWarnings(
            mice::mice(
              mv_df,
              m = impute_m,
              printFlag = FALSE,
              seed = if (is.null(impute_seed)) NA else impute_seed
            )
          ),
          error = function(e) e
        )

        if (inherits(imp, "error")) {
          warning(
            sprintf(
              "Temporary mice imputation failed for multivariate outlier check: %s",
              conditionMessage(imp)
            ),
            call. = FALSE
          )
        } else {
          mv_imputed <- TRUE
          mv_flags_mat <- matrix(NA, nrow = n_rows, ncol = impute_m)
          mv_err <- NULL

          for (k in seq_len(impute_m)) {
            comp_k <- mice::complete(imp, action = k)

            # Guard against any residual NAs left by mice (e.g., constant columns)
            if (anyNA(comp_k)) {
              for (cn in colnames(comp_k)) {
                if (anyNA(comp_k[[cn]])) {
                  med <- stats::median(comp_k[[cn]], na.rm = TRUE)
                  comp_k[[cn]][is.na(comp_k[[cn]])] <- med
                }
              }
            }

            m_chk_k <- tryCatch(
              suppressWarnings(
                performance::check_outliers(
                  comp_k,
                  method = multivariate_method,
                  threshold = multivariate_threshold
                )
              ),
              error = function(e) e
            )

            if (inherits(m_chk_k, "error")) {
              mv_err <- conditionMessage(m_chk_k)
              break
            }
            mv_flags_mat[, k] <- as.logical(m_chk_k)
          }

          if (!is.null(mv_err)) {
            warning(
              sprintf("Multivariate outlier check failed: %s", mv_err),
              call. = FALSE
            )
          } else {
            mv_prop <- rowMeans(mv_flags_mat, na.rm = TRUE)
            outlier_mv <- as.integer(mv_prop >= 0.5)
            outlier_mv[is.nan(mv_prop) | row_all_na] <- NA_integer_
          }
        }
      }
    }
  }

  # ---------------------------------------------------------------------------
  # 4. Summary columns, flag table attribute, and logical return vector
  # ---------------------------------------------------------------------------
  n_missing <- if (n_rows > 0L) as.integer(rowSums(miss_mat)) else integer(0L)

  n_outliers_uni <- if (!run_uni) {
    rep(NA_integer_, n_rows)
  } else if (n_rows == 0L) {
    integer(0L)
  } else {
    as.integer(rowSums(uni_mat == 1L, na.rm = TRUE))
  }

  check_flag <- if (n_rows == 0L) {
    integer(0L)
  } else {
    as.integer(
      (n_missing > 0L) |
        (!is.na(n_outliers_uni) & n_outliers_uni > 0L) |
        (!is.na(outlier_mv) & outlier_mv == 1L)
    )
  }

  check_cols$n_missing <- n_missing
  check_cols$n_outliers_uni <- n_outliers_uni
  check_cols$outlier_mv <- outlier_mv
  check_cols$check_data <- check_flag

  checks_df <- as.data.frame(check_cols, stringsAsFactors = FALSE, check.names = FALSE)

  if (keep_all) {
    flag_tbl <- cbind(as.data.frame(data, stringsAsFactors = FALSE, check.names = FALSE), checks_df)
  } else if (!is.null(id_col)) {
    id_df <- as.data.frame(data[, id_col, drop = FALSE], stringsAsFactors = FALSE, check.names = FALSE)
    flag_tbl <- cbind(id_df, checks_df)
  } else {
    flag_tbl <- checks_df
  }

  rownames(flag_tbl) <- NULL

  if (was_tibble) {
    flag_tbl <- tibble::as_tibble(flag_tbl)
  }

  # Store lightweight metadata for print.check_data() (only raw values of flagged rows)
  flagged_idx <- which(check_flag == 1L)
  flagged_raw <- if (length(flagged_idx) > 0L && length(numeric_vars) > 0L) {
    raw_sub <- as.data.frame(
      data[flagged_idx, numeric_vars, drop = FALSE],
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
    rownames(raw_sub) <- as.character(flagged_idx)
    raw_sub
  } else {
    NULL
  }

  out <- as.logical(check_flag)
  attr(out, "data") <- flag_tbl
  attr(out, "check_data_meta") <- list(
    n_rows = as.integer(n_rows),
    vars = vars,
    numeric_vars = numeric_vars,
    mv_vars = mv_vars,
    id_col = id_col,
    check_cols = names(check_cols),
    univariate_method = univariate_method,
    multivariate_method = multivariate_method,
    impute_m = impute_m,
    mv_imputed = mv_imputed,
    flagged_idx = as.integer(flagged_idx),
    flagged_raw = flagged_raw
  )
  class(out) <- c("check_data", "logical")

  out
}

#' @rdname check_data
#' @md
#' @param x A `"check_data"` object returned by `check_data()`.
#' @param n Maximum number of flagged rows to display. Default is `20` (use
#'   `Inf` to show all flagged rows).
#' @param ... Additional arguments passed to underlying methods.
#' @return Invisibly returns `x` (for `print()`).
#' @export
print.check_data <- function(x, n = 20, ...) {
  tbl <- attr(x, "data")
  meta <- attr(x, "check_data_meta")
  if (is.null(tbl) || is.null(meta) || length(x) != nrow(tbl)) {
    print(as.logical(x), ...)
    return(invisible(x))
  }

  n_rows <- nrow(tbl)
  vars <- meta$vars
  num_vars <- meta$numeric_vars
  mv_vars <- if (length(meta$mv_vars) > 0L) meta$mv_vars else num_vars
  id_col <- meta$id_col

  flagged_idx <- which(as.logical(x))
  n_flagged <- length(flagged_idx)
  pct_flagged <- if (n_rows > 0L) 100 * n_flagged / n_rows else 0

  cat("\n=== check_data Summary ===\n")
  cat(sprintf(
    "Rows: %d | Variables checked: %d (%s) | Flagged rows: %d (%.1f%%)\n",
    n_rows,
    length(vars),
    paste(vars, collapse = ", "),
    n_flagged,
    pct_flagged
  ))

  uni_label <- if (is.null(meta$univariate_method)) {
    "none"
  } else {
    paste(meta$univariate_method, collapse = ", ")
  }
  mv_label <- if (is.null(meta$multivariate_method)) {
    "none"
  } else {
    base_mv <- paste(meta$multivariate_method, collapse = ", ")
    if (isTRUE(meta$mv_imputed)) {
      sprintf("%s (mice m = %d)", base_mv, meta$impute_m)
    } else {
      base_mv
    }
  }
  cat(sprintf("Methods: univariate = %s | multivariate = %s\n", uni_label, mv_label))

  # Column-level % summary across all generated columns
  gen_cols <- intersect(meta$check_cols, colnames(tbl))
  if (length(gen_cols) > 0L) {
    col_n <- integer(length(gen_cols))
    col_pct <- character(length(gen_cols))
    for (j in seq_along(gen_cols)) {
      v_col <- tbl[[gen_cols[j]]]
      if (n_rows == 0L || all(is.na(v_col))) {
        col_n[j] <- NA_integer_
        col_pct[j] <- "NA"
      } else {
        cnt <- as.integer(sum(v_col > 0, na.rm = TRUE))
        col_n[j] <- cnt
        col_pct[j] <- sprintf("%.1f%%", 100 * cnt / n_rows)
      }
    }
    col_summary <- data.frame(
      column = gen_cols,
      n = col_n,
      pct = col_pct,
      stringsAsFactors = FALSE
    )
    cat("\nColumn summary (% of rows > 0):\n")
    print(col_summary, row.names = FALSE, right = FALSE)
  }

  if (n_flagged == 0L) {
    cat("\nOK: No missing data or outliers detected.\n\n")
    return(invisible(x))
  }

  raw_df <- meta$flagged_raw
  miss_str <- character(n_flagged)
  out_vals <- character(n_flagged)

  for (k in seq_len(n_flagged)) {
    i <- flagged_idx[k]

    # Missing variables for this row
    m_vars <- vars[vapply(
      vars,
      function(v) {
        cn <- paste0(v, "_missing")
        cn %in% colnames(tbl) && isTRUE(tbl[[cn]][i] == 1L)
      },
      logical(1)
    )]
    miss_str[k] <- if (length(m_vars) > 0L) paste(m_vars, collapse = ", ") else "-"

    # Univariate outlier variables for this row
    u_vars <- num_vars[vapply(
      num_vars,
      function(v) {
        cn <- paste0(v, "_outlier_uni")
        cn %in% colnames(tbl) && isTRUE(tbl[[cn]][i] == 1L)
      },
      logical(1)
    )]
    has_uni <- length(u_vars) > 0L
    has_mv <- "outlier_mv" %in% colnames(tbl) && isTRUE(tbl$outlier_mv[i] == 1L)

    if (has_uni && has_mv) {
      show_vars <- unique(c(mv_vars, u_vars))
      out_vals[k] <- .format_tagged_values(raw_df, k, show_vars, u_vars = u_vars, mv_vars = mv_vars)
    } else if (has_uni) {
      out_vals[k] <- .format_tagged_values(raw_df, k, u_vars, u_vars = u_vars, mv_vars = character(0L))
    } else if (has_mv) {
      out_vals[k] <- .format_tagged_values(raw_df, k, mv_vars, u_vars = character(0L), mv_vars = mv_vars)
    } else {
      out_vals[k] <- "-"
    }
  }

  summary_tbl <- data.frame(
    row = as.integer(flagged_idx),
    stringsAsFactors = FALSE
  )
  if (!is.null(id_col) && all(id_col %in% colnames(tbl))) {
    id_sub <- as.data.frame(tbl[flagged_idx, id_col, drop = FALSE], stringsAsFactors = FALSE)
    rownames(id_sub) <- NULL
    summary_tbl <- cbind(summary_tbl, id_sub)
  }
  summary_tbl$missing <- miss_str
  summary_tbl$outlier_values <- out_vals

  cat("\nFlagged rows (check_data == 1):\n")
  show_n <- if (is.infinite(n)) n_flagged else min(n_flagged, max(0L, as.integer(n)))
  if (show_n > 0L) {
    print(summary_tbl[seq_len(show_n), , drop = FALSE], row.names = FALSE, right = FALSE)
  }
  if (n_flagged > show_n) {
    cat(sprintf("... and %d more flagged row(s) (use print(x, n = Inf) to show all)\n", n_flagged - show_n))
  }
  cat("\n")

  invisible(x)
}

#' @rdname check_data
#' @md
#' @param row.names Passed to [base::as.data.frame()].
#' @param optional Passed to [base::as.data.frame()].
#' @return For `as.data.frame()`, the binary flag table as a `data.frame`.
#' @export
as.data.frame.check_data <- function(x, row.names = NULL, optional = FALSE, ...) {
  as.data.frame(attr(x, "data"), row.names = row.names, optional = optional, ...)
}

#' @rdname check_data
#' @md
#' @return For `as_tibble()`, the binary flag table as a `tibble`.
#' @exportS3Method tibble::as_tibble
as_tibble.check_data <- function(x, ...) {
  tibble::as_tibble(attr(x, "data"), ...)
}

# Internal helpers ------------------------------------------------------------

.format_tagged_values <- function(raw_df, row_pos, vars, u_vars, mv_vars) {
  if (is.null(raw_df) || length(vars) == 0L) {
    return("-")
  }
  vars <- intersect(vars, colnames(raw_df))
  if (length(vars) == 0L) {
    return("-")
  }
  parts <- vapply(
    vars,
    function(v) {
      val <- raw_df[[v]][row_pos]
      val_str <- if (is.na(val)) {
        "NA"
      } else if (is.numeric(val)) {
        format(signif(val, 4), trim = TRUE, scientific = FALSE)
      } else {
        as.character(val)
      }
      tags <- c(
        if (v %in% u_vars) "uni",
        if (v %in% mv_vars) "mv"
      )
      if (length(tags) > 0L) {
        sprintf("%s = %s (%s)", v, val_str, paste(tags, collapse = ", "))
      } else {
        sprintf("%s = %s", v, val_str)
      }
    },
    character(1)
  )
  paste(parts, collapse = ", ")
}

.validate_outlier_method <- function(method, choices, arg_name) {
  if (is.null(method)) {
    return(NULL)
  }
  if (!is.character(method) || length(method) == 0L || anyNA(method)) {
    stop(
      sprintf("`%s` must be NULL, 'none', or a character vector of valid methods.", arg_name),
      call. = FALSE
    )
  }
  method <- unique(method)
  if (length(method) == 1L && identical(method, "none")) {
    return(NULL)
  }
  if ("none" %in% method) {
    stop(sprintf("`%s` cannot combine 'none' with other methods.", arg_name), call. = FALSE)
  }
  bad <- setdiff(method, choices)
  if (length(bad) > 0L) {
    stop(
      sprintf(
        "Invalid `%s`: %s. Valid choices are: %s (or NULL / 'none').",
        arg_name,
        paste(bad, collapse = ", "),
        paste(choices, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  method
}

.validate_outlier_threshold <- function(threshold, arg_name) {
  if (is.null(threshold)) {
    return(invisible(NULL))
  }
  if (is.numeric(threshold)) {
    if (length(threshold) != 1L || is.na(threshold) || !is.finite(threshold)) {
      stop(
        sprintf("Numeric `%s` must be a single finite number.", arg_name),
        call. = FALSE
      )
    }
    return(invisible(NULL))
  }
  if (is.list(threshold)) {
    if (length(threshold) == 0L || is.null(names(threshold)) || any(!nzchar(names(threshold)))) {
      stop(
        sprintf("List `%s` must be a non-empty named list (e.g., list(zscore_robust = 3.5)).", arg_name),
        call. = FALSE
      )
    }
    return(invisible(NULL))
  }
  stop(
    sprintf("`%s` must be NULL, a single finite number, or a named list.", arg_name),
    call. = FALSE
  )
}
