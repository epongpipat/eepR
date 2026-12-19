#' @title tidy_colnames
#' @description makes the data.frame have column names that are in tidy format.
#' @family column name helpers
#' @details currently, does the following modifications:
#' 1. lower-case
#' 2. replaces:
#'    - periods with underscores
#'    - space with underscores
#'    - double underscore with one underscore
#'    - parentheses with underscore
#'    - brackets with underscore
#'    - forward and backward slashes with underscore
#'    - dash with underscore
#'    - e_mail with email
#'    - removes trailing white space and trailing underscores
#'
#' @param data data.frame that contains the column names to be converted
#' @import dplyr stringr
#' @return data.frame with tidy column names
#' @export
#'
#' @examples
#' # before
#' colnames(carData::Salaries)
#'
#' # after
#' df <- tidy_colnames(carData::Salaries)
#' colnames(df)
tidy_colnames <- function(data) {
  lifecycle::deprecate_warn("0.5.0", "tidy_colnames()", "janitor::clean_names()")
  colnames(data) <- colnames(data) %>%
    trimws() %>%
    tolower() %>%
    str_remove_all(., "[$]") %>%
    str_replace_all(., "[.]", "_") %>%
    str_replace_all(., "[ ]", "_") %>%
    str_replace_all(., "\\(", "_") %>%
    str_replace_all(., "\\)", "_") %>%
    str_replace_all(., "\\[", "_") %>%
    str_replace_all(., "\\]", "_") %>%
    str_replace_all(., "/", "_") %>%
    str_replace_all(., "\\\\", "_") %>%
    str_replace_all(., "-", "_") %>%
    str_replace_all(., ",", "_") %>%
    str_replace_all(., "\\?", "_") %>%
    str_replace_all(., "e_mail", "email") %>%
    str_replace_all(., "_+", "_") %>%
    str_remove_all(., "^_+|_+$")

  return(data)
}
