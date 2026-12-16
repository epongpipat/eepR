#' safe_file_rename
#'
#' @param df data.frame of files to rename with at least two columns with the names specificed in in_var and out_var
#' @param in_var column name for input files to be renamed (default: in_path)
#' @param out_var column name for renamed files (default: out_path)
#' @param overwrite flag to overwrite output file if exists (default: FALSE)
#' @param print flag to print only - dry run (default: FALSE)
#' @concept r_helper
#' @returns
#' @export
#' @importFrom eepR safe_to_write
#' @importFrom glue glue
#' @examples
safe_file_rename <- function(df, in_var = 'in_path', out_var = 'out_path', overwrite = FALSE, print = FALSE) {
  # checks
  if (ncol(df) < 2) {
    stop('df must have at least two columns with the variables specified in_var and out_var')
  }

  if (sum(colnames(df) %in% in_var) == 0) {
    stop(glue('missing column in df (in_var: {in_var})'))
  }

  if (sum(colnames(df) %in% out_var) == 0) {
    stop(glue('missing column in df (out_var: {out_var})'))
  }

  for (i in 1:nrow(df)) {
    cat(i, '\n', df[i, in_var], '\n', df[i, out_var], '\n')

    if (!file.exists(df[i, in_var])) {
      warning(glue('file does not exist ({in_var}[{i}]: {df[i, in_var]})'))
      next()
    }

    if (print) {
      next()
    }

    if (safe_to_write(df[i, out_var], overwrite)) {
      file.rename(df[i, in_var], df[i, out_var])
    }

  }
}
