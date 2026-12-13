# Income -----------------------------------------------------------------

test_that("income is in January 2023 reais in every year and dataset", {
  expect_income_matches_hdi(subset(app_env$atlas, year == 2000))
  expect_income_matches_hdi(subset(app_env$atlas, year == 2010))
  expect_income_matches_hdi(subset(app_env$atlas_region, year == 2000))
  expect_income_matches_hdi(subset(app_env$atlas_region, year == 2010))
  expect_income_matches_hdi(subset(rmdata_full, year <= 2010))
  expect_income_matches_hdi(subset(rmdata_full, year > 2010))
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

# Identifiers ------------------------------------------------------------

test_that("Inhumas (GO) belongs to the Goiânia metro region", {
  inhumas <- subset(app_env$atlas, code_muni == 5210000)

  expect_equal(unique(inhumas$name_metro), "RM Goiânia")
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
