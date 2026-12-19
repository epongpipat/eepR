unscale <- function(x) {
  # 1. Extract attributes before they are lost
  M <- attr(x, "scaled:center")
  S <- attr(x, "scaled:scale")

  # 2. Convert to matrix safely
  # data.matrix handles data frames better than as.matrix for numeric conversion
  X <- data.matrix(x)

  # 3. Standardize parameters (Center = 0, Scale = 1 if missing)
  # We use as.numeric() on M and S to strip any names they might carry
  if (is.null(M)) M <- rep(0, ncol(X)) else M <- as.numeric(M)
  if (is.null(S)) S <- rep(1, ncol(X)) else S <- as.numeric(S)

  # 4. Perform the inverse math
  # We use t() for reliable vectorization across columns
  Y <- t(t(X) * S + M)

  # 5. Final Cleanup: Ensure attributes are NULL
  # Re-assigning to matrix strips extra attributes except dim/dimnames
  Y <- matrix(as.vector(Y), nrow = nrow(X), ncol = ncol(X))
  dimnames(Y) <- dimnames(X)

  return(Y)
}

unscale_min_max <- function(x) {
  min_val <- attr(x, "scaled:min")
  max_val <- attr(x, "scaled:max")

  X <- data.matrix(x)
  if (ncol(X) == 0L) {
    return(X)
  }

  if (is.null(min_val)) min_val <- rep(0, ncol(X)) else min_val <- as.numeric(min_val)
  if (is.null(max_val)) max_val <- rep(1, ncol(X)) else max_val <- as.numeric(max_val)

  Y <- t(t(X) * (max_val - min_val) + min_val)
  Y <- matrix(as.vector(Y), nrow = nrow(X), ncol = ncol(X))
  dimnames(Y) <- dimnames(X)
  return(Y)
}


