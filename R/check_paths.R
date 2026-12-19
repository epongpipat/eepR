
#' check_in_paths
#' @concept r_helper
#' @family path helpers
#' @param paths paths to check
#'
#' @return Invisibly returns \code{NULL}; errors if any input path is missing.
#' @export
#' @importFrom glue glue
#' @examples
#' check_in_paths(tempdir())
check_in_paths <- function(paths) {
  if (length(paths) == 0) {
    stop('no input paths found')
  }
  for (i in seq_along(paths)) {
    if (!file.exists(paths[[i]])) {
      stop(glue("path does not exist ({paths[[i]]})"))
    }
  }
  invisible(NULL)
}

#' check_out_paths
#' @concept r_helper
#' @family path helpers
#' @param paths paths to check
#' @param overwrite logical (or 0/1) flag indicating whether overwriting existing paths is allowed (default: FALSE)
#'
#' @return Invisibly returns \code{NULL}; errors or warns if output paths already exist.
#' @export
#' @importFrom glue glue
#' @examples
#' check_out_paths(file.path(tempdir(), "new-file.txt"))
check_out_paths <- function(paths, overwrite = FALSE) {
  if (length(paths) == 0) {
    stop('no output paths found')
  }
  if (length(overwrite) != 1L || is.na(overwrite) || !(is.logical(overwrite) || (is.numeric(overwrite) && overwrite %in% c(0, 1)))) {
    stop("overwrite must be a single logical value (TRUE/FALSE) or 0/1")
  }
  overwrite_flag <- as.logical(overwrite)
  for (i in seq_along(paths)) {
    if (file.exists(paths[[i]]) && !overwrite_flag) {
      stop(glue("path already exists and overwrite is FALSE ({paths[[i]]})"))
    } else if (file.exists(paths[[i]]) && overwrite_flag) {
      warning(glue("overwriting, path already exists and overwrite is TRUE ({paths[[i]]})"))
    }
  }
  invisible(NULL)
}
