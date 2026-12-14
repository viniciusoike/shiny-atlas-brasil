# Income -----------------------------------------------------------------

test_that("income is in January 2023 reais in every year and dataset", {
  expect_income_matches_hdi(subset(app_env$atlas, year == 2000))
  expect_income_matches_hdi(subset(app_env$atlas, year == 2010))
  expect_income_matches_hdi(subset(app_env$atlas_region, year == 2000))
  expect_income_matches_hdi(subset(app_env$atlas_region, year == 2010))
  expect_income_matches_hdi(subset(rmdata_full, year <= 2010))
  expect_income_matches_hdi(subset(rmdata_full, year > 2010))
})

test_that("every income variable is in January 2023 reais", {
  # Manaus in 2000, in August 2010 reais, as published in the Atlas workbook
  published <- c(
    rdpc = 487.67,
    rdpct = 499.47,
    rdpc1 = 53.05,
    rdpc2 = 129.36,
    rdpc3 = 220.81,
    rdpc4 = 397.39,
    rdpc5 = 1637.71,
    rdpc10 = 2527.48,
    rind = 38.18,
    rmpob = 77.48,
    rpob = 124.50,
    renocup = 1237.63
  )
  manaus <- subset(rmdata_full, name_metro == "Manaus" & year == 2000)

  expect_equal(
    unlist(manaus[names(published)]),
    published * ipca_2010_2023,
    tolerance = 1e-5
  )

  # Baldim, in the Belo Horizonte metro region
  published <- c(
    corte1 = 92.72,
    corte2 = 162.17,
    corte3 = 244.79,
    corte4 = 411.89,
    corte9 = 576.65
  )
  udh <- sf::st_drop_geometry(app_env$atlas) |>
    subset(code_udh == "1310500000001" & year == 2000)

  expect_equal(
    unlist(udh[names(published)]),
    published * ipca_2010_2023,
    tolerance = 1e-5
  )
})

# Population by age ------------------------------------------------------

test_that("age groups add up to the population of the same year", {
  groups <- paste0("pop_", 1:8)

  for (dat in list(app_env$atlas, app_env$atlas_region)) {
    # Polygons without data have no year
    dat <- subset(sf::st_drop_geometry(dat), !is.na(year))
    by_year <- rowsum(
      cbind(groups = rowSums(dat[groups]), total = dat$pop),
      dat$year,
      na.rm = TRUE
    )
    expect_equal(by_year[, "groups"], by_year[, "total"], tolerance = 0.02)
  }
})

test_that("metro age groups reproduce the published dependence ratio", {
  ratio <- with(rmdata_full, 100 * (pop_young + pop_elder) / pop_adult)

  expect_lt(max(abs(ratio - rmdata_full$razdep)), 0.5)
})

test_that("the aging rate is the share of the population aged 65 or over", {
  share <- with(rmdata_full, 100 * pop_elder / poptot)
  description <- subset(app_env$dict_rm, variable == "t_env")$desc_var_en

  expect_lt(max(abs(share - rmdata_full$t_env)), 0.3)
  expect_match(description, "Share of the population aged 65 or over")
  expect_equal(
    subset(app_env$dict, variable == "t_env")$desc_var_en,
    description
  )
})

# Identifiers ------------------------------------------------------------

test_that("Inhumas (GO) belongs to the Goiânia metro region", {
  inhumas <- subset(app_env$atlas, code_muni == 5210000)

  expect_equal(unique(inhumas$name_metro), "RM Goiânia")
})

test_that("metro outlines cover every municipality on the map", {
  municipalities <- function(dat) {
    dat <- subset(dat, !is.na(code_muni))
    unique(paste(dat$name_metro, dat$code_muni))
  }

  expect_equal(
    setdiff(municipalities(app_env$atlas), municipalities(app_env$cities)),
    character(0)
  )
})

test_that("each metro region has a single Atlas code", {
  codes <- unique(
    sf::st_drop_geometry(app_env$atlas)[c("name_metro", "code_metro")]
  )

  expect_false(any(duplicated(na.omit(codes)$name_metro)))
})

# Dictionaries -----------------------------------------------------------

test_that("each variable title identifies one variable", {
  expect_false(any(duplicated(app_env$dict$title_var_en)))
  expect_false(any(duplicated(app_env$dict_rm$title_var_en)))
})

test_that("every map variable has data for every metro region and year", {
  variables <- app_env$dict$variable

  for (dat in list(app_env$atlas, app_env$atlas_region)) {
    dat <- subset(sf::st_drop_geometry(dat), !is.na(year))
    has_data <- rowsum(
      +!is.na(dat[variables]),
      paste(dat$name_metro, dat$year)
    )
    expect_equal(names(which(colSums(has_data == 0) > 0)), character(0))
  }
})
