test_that("print_header aligns key-value output with spaces and returns POSIXct", {
  out <- capture.output(start_time <- print_header())

  expect_s3_class(start_time, "POSIXct")
  expect_false(any(grepl("\t", out, fixed = TRUE)))

  kv_lines <- out[nzchar(out)]
  expect_length(kv_lines, 3L)
  expect_false(any(grepl("[[:space:]]$", kv_lines)))

  expect_match(kv_lines[1], "^date:     \\S")
  expect_match(kv_lines[2], "^hostname: \\S")
  expect_match(kv_lines[3], "^user:     \\S")

  val_starts <- regexpr("^[^:]+:[[:space:]]+\\K\\S", kv_lines, perl = TRUE)
  expect_equal(as.integer(val_starts), rep(11L, 3L))
})

test_that("print_footer aligns key-value output with spaces and matches header column", {
  start_time <- Sys.time() - 65.125
  out <- capture.output(res <- withVisible(print_footer(start_time)))

  expect_null(res$value)
  expect_false(res$visible)
  expect_false(any(grepl("\t", out, fixed = TRUE)))

  kv_lines <- out[nzchar(out)]
  expect_length(kv_lines, 4L)
  expect_false(any(grepl("[[:space:]]$", kv_lines)))

  expect_match(kv_lines[1], "^date:     \\S")
  expect_match(kv_lines[2], "^hostname: \\S")
  expect_match(kv_lines[3], "^user:     \\S")
  expect_match(kv_lines[4], "^duration: [0-9]{2}:[0-9]{2}:[0-9]{2}:[0-9]{2}\\.[0-9]{3}$")

  val_starts <- regexpr("^[^:]+:[[:space:]]+\\K\\S", kv_lines, perl = TRUE)
  expect_equal(as.integer(val_starts), rep(11L, 4L))
})
