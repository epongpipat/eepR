#' extract_brain_slice
#' @concept neuroimaging
#' @family neuroimaging helpers
#' @param data 3D brain data
#' @param dir direction to extract slice (choices: i, j, or k)
#' @param slice integer from 1 to slice max
#'
#' @return data.frame of the slice in long format (columns: x, y, value)
#' @export
#' @import dplyr
#' @import tidyr
#' @import stringr
#'
#' @examples
#' brain <- array(1:27, dim = c(3, 3, 3))
#' extract_brain_slice(brain, dir = "k", slice = 2)
extract_brain_slice <- function(data, dir, slice) {
  # checks
  if (is.null(data)) {
    stop("data is null")
  }

  dims <- dim(data)
  if (length(dims) != 3L) {
    dim_str <- if (is.null(dims)) "NULL" else paste(dims, collapse = "x")
    stop(sprintf("invalid dim (%s). must be 3 dimensions", dim_str))
  }

  dirs <- c('i', 'j', 'k')
  if (!is.character(dir) || length(dir) != 1L || !(dir %in% dirs)) {
    stop(sprintf('invalid dir (%s). dir must be either: i, j, or k', paste(dir, collapse = ", ")))
  }

  slice_max <- dims[which(dirs == dir)]
  if (!is.numeric(slice) || length(slice) != 1L || is.na(slice) || !(slice %in% seq_len(slice_max))) {
    stop(sprintf("invalid slice. must be an integer from 1 to %s", slice_max))
  }

  # main (preserve remaining 2 dimensions even when singleton or named)
  if (dir == 'i') {
    mat <- matrix(as.numeric(data[slice, , , drop = TRUE]), nrow = dims[2], ncol = dims[3])
  } else if (dir == 'j') {
    mat <- matrix(as.numeric(data[, slice, , drop = TRUE]), nrow = dims[1], ncol = dims[3])
  } else if (dir == 'k') {
    mat <- matrix(as.numeric(data[, , slice, drop = TRUE]), nrow = dims[1], ncol = dims[2])
  }

  df <- tibble::tibble(
    x = rep(seq_len(nrow(mat)), times = ncol(mat)),
    y = rep(seq_len(ncol(mat)), each = nrow(mat)),
    value = as.vector(mat)
  )
  vals_num <- as.numeric(data)
  attr(df, 'extra_info') <- list(
    dir = dir,
    slice = slice,
    min = if (all(is.na(vals_num))) NA_real_ else min(vals_num, na.rm = TRUE),
    max = if (all(is.na(vals_num))) NA_real_ else max(vals_num, na.rm = TRUE)
  )
  return(df)
}
