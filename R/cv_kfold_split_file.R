#' cv_kfold_split_file
#' @family cross-validation helpers
#'
#' @param x_path path to predictor CSV file
#' @param y_path path to outcome CSV file
#' @param k_fold number of folds
#' @param out_dir output directory for split CSV files
#' @param seed optional integer random seed for reproducible fold shuffling (default: NULL)
#'
#' @return Invisibly returns \code{NULL}; writes k-fold train/test CSV files to \code{out_dir}.
#' @export
#' @importFrom stringr str_pad
#' @importFrom glue glue
#'
#' @examples
#' \dontrun{
#' tmp <- tempdir()
#' x_path <- file.path(tmp, "x.csv")
#' y_path <- file.path(tmp, "y.csv")
#' write.csv(iris[, 1:4], x_path, row.names = FALSE)
#' write.csv(iris["Species"], y_path, row.names = FALSE)
#' cv_kfold_split_file(x_path, y_path, k_fold = 5, out_dir = file.path(tmp, "cv"))
#' }
cv_kfold_split_file <- function(x_path, y_path, k_fold, out_dir, seed = NULL) {

  stop_if_dne(x_path)
  stop_if_dne(y_path)

  n_pad <- 3
  k_fold_pad <- str_pad(k_fold, n_pad, "left", 0)

  x <- utils::read.csv(x_path)
  y <- utils::read.csv(y_path)

  n_rows <- nrow(x)
  if (n_rows != nrow(y)) {
    stop(glue("number of rows in x ({n_rows}) and y ({nrow(y)}) do not match."))
  }
  if (!is.numeric(k_fold) || length(k_fold) != 1L || is.na(k_fold) || k_fold < 2 || k_fold > n_rows) {
    stop(glue("k_fold must be an integer between 2 and nrow(x) ({n_rows})."))
  }

  mkdir_if_dne(out_dir)

  out_file <- glue("{out_dir}/x.csv")
  stop_if_e(out_file)
  file.copy(x_path, out_file)

  out_file <- glue("{out_dir}/y.csv")
  stop_if_e(out_file)
  file.copy(y_path, out_file)

  if (!is.null(seed)) {
    set.seed(seed)
  }
  cv_idx <- sample(rep(seq_len(k_fold), length.out = n_rows))

  for (i in seq_len(k_fold)) {
    i_pad <- str_pad(i, n_pad, "left", 0)

    cv_out_dir <- glue("{out_dir}/cv-kfold-{k_fold_pad}-{i_pad}")
    mkdir_if_dne(cv_out_dir)

    x_train <- x[cv_idx != i, , drop = FALSE]
    x_test <- x[cv_idx == i, , drop = FALSE]
    y_train <- y[cv_idx != i, , drop = FALSE]
    y_test <- y[cv_idx == i, , drop = FALSE]

    out_path <- glue("{cv_out_dir}/x_train.csv")
    stop_if_e(out_path)
    utils::write.csv(x_train, out_path, row.names = FALSE)

    out_path <- glue("{cv_out_dir}/x_test.csv")
    stop_if_e(out_path)
    utils::write.csv(x_test, out_path, row.names = FALSE)

    out_path <- glue("{cv_out_dir}/y_train.csv")
    stop_if_e(out_path)
    utils::write.csv(y_train, out_path, row.names = FALSE)

    out_path <- glue("{cv_out_dir}/y_test.csv")
    stop_if_e(out_path)
    utils::write.csv(y_test, out_path, row.names = FALSE)
  }

  invisible(NULL)
}
