#' convert_lut_fs2bids
#' @concept neuroimaging
#' @description converts look up table (LUT) from freesurfer-format (No., Label Name, R, G, B, A) to BIDS-format (index, name, color [hex], alpha)
#' @family neuroimaging helpers
#' @param lut data.frame or input path to look up table in freesurfer format
#' @param out_path output path to look up table in BIDS format (default: NULL)
#' @param overwrite logical flag to overwrite (default: FALSE)
#'
#' @return A data.frame with BIDS-style LUT columns; optionally writes it to \code{out_path}.
#' @import dplyr
#' @importFrom stringr str_to_lower
#' @export
convert_lut_fs2bids <- function(lut, out_path = NULL, overwrite = FALSE) {

  # checks
  if (!is.data.frame(lut) && !(is.character(lut) && length(lut) == 1L && file.exists(lut))) {
    stop('lut must be a data.frame or an existing path to a look-up table in freesurfer format')
  }

  df <- if (is.character(lut)) utils::read.table(lut) else as.data.frame(lut)

  if (ncol(df) < 5L) {
    stop('lut must contain at least 5 columns (index, name, R, G, B)')
  }

  df <- data.frame(
    index = df[[1]],
    name = df[[2]],
    color = str_to_lower(grDevices::rgb(df[[3]], df[[4]], df[[5]], maxColorValue = 255)),
    alpha = 1,
    stringsAsFactors = FALSE
  )
  df$alpha[df$index == 0] <- 0

  if (!is.null(out_path) && safe_to_write(out_path, overwrite)) {
    utils::write.table(df, file = out_path, sep = "\t", row.names = FALSE, col.names = TRUE, quote = FALSE)
    return(invisible(df))
  }

  return(df)
}

#' convet_lut_fs2bids
#' @description Deprecated alias for \code{convert_lut_fs2bids()}.
#' @concept neuroimaging
#' @family neuroimaging helpers
#' @param lut data.frame or input path to look up table in freesurfer format
#' @param out_path output path to look up table in BIDS format (default: NULL)
#' @param overwrite logical flag to overwrite (default: FALSE)
#' @return A data.frame with BIDS-style LUT columns; optionally writes it to \code{out_path}.
#' @importFrom lifecycle deprecate_warn
#' @export
convet_lut_fs2bids <- function(lut, out_path = NULL, overwrite = FALSE) {
  lifecycle::deprecate_warn("0.6.1", "convet_lut_fs2bids()", "convert_lut_fs2bids()")
  convert_lut_fs2bids(lut = lut, out_path = out_path, overwrite = overwrite)
}


# if (!interactive()) {
#   library(argparse)
#   parser <- argparse::ArgumentParser()
#   parser$add_argument('-i', '--in-path', help = 'input path to look up table in freesurfer format', required = TRUE)
#   parser$add_argument('-o', '--out-path', help = 'output path to look up table in BIDS format', required = TRUE)
#   parser$add_argument('--overwrite', help = 'flag to overwrite', default = 0, choices = c(0, 1))
#   args <- parser$parse_args()
#   convet_lut_fs2bids(in_path = args$in_path, out_path = args$out_path, overwrite = args$overwrite)
# }
