#' @title get_time_since_ref_ses
#' @concept data_wrangle
#' @md
#' @description Calculate elapsed time (in years, months, and/or days) for each
#'   session relative to a specified reference session, using session dates
#'   and/or participant ages.
#' @details
#' For each participant (`sub_col`), the function identifies the reference
#' session (`ref_ses`) in `ses_col` and computes signed time intervals from that
#' reference session to every session in `data` (negative values indicate
#' sessions occurring prior to `ref_ses`, zero at `ref_ses`, and positive values
#' after `ref_ses`).
#'
#' When computing intervals from dates (`date_col`), exact duration units from
#' `lubridate` are used:
#' - `years`: `lubridate::interval(ref_date, date) / lubridate::dyears(1)`
#' - `months`: `lubridate::interval(ref_date, date) / lubridate::dmonths(1)`
#' - `days`: `lubridate::interval(ref_date, date) / lubridate::ddays(1)`
#'
#' When computing intervals from ages (`age_col`, assumed to be in years), the
#' equivalent conversion factors are used (`years = age - ref_age`,
#' `months = (age - ref_age) * 12`, `days = (age - ref_age) * 365.25`), matching
#' `lubridate`'s duration definitions (`dyears(1) / dmonths(1) == 12` and
#' `dyears(1) / ddays(1) == 365.25`).
#'
#' With `by = "auto"` (default), a single source is selected for the entire
#' `data.frame` (date and age inputs are never mixed): `date_col` is used
#' whenever it is present and yields at least one non-`NA` interval; otherwise,
#' the function falls back to `age_col` for the entire `data.frame` (if present).
#'
#' @param data A `data.frame` (or tibble) containing longitudinal participant
#'   session data.
#' @param ref_ses Scalar value specifying the reference session in `ses_col`
#'   (e.g., `"M03"`, `"baseline"`, `"ses-01"`). Used in the output column names
#'   as `time_since_<ref_ses>_<unit>`.
#' @param sub_col Character string specifying the participant ID column name.
#'   Default is `"sub"`.
#' @param ses_col Character string specifying the session column name.
#'   Default is `"ses"`.
#' @param date_col Character string (or `NULL`) specifying the date column name.
#'   Default is `"date"`. Accepts `Date`, `POSIXt`, or character/factor ISO-8601
#'   dates.
#' @param age_col Character string (or `NULL`) specifying the numeric age column
#'   name (in years). Default is `"age"`.
#' @param by Character string specifying how to compute time intervals for the
#'   entire `data.frame`: `"auto"` (default; use `date_col` when available and
#'   populated, otherwise fall back to `age_col` for the whole `data.frame`
#'   without mixing sources), `"date"` (use `date_col` only), or `"age"` (use
#'   `age_col` only).
#' @param units Character vector of time units to compute. Any non-empty subset
#'   of `c("years", "months", "days")`. Default is `c("years", "months", "days")`.
#' @param keep_all Logical. If `TRUE` (default), returns all original columns in
#'   `data` along with the new `time_since_<ref_ses>_*` columns. If `FALSE`,
#'   returns only `sub_col`, `ses_col`, and the new `time_since_<ref_ses>_*`
#'   columns.
#'
#' @return A `data.frame` (preserving the input class, row count, and row order)
#'   containing the calculated `time_since_<ref_ses>_years`,
#'   `time_since_<ref_ses>_months`, and/or `time_since_<ref_ses>_days` columns.
#' @export
#' @importFrom lubridate interval dyears dmonths ddays
#'
#' @examples
#' df <- data.frame(
#'   sub = c("s1", "s1", "s1", "s2", "s2"),
#'   ses = c("BL", "M03", "M06", "BL", "M03"),
#'   date = as.Date(c("2020-01-01", "2020-04-01", "2020-07-01", "2020-02-01", NA)),
#'   age = c(25.0, 25.25, 25.5, 30.0, 30.25)
#' )
#'
#' # Default: uses date for the entire data.frame (missing dates remain NA)
#' get_time_since_ref_ses(df, ref_ses = "M03")
#'
#' # Return only sub, ses, and the new time_since_* columns
#' get_time_since_ref_ses(df, ref_ses = "M03", keep_all = FALSE)
#'
#' # Use age for the entire data.frame
#' get_time_since_ref_ses(df, ref_ses = "M03", by = "age")
#'
#' # Use age automatically when date column is absent, with custom column names
#' df_custom <- data.frame(
#'   id = c("s1", "s1"),
#'   visit = c("V1", "V2"),
#'   age_yrs = c(40.0, 41.5)
#' )
#' get_time_since_ref_ses(
#'   df_custom,
#'   ref_ses = "V1",
#'   sub_col = "id",
#'   ses_col = "visit",
#'   age_col = "age_yrs"
#' )
get_time_since_ref_ses <- function(data,
                                   ref_ses,
                                   sub_col = "sub",
                                   ses_col = "ses",
                                   date_col = "date",
                                   age_col = "age",
                                   by = c("auto", "date", "age"),
                                   units = c("years", "months", "days"),
                                   keep_all = TRUE) {
  # Validate data and core arguments
  if (!is.data.frame(data)) {
    stop("`data` must be a data.frame.", call. = FALSE)
  }

  if (missing(ref_ses) || is.null(ref_ses) || length(ref_ses) != 1L || is.na(ref_ses)) {
    stop("`ref_ses` must be a single, non-NA value.", call. = FALSE)
  }

  by <- match.arg(by)

  if (is.null(units) || !is.character(units) || length(units) == 0L || anyNA(units)) {
    stop(
      "`units` must be a non-empty character vector containing 'years', 'months', and/or 'days'.",
      call. = FALSE
    )
  }
  units <- unique(match.arg(units, choices = c("years", "months", "days"), several.ok = TRUE))

  if (!is.logical(keep_all) || length(keep_all) != 1L || is.na(keep_all)) {
    stop("`keep_all` must be TRUE or FALSE.", call. = FALSE)
  }

  if (!is.character(sub_col) || length(sub_col) != 1L || is.na(sub_col) || !(sub_col %in% colnames(data))) {
    stop(sprintf("`sub_col` ('%s') was not found in `data`.", as.character(sub_col)[1L]), call. = FALSE)
  }
  if (!is.character(ses_col) || length(ses_col) != 1L || is.na(ses_col) || !(ses_col %in% colnames(data))) {
    stop(sprintf("`ses_col` ('%s') was not found in `data`.", as.character(ses_col)[1L]), call. = FALSE)
  }

  if (!is.null(date_col) && (!is.character(date_col) || length(date_col) != 1L || is.na(date_col))) {
    stop("`date_col` must be a single character string or NULL.", call. = FALSE)
  }
  if (!is.null(age_col) && (!is.character(age_col) || length(age_col) != 1L || is.na(age_col))) {
    stop("`age_col` must be a single character string or NULL.", call. = FALSE)
  }

  has_date <- !is.null(date_col) && (date_col %in% colnames(data))
  has_age <- !is.null(age_col) && (age_col %in% colnames(data))

  if (!missing(date_col) && !is.null(date_col) && !has_date) {
    stop(sprintf("`date_col` ('%s') was not found in `data`.", date_col), call. = FALSE)
  }
  if (!missing(age_col) && !is.null(age_col) && !has_age) {
    stop(sprintf("`age_col` ('%s') was not found in `data`.", age_col), call. = FALSE)
  }

  if (by == "date" && !has_date) {
    stop(
      sprintf("`by = 'date'` requires `date_col` ('%s') to exist in `data`.", as.character(date_col)[1L]),
      call. = FALSE
    )
  }
  if (by == "age" && !has_age) {
    stop(
      sprintf("`by = 'age'` requires `age_col` ('%s') to exist in `data`.", as.character(age_col)[1L]),
      call. = FALSE
    )
  }
  if (by == "auto" && !has_date && !has_age) {
    stop(
      sprintf(
        "Neither `date_col` ('%s') nor `age_col` ('%s') was found in `data`.",
        if (is.null(date_col)) "NULL" else date_col,
        if (is.null(age_col)) "NULL" else age_col
      ),
      call. = FALSE
    )
  }

  # Identify reference session rows
  ses_vec <- data[[ses_col]]
  is_ref <- !is.na(ses_vec) & (as.character(ses_vec) == as.character(ref_ses))
  if (!any(is_ref)) {
    avail_ses <- unique(as.character(ses_vec[!is.na(ses_vec)]))
    stop(
      sprintf(
        "`ref_ses` ('%s') was not found in `%s`. Available sessions: %s",
        as.character(ref_ses),
        ses_col,
        if (length(avail_ses) > 0L) paste(avail_ses, collapse = ", ") else "<none>"
      ),
      call. = FALSE
    )
  }

  # Helper to extract a single reference value per subject while preserving type
  extract_ref_values <- function(sub_vec, val_vec, is_ref_mask, col_name) {
    ref_idx <- which(is_ref_mask & !is.na(sub_vec))
    ref_subs <- sub_vec[ref_idx]
    ref_vals <- val_vec[ref_idx]

    if (!anyDuplicated(ref_subs)) {
      unique_subs <- ref_subs
      out_vals <- ref_vals
    } else {
      grp_indices <- split(seq_along(ref_subs), ref_subs, drop = TRUE)
      unique_subs <- ref_subs[vapply(grp_indices, `[`, integer(1L), 1L)]
      out_vals <- val_vec[rep(NA_integer_, length(grp_indices))]
      conflict_subs <- character(0)

      for (i in seq_along(grp_indices)) {
        v <- ref_vals[grp_indices[[i]]]
        v_non_na <- unique(v[!is.na(v)])
        if (length(v_non_na) == 1L) {
          out_vals[i] <- v_non_na
        } else if (length(v_non_na) > 1L) {
          conflict_subs <- c(conflict_subs, as.character(unique_subs[i]))
        }
      }

      if (length(conflict_subs) > 0L) {
        stop(
          sprintf(
            "Multiple conflicting '%s' values found in reference session '%s' for subject(s): %s",
            col_name,
            as.character(ref_ses),
            paste(conflict_subs, collapse = ", ")
          ),
          call. = FALSE
        )
      }
    }

    match_idx <- match(sub_vec, unique_subs)
    match_idx[is.na(sub_vec)] <- NA_integer_
    out_vals[match_idx]
  }

  sub_vec <- data[[sub_col]]

  # Compute date-based intervals
  use_date <- (by == "date") || (by == "auto" && has_date)
  date_results <- NULL

  if (use_date) {
    cur_date <- data[[date_col]]
    if (is.factor(cur_date)) {
      cur_date <- as.character(cur_date)
    }
    if (!inherits(cur_date, c("Date", "POSIXt")) && !is.character(cur_date) && !all(is.na(cur_date))) {
      stop(
        sprintf(
          "`date_col` ('%s') must be a Date, POSIXt, or character vector (got %s).",
          date_col,
          paste(class(cur_date), collapse = "/")
        ),
        call. = FALSE
      )
    }
    ref_date <- extract_ref_values(sub_vec, cur_date, is_ref, date_col)
    iv <- lubridate::interval(ref_date, cur_date)
    date_results <- list(
      years = if ("years" %in% units) as.numeric(iv / lubridate::dyears(1)) else NULL,
      months = if ("months" %in% units) as.numeric(iv / lubridate::dmonths(1)) else NULL,
      days = if ("days" %in% units) as.numeric(iv / lubridate::ddays(1)) else NULL
    )
  }

  # Use age for the whole data.frame if requested, or if date is absent / yields all-NA intervals
  use_age <- (by == "age") ||
    (by == "auto" && has_age && (!use_date || all(is.na(date_results[[units[1L]]]))))

  if (use_age) {
    cur_age <- data[[age_col]]
    if (!is.numeric(cur_age)) {
      stop(sprintf("`age_col` ('%s') must be numeric.", age_col), call. = FALSE)
    }
    ref_age <- extract_ref_values(sub_vec, cur_age, is_ref, age_col)
    age_diff <- cur_age - ref_age
    results <- list(
      years = if ("years" %in% units) as.numeric(age_diff) else NULL,
      months = if ("months" %in% units) as.numeric(age_diff * 12) else NULL,
      days = if ("days" %in% units) as.numeric(age_diff * 365.25) else NULL
    )
  } else {
    results <- date_results
  }

  # Attach new columns
  out <- data
  new_cols <- character(length(units))
  for (i in seq_along(units)) {
    u <- units[i]
    col_name <- paste0("time_since_", ref_ses, "_", u)
    new_cols[i] <- col_name
    out[[col_name]] <- results[[u]]
  }

  if (!keep_all) {
    out <- out[, c(sub_col, ses_col, new_cols), drop = FALSE]
  }

  return(out)
}
