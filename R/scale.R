scale_min_max <- function(x) {
  X <- data.matrix(x)
  if (!is.numeric(X)) {
    stop("x must be numeric")
  }
  col_min <- apply(X, 2, function(col) if (all(is.na(col))) NA_real_ else min(col, na.rm = TRUE))
  col_max <- apply(X, 2, function(col) if (all(is.na(col))) NA_real_ else max(col, na.rm = TRUE))
  rng <- col_max - col_min
  Y <- matrix(NA_real_, nrow = nrow(X), ncol = ncol(X), dimnames = dimnames(X))
  for (j in seq_len(ncol(X))) {
    if (!is.na(rng[j]) && rng[j] != 0) {
      Y[, j] <- (X[, j] - col_min[j]) / rng[j]
    } else {
      Y[, j] <- ifelse(is.na(X[, j]), NA_real_, 0)
    }
  }
  attr(Y, "scaled:min") <- col_min
  attr(Y, "scaled:max") <- col_max
  return(Y)
}

scale_unit_vector <- function(x) {
  X <- data.matrix(x)
  if (!is.numeric(X)) {
    stop("x must be numeric")
  }
  col_mean <- apply(X, 2, function(col) if (all(is.na(col))) NA_real_ else mean(col, na.rm = TRUE))
  col_norm <- numeric(ncol(X))
  names(col_norm) <- colnames(X)
  Y <- matrix(NA_real_, nrow = nrow(X), ncol = ncol(X), dimnames = dimnames(X))
  for (j in seq_len(ncol(X))) {
    xc <- X[, j] - col_mean[j]
    norm_j <- sqrt(sum(xc^2, na.rm = TRUE))
    col_norm[j] <- norm_j
    if (!is.na(norm_j) && norm_j != 0) {
      Y[, j] <- xc / norm_j
    } else {
      Y[, j] <- ifelse(is.na(X[, j]), NA_real_, 0)
    }
  }
  attr(Y, "scaled:center") <- col_mean
  attr(Y, "scaled:scale") <- col_norm
  return(Y)
}

