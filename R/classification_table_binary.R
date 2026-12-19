classification_table_binary <- function(actual, predicted) {
  to_binary_num <- function(v) {
    if (is.list(v)) v <- unlist(v)
    if (is.factor(v)) v <- as.character(v)
    as.numeric(v)
  }
  actual <- to_binary_num(actual)
  predicted <- to_binary_num(predicted)

  if (length(actual) != length(predicted)) {
    stop(sprintf("actual (length %d) and predicted (length %d) must have the same length", length(actual), length(predicted)))
  }

  total <- length(actual)
  df <- tibble::tibble(actual = actual, predicted = predicted) |>
    dplyr::mutate(response_type = dplyr::case_when(
      actual == 1 & predicted == 1 ~ "true_positive",
      actual == 1 & predicted == 0 ~ "false_negative",
      actual == 0 & predicted == 1 ~ "false_positive",
      actual == 0 & predicted == 0 ~ "true_negative"
    )) |>
    dplyr::group_by(response_type) |>
    dplyr::summarize(count = dplyr::n(), .groups = "drop")

  n_true <- sum(df$count[stringr::str_detect(df$response_type, "true") %in% TRUE], na.rm = TRUE)
  n_false <- sum(df$count[stringr::str_detect(df$response_type, "false") %in% TRUE], na.rm = TRUE)

  df <- df |>
    tibble::add_row(response_type = "true", count = n_true) |>
    tibble::add_row(response_type = "false", count = n_false) |>
    dplyr::mutate(rate = count / total)

  return(df)
}
