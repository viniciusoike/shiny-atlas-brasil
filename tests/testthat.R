# Run from the project root with `Rscript tests/testthat.R`

library(testthat)

test_dir(
  here::here("tests", "testthat"),
  reporter = "summary",
  stop_on_failure = TRUE
)
