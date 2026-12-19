#' @title flatten_dimension
#' @concept data_wrangle
#' @family dimension flattening helpers
#' @param data multi-dimensional data to be flattened/reduced by a single dimension
#'
#' @return data that is flattened/reduced by a single dimension
#' @export
#' @import dplyr
#' @importFrom rlang :=
#' @examples
#' x <- array(1:24, dim = c(2, 3, 4))
#' flattened_once <- flatten_dimension(x)
#' str(flattened_once)
flatten_dimension <- function(data) {

  starting_letter <- 9 # start lettering at i rather than a

  data_dim <- dim(data)

  if (is.null(data_dim)) {
    n_dim <- 1L
    n_last_dim <- length(data)
  } else {
    n_dim <- length(data_dim)
    n_last_dim <- data_dim[n_dim]
  }

  letter_idx <- starting_letter + n_dim - 1L
  last_dim_letter <- if (letter_idx <= 26L) letters[letter_idx] else paste0("dim_", n_dim)

  slice_list <- vector("list", n_last_dim)
  for (i in seq_len(n_last_dim)) {
    if (n_dim == 1L) {
      temp_data <- data[i]
    } else {
      idx_args <- c(rep(list(quote(expr = )), n_dim - 1L), list(i, drop = FALSE))
      temp_data <- do.call(`[`, c(list(data), idx_args))
      if (n_dim > 2L) {
        dim(temp_data) <- data_dim[-n_dim]
      } else {
        dim(temp_data) <- NULL
      }
    }
    slice_list[[i]] <- temp_data
  }

  df <- tibble::tibble(!!last_dim_letter := seq_len(n_last_dim),
                       data = slice_list)

  return(df)

}
