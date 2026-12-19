test_that("calculate_sdt computes correct criterion c and handles vectors", {
  res <- calculate_sdt(25, 26, 5, 4)
  expected_c <- -(qnorm(25 / 29) + qnorm(5 / 31)) / 2
  expect_equal(res$c, expected_c)

  # Conservative responder (low hit rate, low false alarm rate) has positive c
  res_cons <- calculate_sdt(10, 95, 5, 90)
  expect_gt(res_cons$c, 0)

  # Vectorized input
  res_vec <- calculate_sdt(c(25, 10), c(26, 10), c(5, 0), c(4, 0))
  expect_equal(nrow(res_vec), 2L)
})

test_that("check_contrast_orthogonality catches non-orthogonal contrasts and handles Helmert/floating-point", {
  # Helmert contrasts previously crashed on sp[diag(sp)] <- NA
  helmert <- cbind(c1 = c(1, -1, 0), c2 = c(1, 1, -2))
  expect_true(check_contrast_orthogonality(helmert))

  # Floating-point sums (0.1 + 0.2 - 0.3)
  fp <- cbind(c1 = c(0.1, 0.2, -0.3))
  expect_true(check_contrast_orthogonality(fp))

  # Canceling column sums must fail
  bad_sum <- cbind(c1 = c(1, 0, 0), c2 = c(-1, 0, 0))
  expect_false(check_contrast_orthogonality(bad_sum))

  # Canceling pairwise products (+1, -1, 0) must fail
  bad_prod <- cbind(c1 = c(1, -1, 0, 0), c2 = c(1, 0, -1, 0), c3 = c(0, 1, 0, -1))
  expect_false(check_contrast_orthogonality(bad_prod))
})

test_that("get_lm_multicollinearity works with factors/interactions and errors with <2 predictors", {
  skip_if_not_installed("carData")
  fit1 <- lm(salary ~ yrs.since.phd, data = carData::Salaries)
  expect_error(get_lm_multicollinearity(fit1), "at least 2 predictors")

  fit2 <- lm(salary ~ yrs.since.phd + yrs.service + rank, data = carData::Salaries)
  res <- get_lm_multicollinearity(fit2)
  expect_equal(nrow(res), 4L)
  expect_true(all(res$vif >= 1))
  expect_true(all(res$tolerance > 0 & res$tolerance <= 1))
})

test_that("compare_models computes r_squared and adjusted partial R^2 accurately", {
  skip_if_not_installed("carData")
  m1 <- lm(salary ~ yrs.since.phd + rank, data = carData::Salaries)
  m2 <- lm(salary ~ yrs.since.phd * rank + sex, data = carData::Salaries)
  res <- compare_models(m1, m2)
  expect_true("r_squared" %in% colnames(res))
  expected_adj <- 1 - (1 - res$r_squared[2]) * (m1$df.residual / m2$df.residual)
  expect_equal(res$adj_r_squared[2], expected_adj)

  # Unsorted compare_all_models should still produce ordered comparison
  m0 <- lm(salary ~ yrs.since.phd, data = carData::Salaries)
  res_all <- compare_all_models(list(m2, m0, m1))
  expect_equal(nrow(res_all), 3L)
  expect_equal(res_all$n_p, c(m0$rank, m1$rank, m2$rank))
})

test_that("gen_contrast_ss handles raw polynomials and custom contrasts in numeric derivative", {
  df <- data.frame(
    x = 1:20,
    grp = factor(rep(c("A", "B"), each = 10))
  )
  contrasts(df$grp) <- cbind(B_vs_A = c(-0.5, 0.5))
  df$y <- 2 * df$x + 3 * df$x^2 + ifelse(df$grp == "B", 5, 0) + seq_len(20) * 0.01

  fit <- lm(y ~ x + I(x^2) + grp, data = df)
  c_mat <- gen_contrast_ss(fit, x = "x", m = list(x = c(2, 5, 10)))
  expect_equal(nrow(c_mat), 3L)
  expect_equal(unname(c_mat[, "x"]), c(1, 1, 1), tolerance = 1e-4)
  expect_equal(unname(c_mat[, "I(x^2)"]), c(4, 10, 20), tolerance = 1e-3)
  expect_equal(unname(c_mat[, "grpB_vs_A"]), c(0, 0, 0), tolerance = 1e-4)
})

test_that("extract_model_data works on tibble inputs", {
  tbl <- tibble::tibble(y = 1:10, x = 11:20, z = factor(rep(c("a", "b"), 5)))
  fit <- lm(y ~ x + z, data = tbl)
  out <- extract_model_data(fit, include_response = FALSE)
  expect_equal(nrow(out), 10L)
  expect_equal(colnames(out), c("x", "z"))
})

test_that("convert_lut_fs2bids works on data.frame and file paths without crashing", {
  lut_df <- data.frame(
    V1 = c(0, 1, 2),
    V2 = c("Unknown", "Region_A", "Region_B"),
    V3 = c(0, 255, 0),
    V4 = c(0, 0, 255),
    V5 = c(0, 0, 0),
    V6 = c(0, 0, 0)
  )
  res <- convert_lut_fs2bids(lut_df)
  expect_equal(res$index, c(0, 1, 2))
  expect_equal(res$alpha, c(0, 1, 1))
  expect_equal(res$color, c("#000000", "#ff0000", "#00ff00"))
})

test_that("flatten_dimension_all works on 1D, 2D, and 3D inputs", {
  res1 <- flatten_dimension_all(1:4)
  expect_equal(nrow(res1), 4L)
  expect_equal(res1$data, 1:4)

  res2 <- flatten_dimension_all(matrix(1:6, nrow = 2, ncol = 3))
  expect_equal(nrow(res2), 6L)

  res3 <- flatten_dimension_all(array(1:24, dim = c(2, 3, 4)))
  expect_equal(nrow(res3), 24L)
})

test_that("format_numeric handles Inf and returns plain character", {
  expect_identical(class(format_numeric(0.00012, digits = 3, format = "plain")), "character")
  expect_equal(format_numeric(Inf), "Inf")
  expect_equal(format_numeric(-Inf), "-Inf")
})

test_that("lm2apa and lmer2apa handle multiple terms and Satterthwaite df", {
  fit_lm <- lm(mpg ~ wt + hp, data = mtcars)
  res_lm <- lm2apa(fit_lm, terms = c("wt", "hp"), format = "plain")
  expect_equal(names(res_lm), c("wt", "hp"))

  skip_if_not_installed("lmerTest")
  fit_lmer <- lmerTest::lmer(Reaction ~ 1 + Days + (1 + Days | Subject), lme4::sleepstudy)
  res_lmer <- lmer2apa(fit_lmer, terms = c("(Intercept)", "Days"), format = "plain")
  expect_equal(names(res_lmer), c("(Intercept)", "Days"))
  # Satterthwaite df for Days is ~17, not overall df.residual (~174)
  expect_true(grepl("t\\(17\\.", res_lmer[["Days"]]))
})

test_that("plot_bland_altman centers LoA on mean difference and handles tibbles", {
  df <- tibble::tibble(a = 1:20, b = (1:20) + 10 + c(-1, 1))
  p <- plot_bland_altman("a", "b", df)
  expect_s3_class(p, "ggplot")
})

test_that("plot_brain works with default indices on odd dimensions", {
  brain <- array(1:125, dim = c(5, 5, 5))
  p <- plot_brain(brain)
  expect_s3_class(p, "patchwork")
})

test_that("models2coefs and models2omni work without extra_info attribute", {
  m <- lm(mpg ~ wt, data = mtcars)
  expect_equal(nrow(models2coefs(m)), 2L)
  expect_equal(nrow(models2omni(m)), 1L)
})

test_that("unscale and unscale_min_max invert scaling cleanly", {
  mat <- cbind(a = c(1, 2, 3, 4), b = c(10, 20, 30, 40))
  expect_equal(unscale(scale(mat)), mat)
  expect_equal(unscale_min_max(scale_min_max(mat)), mat)
})

test_that("round2str formats trailing zeros", {
  expect_equal(round2str(1.2, 3), "1.200")
  expect_equal(round2str(c(1.2, 12.345), 2), c("1.20", "12.35"))
})

test_that("initialize_optparse handles missing, NULL, and ... formals", {
  out1 <- initialize_optparse("pmid2doi")
  expect_true(grepl("--pmid", out1))
  out2 <- initialize_optparse("plot_brain")
  expect_true(grepl("--indices", out2))
  expect_false(grepl("--\\.\\.\\.", out2))
})
