#' @title flatten_dimension_all
#' @concept data_wrangle
#' @family dimension flattening helpers
#' @param data multi-dimensional data to completely flattened/reduced to a single dimension
#' @return data that is flattened to a single dimension
#' @export
#' @import dplyr tidyr
#' @importFrom future plan
#' @importFrom furrr future_map
#' @examples
#' x <- array(1:24, dim = c(2, 3, 4))
#' flatten_dimension_all(x)
flatten_dimension_all <- function(data) {
  df <- flatten_dimension(data)

  while (nrow(df) > 0L && (!is.null(dim(df$data[[1]])) || length(df$data[[1]]) > 1L)) {
    df <- df |>
      dplyr::mutate(data = furrr::future_map(data, flatten_dimension)) |>
      tidyr::unnest(cols = data)
  }

  if (nrow(df) > 0L && is.list(df$data)) {
    df <- tidyr::unnest(df, cols = data)
  }

  return(df)
}
