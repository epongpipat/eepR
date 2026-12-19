#' @title cor_long
#' @concept stats
#' @family correlation helpers
#' @param data data to correlate and transform to long format
#'
#' @return data.frame
#' @export
#' @import dplyr
#' @importFrom stringr str_pad
#' @importFrom stringr str_length
#' @importFrom stringr str_replace_all
#' @importFrom stringr str_to_title
#' @importFrom tibble rownames_to_column
#' @importFrom tidyr gather
#' @examples
#' cor_long(mtcars)
cor_long <- function(data) {
  n_cols <- ncol(data)
  if (is.null(n_cols) || n_cols == 0L) {
    stop("data must have at least 1 column")
  }
  col_names <- colnames(data)
  if (is.null(col_names)) {
    col_names <- paste0("V", seq_len(n_cols))
  }

  n_pad <- str_pad(string = seq_len(n_cols),
                   width = str_length(n_cols),
                   side = 'left',
                   pad = 0)
  colnames(data) <- paste0(n_pad, ". ", col_names) %>%
    str_replace_all(., "_", " ") %>%
    str_to_title()

  cor_long <- stats::cor(data) %>%
    as.data.frame() %>%
    rownames_to_column(., "var_1") %>%
    gather(., "var_2", "r", -var_1)

  return(cor_long)

}
