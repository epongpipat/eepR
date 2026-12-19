#' get_3dstats
#' @description obtain summary metrics of data file from discrete segmentation. summary metrics include non-zero voxels, min, max, median, mean
#' @concept neuroimaging
#' @family neuroimaging helpers
#' @param in_data input path to data nifti file
#' @param in_dseg input path to discrete segmentation nifti file
#' @param in_lut input path to look up table
#' @param out_path optional output path to save stats tsv file (default: NULL)
#' @param overwrite logical flag to overwrite (default: FALSE)
#'
#' @return A data.frame of regional 3D summary statistics; optionally writes it to \code{out_path}.
#' @export
#' @import dplyr
#' @importFrom RNifti readNifti
#' @importFrom RNifti pixdim
get_3dstats <- function(in_data, in_dseg, in_lut = NULL, out_path = NULL, overwrite = FALSE) {
  if (!is.null(out_path) && !safe_to_write(out_path, overwrite)) {
    return(invisible(NULL))
  }

  cat('read data', '\n')
  dseg <- readNifti(in_dseg)
  data <- readNifti(in_data)

  keys <- sort(unique(as.numeric(dseg)))
  keys <- keys[!is.na(keys) & keys != 0]

  # checks
  if (!identical(dim(dseg), dim(data))) {
    stop(sprintf('dimensions do not match (dim1: %s; dim2: %s)', paste0(dim(dseg), collapse = ','), paste0(dim(data), collapse = ',')))
  }

  if (length(pixdim(dseg)) != length(pixdim(data)) || any(abs(pixdim(dseg) - pixdim(data)) > 1e-4)) {
    stop(sprintf('voxel dimensions do not match (pixdim1: %s; pixdim2: %s)', paste0(pixdim(dseg), collapse = ','), paste0(pixdim(data), collapse = ',')))
  }

  # main
  cat('extract stats', '\n')
  if (length(keys) == 0L) {
    df_stat <- data.frame(
      index = numeric(0), nzvoxel = integer(0), nzmin = numeric(0),
      nzmax = numeric(0), nzmean = numeric(0), nzmedian = numeric(0), nzsd = numeric(0)
    )
  } else {
    df_stat <- lapply(seq_along(keys), function(k) {
      vals <- data[!is.na(dseg) & dseg == keys[k] & !is.na(data) & data != 0]
      n_vals <- length(vals)
      data.frame(
        index = keys[k],
        nzvoxel = n_vals,
        nzmin = if (n_vals > 0L) min(vals) else NA_real_,
        nzmax = if (n_vals > 0L) max(vals) else NA_real_,
        nzmean = if (n_vals > 0L) mean(vals) else NA_real_,
        nzmedian = if (n_vals > 0L) stats::median(vals) else NA_real_,
        nzsd = if (n_vals > 1L) stats::sd(vals) else NA_real_
      )
    }) |>
      dplyr::bind_rows() |>
      dplyr::arrange(index)
  }

  if (!is.null(in_lut)) {
    df_lut <- utils::read.delim(in_lut)
    df <- dplyr::right_join(df_lut, df_stat, by = "index")
  } else {
    df <- df_stat
  }

  if (!is.null(out_path)) {
    cat('write stats', '\n')
    utils::write.table(df, out_path, row.names = FALSE, sep = '\t', quote = FALSE)
  }
  return(df)
}

# if (!interactive()) {
#   library(argparse)
#   parser <- argparse::ArgumentParser()
#   parser$add_argument('--in-data', help = 'input path to data nifti file', required = TRUE)
#   parser$add_argument('--in-dseg', help = 'input path to discrete segmentation nifti file', required = TRUE)
#   parser$add_argument('--in-lut', help = 'input path to look up table in BIDS format', required = TRUE)
#   parser$add_argument('-o', '--out-path', help = 'output path to save stats in tsv format', required = TRUE)
#   parser$add_argument('--overwrite', help = 'flag to overwrite', default = 0, choices = c(0, 1))
#   args <- parser$parse_args()
#   get_3dstats(args$in_data, args$in_dseg, args$in_lut, args$out_path, args$overwrite)
# }

