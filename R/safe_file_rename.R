#' safe_file_rename
#'
#' @param df data.frame of files to rename with at least two columns with the names specificed in in_var and out_var
#' @param in_var column name for input files to be renamed (default: in_path)
#' @param out_var column name for renamed files (default: out_path)
#' @param overwrite flag to overwrite output file if exists (default: FALSE)
#' @param print flag to print only - dry run (default: FALSE)
#' @concept r_helper
#' @export
#' @importFrom glue glue
#'
safe_file_rename <- function(df, in_var = 'in_path', out_var = 'out_path', overwrite = FALSE, print = FALSE) {
  # checks
  if (ncol(df) < 2) {
    stop('df must have at least two columns with the variables specified in_var and out_var')
  }

  if (!is.character(in_var) || length(in_var) != 1L || !(in_var %in% colnames(df))) {
    stop(glue('missing column in df (in_var: {paste(in_var, collapse = ", ")})'))
  }

  if (!is.character(out_var) || length(out_var) != 1L || !(out_var %in% colnames(df))) {
    stop(glue('missing column in df (out_var: {paste(out_var, collapse = ", ")})'))
  }

  for (i in seq_len(nrow(df))) {
    in_f <- as.character(df[[in_var]][i])
    out_f <- as.character(df[[out_var]][i])
    cat(i, '\n', in_f, '\n', out_f, '\n')

    if (is.na(in_f) || !file.exists(in_f)) {
      warning(glue('file does not exist ({in_var}[{i}]: {in_f})'))
      next()
    }

    if (is.na(out_f)) {
      warning(glue('output path is NA ({out_var}[{i}])'))
      next()
    }

    if (isTRUE(print)) {
      next()
    }

    if (safe_to_write(out_f, overwrite)) {
      ok <- file.rename(in_f, out_f)
      if (!isTRUE(ok)) {
        warning(glue('failed to rename file ({in_f} -> {out_f})'))
      }
    }

  }
}
