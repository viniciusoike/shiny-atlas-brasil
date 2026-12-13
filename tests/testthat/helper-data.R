# Loads the same objects the app loads: atlas, atlas_region, dict, rmdata, ...
app_env <- new.env(parent = globalenv())
for (file in list.files(here::here("R"), full.names = TRUE)) {
  suppressPackageStartupMessages(source(file, local = app_env))
}

# The app keeps only some years of the metro data, so read the full file
rmdata_full <- readr::read_csv(
  here::here("data", "rmdata.csv"),
  show_col_types = FALSE
)

# IBGE, SIDRA table 1737: IPCA index in July 2010 and January 2023. The Atlas
# reports income in reais of 1 August 2010.
ipca_2010_2023 <- 6508.40 / 3111.05

# UNDP definition of the income component of the municipal HDI, for income in
# reais of August 2010
hdi_income <- function(income) {
  (log(income) - log(8)) / (log(4033) - log(8))
}

expect_income_matches_hdi <- function(dat) {
  implied <- hdi_income(dat$rdpc / ipca_2010_2023)
  inside_scale <- which(implied > 0 & implied < 1)
  gap <- abs(implied - dat$idhm_r)[inside_scale]

  expect_gt(length(inside_scale), 0)
  expect_lt(quantile(gap, 0.99, na.rm = TRUE), 0.002)
}
