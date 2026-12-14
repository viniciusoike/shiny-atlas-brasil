# Sets the inputs in the app's server and applies `read` to one of its outputs.
# The defaults are the values a browser sends when the app opens. Downloaded
# files only exist while the session is open, so `read` runs inside it.
read_output <- function(id, ..., read = identity) {
  defaults <- list(
    resolution = "UDH",
    metro = "RM Baixada Santista",
    category = "HDI",
    cat_plot = "HDI",
    dwn_geo = "Metro Region",
    dwn_checkbox = FALSE
  )
  inputs <- utils::modifyList(defaults, list(...))
  result <- NULL
  shiny::testServer(shiny::shinyAppDir(here::here()), {
    do.call(session$setInputs, inputs)
    result <<- read(output[[id]])
  })

  return(result)
}

# Map --------------------------------------------------------------------

test_that("every variable offered on the map can be drawn", {
  metros <- c(UDH = "RM de Caetés", Region = "RM Natal")

  for (geo in names(metros)) {
    for (title in app_env$dict$title_var_en) {
      map <- app_env$map_atlas(
        metro = metros[[geo]],
        geo = geo,
        var_sel = title
      )
      expect_no_error(suppressMessages(tmap::tmap_leaflet(map)))
    }
  }
})

# Ranking ----------------------------------------------------------------

test_that("every variable offered in the ranking can be drawn", {
  for (title in app_env$dict_rm$title_var_en) {
    expect_no_error(
      suppressWarnings(plotly::plotly_build(app_env$plot_rank(title)))
    )
  }
})

test_that("the ranking describes variables that only exist for metro regions", {
  description <- read_output(
    "desc_plot",
    var_plot = "Net Enrollment Rate (Primary)"
  )

  expect_match(description$html, "aged 6-14 enrolled in primary school")
})

# Download ---------------------------------------------------------------

test_that("downloads without geometry are comma-separated", {
  for (geo in c("Metro Region", "Region", "UDH")) {
    header <- read_output(
      "dwn_button",
      dwn_geo = geo,
      read = \(file) readLines(file, n = 1)
    )
    expect_gt(length(strsplit(header, ",")[[1]]), 50)
  }
})

test_that("downloads with geometry are GeoPackages", {
  regions <- read_output(
    "dwn_button",
    dwn_geo = "Region",
    dwn_checkbox = TRUE,
    read = \(file) sf::st_read(file, quiet = TRUE)
  )

  expect_s3_class(regions, "sf")
  expect_equal(nrow(regions), nrow(app_env$atlas_region))
})

test_that("metro regions have no geometry, so they always download as CSV", {
  file <- read_output(
    "dwn_button",
    dwn_geo = "Metro Region",
    dwn_checkbox = TRUE
  )

  expect_match(file, "\\.csv$")
})

test_that("the preview only mentions a row limit when it cuts the data", {
  note <- "First 1,000 rows"

  expect_no_match(read_output("dwn_table"), note)
  expect_match(read_output("dwn_table", dwn_geo = "UDH"), note)
})

# Map controls -----------------------------------------------------------

test_that("the map ignores an invalid number of groups", {
  draw_map <- function(ngroup) {
    read_output(
      "map",
      metro = "RM de Caetés",
      variable = "HDI (overall)",
      year = 2010,
      maptype = "Natural Breaks (Jenks)",
      palette = "Blue",
      ngroup = ngroup
    )
  }

  expect_match(draw_map(5), "leaflet")
  # A cancelled output keeps the previous map on screen
  expect_error(draw_map(1), class = "shiny.output.cancel")
  expect_error(draw_map(99), class = "shiny.output.cancel")
})
