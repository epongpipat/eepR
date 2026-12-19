predict_binary_probability <- function(model, x, s = NULL, positive_class = "1") {

  # elastic net / glmnet
  if (inherits(model, c("cv.glmnet", "glmnet"))) {
    x_mat <- as.matrix(x)
    if (inherits(model, "cv.glmnet")) {
      s_val <- if (is.null(s)) "lambda.1se" else s
      pred <- stats::predict(model, newx = x_mat, s = s_val, type = "response")
    } else {
      s_val <- if (!is.null(s)) s else if (!is.null(model$lambda.1se)) model$lambda.1se else if (!is.null(model$lambda.min)) model$lambda.min else if (length(model$lambda) == 1L) model$lambda else stop("For a glmnet model with multiple lambda values, specify 's'.")
      pred <- stats::predict(model, newx = x_mat, s = s_val, type = "response")
    }
    return(as.numeric(pred[, 1]))

  # glm
  } else if (inherits(model, "glm")) {
    pred <- stats::predict(model, newdata = as.data.frame(x), type = "response")
    return(as.numeric(pred))

  # svm
  } else if (inherits(model, "svm")) {
    pred_obj <- stats::predict(model, as.matrix(x), probability = TRUE)
    probs <- attr(pred_obj, "probabilities")
    if (is.null(probs)) {
      stop("SVM model was not trained with probability = TRUE")
    }
    if (!(positive_class %in% colnames(probs))) {
      stop(sprintf("positive_class '%s' not found in SVM probability columns (%s)", positive_class, paste(colnames(probs), collapse = ", ")))
    }
    return(as.numeric(probs[, positive_class]))

  # not supported
  } else {
    stop(paste0("Class (", paste(class(model), collapse = ", "), ") is not supported"))
  }
}
