#' plot_steps
#' @concept visualization
#' @param data path to input csv file of subjects by rows (character) OR a data.frame containing the data (required)
#' @param out_path path to save output image (optional)
#' @param subjid columns that identify the rows. if more than one, will combine into key1-value1_key2-value2_...keyN-valueN
#' @param title title of plot
#' @param subtitle subtitle of plot
#'
#' @return ggplot2 heatmap of steps
#' @export
#'
#' @importFrom stringr str_replace_all
#' @importFrom stringr  str_remove
#' @importFrom stringr str_subset
#' @importFrom stringr str_pad
#' @importFrom tidyr pivot_longer
#' @importFrom dplyr group_by
#' @importFrom dplyr summarize
#' @importFrom tidyr separate
#' @importFrom dplyr mutate
#' @importFrom crayon green
#' @importFrom crayon red
#' @importFrom glue glue
#' @import ggplot2
#' @import patchwork
#' @examples
#' df <- data.frame(
#'   sub = c("sub01", "sub02", "sub03"),
#'   `1. Step 1` = c(1, 1, 1),
#'   `2. Step 2` = c(1, 1, 0),
#'   `3. Step 3` = c(1, 0, 0),
#'   check.names = FALSE
#' )
#' plot_steps(df)
plot_steps <- function(data, out_path = NULL, subjid = 'sub', title = NULL, subtitle = NULL) {
  # checks
  if (is.character(data)) {
    if (!file.exists(data)) {
      stop(sprintf("file does not exist (%s)", data))
    }
    df <- utils::read.csv(data, check.names = FALSE)
  } else if (is.data.frame(data)) {
    df <- as.data.frame(data, check.names = FALSE)
  } else {
    stop("data must be a file path (character) or a data.frame")
  }
  colnames(df) <- str_replace_all(colnames(df), '\\.\\.', '. ')
  colnames(df) <- str_remove(colnames(df), '^X(?=[0-9])')

  if (length(subjid) >= 2) {
    # combine as key1-value1_key2-value2_...keyN-valueN
    df[['subjid']] <- apply(df[, subjid, drop = FALSE], 1, function(x) paste(paste0(subjid, '-', x), collapse = '_'))
  } else {
    df[['subjid']] <- as.character(df[[subjid]])
  }

  # remove non-step columns
  step_vars <- str_subset(colnames(df), '\\.\\s')
  if (length(step_vars) == 0L) {
    stop("no step columns found (expected column names containing '. ', e.g. '1. Step 1')")
  }
  df <- df[, c('subjid', step_vars), drop = FALSE]

  df_summary <- df |>
    pivot_longer(cols = -subjid,
                 names_to = 'step',
                 values_to = 'complete') |>
    group_by(step) |>
    summarize(pct_complete = mean(complete, na.rm = TRUE),
              n_complete = sum(complete, na.rm = TRUE),
              has_na = any(is.na(complete))) |>
    separate(col = step, into = c('step_number', 'step_name'), sep = '\\. ', remove = FALSE) |>
    mutate(step_number = as.numeric(step_number))
  df_summary <- df_summary[order(df_summary$step_number), , drop = FALSE]
  step_levels <- df_summary$step
  df_summary$step <- factor(df_summary$step, levels = step_levels)

  cat("\n")
  cat("step:", "\n")
  for (i in seq_len(nrow(df_summary))) {
    if (!df_summary$has_na[i] && isTRUE(df_summary$pct_complete[i] == 1)) {
      symbol <- green("\u2713")
    } else {
      symbol <- red("\u2717")
    }
    cat(symbol, as.character(df_summary$step[i]), '\n')
  }

  df_long <- df |>
    pivot_longer(cols = -subjid,
                 names_to = 'step',
                 values_to = 'complete') |>
    mutate(complete = as.factor(complete)) |>
    separate(col = step, into = c('step_number', 'step_name'), sep = '\\. ', remove = FALSE) |>
    mutate(step_number = as.integer(step_number),
           step = factor(step, levels = step_levels))

  step_mat <- df[, 2:ncol(df), drop = FALSE]
  i <- which(rowMeans(step_mat, na.rm = TRUE) < 1 | rowSums(is.na(step_mat)) > 0)
  if (length(i) > 0) {
    cat("\n")
    cat("steps incomplete:", "\n")
    print(df[i, , drop = FALSE])
    cat('\n')
    cat("no. subjects incomplete:\t", length(i), '\n')
  } else {
    cat("\n")
    cat(green("\u2713"), 'all steps complete', '\n')
  }

  fig_a <- ggplot(df_summary, aes(step, pct_complete, fill = step_number)) +
    geom_col() +
    geom_hline(yintercept = c(0, 1)) +
    theme_minimal() +
    theme(axis.title.y.right = element_text(angle = 90),
          axis.text.x = element_text(angle = 45, vjust = 0, hjust = 0),
    ) +
    scale_fill_gradient(low = '#60efff', high = 'blue') +
    guides(fill = 'none') +
    labs(subtitle = glue("N: {nrow(df)}"),
         y = '% Complete',
         x = NULL) +
    scale_y_continuous(breaks = seq(0, 1, .2), labels = scales::percent, sec.axis = sec_axis(~ . * nrow(df), name = '# Subjects')) +
    scale_x_discrete(position = 'top')

  fig_b <- ggplot(df_long, aes(step, subjid, fill = step_number, alpha = complete)) +
    geom_hline(yintercept = df[['subjid']][i], color = 'red') +
    geom_tile(color = 'white') +
    theme_minimal() +
    scale_fill_gradient(low = '#60efff', high = 'blue') +
    scale_alpha_manual(values = c('0' = 0, '1' = 1), na.value = 0) +
    coord_fixed() +
    scale_x_discrete(labels = df_summary$step_number) +
    scale_y_discrete(limits = rev) +
    labs(y = NULL,
         x = NULL,
         fill = 'Step') +
    guides(fill = 'none', alpha = 'none')

  fig <- (fig_a / fig_b) +
    plot_annotation(title = title,
                    subtitle = subtitle,
                    #caption = paste0(c('steps:', unique(df_long$step)), collapse = '\n'),
                    theme = theme(plot.caption = element_text(hjust = 0)))

  if (!is.null(out_path)) {
    ggsave(out_path, fig)
  }

  return(fig)
}
