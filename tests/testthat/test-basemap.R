test_that("a deployed app uses its own Carto key", {
  withr::local_envvar(
    CARTO_BASEMAP_SHINY = "app-key",
    CARTO_BASEMAP_INTERNAL_KEY = NA,
    R_CONFIG_ACTIVE = NA
  )

  expect_match(app_env$basemap_server(), "cartocdn.com/.+\\?key=app-key$")
  expect_match(app_env$basemap_credits(), "CARTO")
})

test_that("a local session prefers the key without URL restrictions", {
  withr::local_envvar(
    CARTO_BASEMAP_SHINY = "app-key",
    CARTO_BASEMAP_INTERNAL_KEY = "local-key"
  )

  expect_match(app_env$basemap_server(), "\\?key=local-key$")
})

test_that("the map falls back to Esri without a Carto key", {
  withr::local_envvar(
    CARTO_BASEMAP_SHINY = NA,
    CARTO_BASEMAP_INTERNAL_KEY = NA
  )

  expect_equal(app_env$basemap_server(), "Esri.WorldGrayCanvas")
  expect_match(app_env$basemap_credits(), "Esri")
})
