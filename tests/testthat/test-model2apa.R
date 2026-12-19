test_that("cor2apa supports n_lines = 1 and n_lines = 2 for html and plain formats", {
  fit_pearson <- cor.test(mtcars$wt, mtcars$mpg)

  res_1_html <- cor2apa(fit_pearson, format = "html")
  res_2_html <- cor2apa(fit_pearson, format = "html", n_lines = 2)
  expect_false(grepl("<br>", res_1_html, fixed = TRUE))
  expect_true(grepl("<br>95% CI", res_2_html, fixed = TRUE))
  expect_equal(sub(", 95% CI", "<br>95% CI", res_1_html, fixed = TRUE), as.character(res_2_html))

  res_1_plain <- cor2apa(fit_pearson, format = "plain")
  res_2_plain <- cor2apa(fit_pearson, format = "plain", n_lines = 2)
  expect_false(grepl("\n", res_1_plain, fixed = TRUE))
  expect_true(grepl("\n95% CI", res_2_plain, fixed = TRUE))
  expect_equal(sub(", 95% CI", "\n95% CI", res_1_plain, fixed = TRUE), as.character(res_2_plain))

  # Spearman has no CI after p-value, so n_lines = 2 should not leave a trailing break
  fit_spearman <- suppressWarnings(cor.test(mtcars$wt, mtcars$mpg, method = "spearman"))
  res_sp_2 <- cor2apa(fit_spearman, format = "html", n_lines = 2)
  expect_false(grepl("<br>", res_sp_2, fixed = TRUE))

  # model2apa forwarding
  expect_equal(model2apa(fit_pearson, format = "html", n_lines = 2), res_2_html)
  expect_equal(model2apa(fit_pearson, format = "plain", n_lines = 2), res_2_plain)

  # Validation
  expect_error(cor2apa(fit_pearson, n_lines = 3), "invalid n_lines")
  expect_error(cor2apa(fit_pearson, n_lines = 0), "invalid n_lines")
  expect_error(cor2apa(fit_pearson, n_lines = "2"), "invalid n_lines")
  expect_error(cor2apa(fit_pearson, n_lines = NA), "invalid n_lines")
})

test_that("lm2apa supports n_lines = 1 and n_lines = 2 for html and plain formats", {
  fit_lm <- lm(mpg ~ wt + hp, data = mtcars)

  res_1_html <- lm2apa(fit_lm, terms = c("wt", "hp"), format = "html")
  res_2_html <- lm2apa(fit_lm, terms = c("wt", "hp"), format = "html", n_lines = 2)
  expect_false(any(grepl("<br>", res_1_html, fixed = TRUE)))
  expect_true(all(grepl("<br>95% CI", res_2_html, fixed = TRUE)))
  expect_equal(sub(", 95% CI", "<br>95% CI", res_1_html, fixed = TRUE), res_2_html)
  expect_equal(names(res_2_html), c("wt", "hp"))

  res_1_plain <- lm2apa(fit_lm, terms = c("wt", "hp"), format = "plain")
  res_2_plain <- lm2apa(fit_lm, terms = c("wt", "hp"), format = "plain", n_lines = 2)
  expect_false(any(grepl("\n", res_1_plain, fixed = TRUE)))
  expect_true(all(grepl("\n95% CI", res_2_plain, fixed = TRUE)))
  expect_equal(sub(", 95% CI", "\n95% CI", res_1_plain, fixed = TRUE), res_2_plain)

  # model2apa forwarding
  expect_equal(model2apa(fit_lm, terms = c("wt", "hp"), format = "html", n_lines = 2), res_2_html)
  expect_equal(model2apa(fit_lm, terms = c("wt", "hp"), format = "plain", n_lines = 2), res_2_plain)

  # Validation
  expect_error(lm2apa(fit_lm, n_lines = 3), "invalid n_lines")
  expect_error(lm2apa(fit_lm, n_lines = TRUE), "invalid n_lines")
})

test_that("lmer2apa supports n_lines = 1 and n_lines = 2 for html and plain formats", {
  skip_if_not_installed("lmerTest")
  fit_lmer <- lmerTest::lmer(Reaction ~ 1 + Days + (1 + Days | Subject), lme4::sleepstudy)

  res_1_html <- lmer2apa(fit_lmer, terms = "Days", format = "html")
  res_2_html <- lmer2apa(fit_lmer, terms = "Days", format = "html", n_lines = 2)
  expect_false(grepl("<br>", res_1_html, fixed = TRUE))
  expect_true(grepl("<br>95% CI", res_2_html, fixed = TRUE))
  expect_equal(sub(", 95% CI", "<br>95% CI", res_1_html, fixed = TRUE), res_2_html)

  res_1_plain <- lmer2apa(fit_lmer, terms = "Days", format = "plain")
  res_2_plain <- lmer2apa(fit_lmer, terms = "Days", format = "plain", n_lines = 2)
  expect_false(grepl("\n", res_1_plain, fixed = TRUE))
  expect_true(grepl("\n95% CI", res_2_plain, fixed = TRUE))
  expect_equal(sub(", 95% CI", "\n95% CI", res_1_plain, fixed = TRUE), res_2_plain)

  # model2apa forwarding
  expect_equal(model2apa(fit_lmer, terms = "Days", format = "html", n_lines = 2), res_2_html)
  expect_equal(model2apa(fit_lmer, terms = "Days", format = "plain", n_lines = 2), res_2_plain)

  # Validation
  expect_error(lmer2apa(fit_lmer, n_lines = 3), "invalid n_lines")
})

test_that("glht2apa supports n_lines = 1 and n_lines = 2 for t-tests and F-tests", {
  skip_if_not_installed("carData")
  skip_if_not_installed("multcomp")

  model_fit <- lm(salary ~ rank + discipline, data = carData::Salaries)
  c_mat <- rbind(
    AssocProf_minus_AsstProf = c(0, 1, 0, 0),
    Prof_minus_AsstProf      = c(0, 0, 1, 0)
  )
  glht_obj <- multcomp::glht(model_fit, c_mat)

  # t-test html & plain
  res_t1_html <- glht2apa(glht_obj, test = "t", format = "html")
  res_t2_html <- glht2apa(glht_obj, test = "t", format = "html", n_lines = 2)
  expect_false(any(grepl("<br>", res_t1_html, fixed = TRUE)))
  expect_true(all(grepl("<br>95% CI", res_t2_html, fixed = TRUE)))
  expect_equal(sub(", 95% CI", "<br>95% CI", res_t1_html, fixed = TRUE), res_t2_html)

  res_t1_plain <- glht2apa(glht_obj, test = "t", format = "plain")
  res_t2_plain <- glht2apa(glht_obj, test = "t", format = "plain", n_lines = 2)
  expect_false(any(grepl("\n", res_t1_plain, fixed = TRUE)))
  expect_true(all(grepl("\n95% CI", res_t2_plain, fixed = TRUE)))
  expect_equal(sub(", 95% CI", "\n95% CI", res_t1_plain, fixed = TRUE), res_t2_plain)

  # F-test html & plain
  res_f1_html <- glht2apa(glht_obj, test = "F", format = "html")
  res_f2_html <- glht2apa(glht_obj, test = "F", format = "html", n_lines = 2)
  expect_false(grepl("<br>", res_f1_html, fixed = TRUE))
  expect_true(grepl("<br><i>R<sup>2</sup><sub>Adj.</sub></i>", res_f2_html, fixed = TRUE))
  expect_equal(sub(", <i>R", "<br><i>R", res_f1_html, fixed = TRUE), as.character(res_f2_html))

  res_f1_plain <- glht2apa(glht_obj, test = "F", format = "plain")
  res_f2_plain <- glht2apa(glht_obj, test = "F", format = "plain", n_lines = 2)
  expect_false(grepl("\n", res_f1_plain, fixed = TRUE))
  expect_true(grepl("\nAdjusted R-Squared", res_f2_plain, fixed = TRUE))
  expect_equal(sub(", Adjusted R-Squared", "\nAdjusted R-Squared", res_f1_plain, fixed = TRUE), as.character(res_f2_plain))

  # model2apa forwarding
  expect_equal(model2apa(glht_obj, test = "t", format = "html", n_lines = 2), res_t2_html)
  expect_equal(model2apa(glht_obj, test = "F", format = "html", n_lines = 2), res_f2_html)

  # Validation
  expect_error(glht2apa(glht_obj, n_lines = 3), "invalid n_lines")
})
