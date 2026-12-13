# Helpers shared by the data-raw scripts

# Monetary variables. The Atlas and PNAD sources report them in reais of
# 1 August 2010 for every year, including 2000.
income_variables <- c(
  "rdpc",
  "rdpc1",
  "rdpc2",
  "rdpc3",
  "rdpc4",
  "rdpc5",
  "rdpc10",
  "rdpct",
  "rind",
  "rmpob",
  "rpob",
  "corte1",
  "corte2",
  "corte3",
  "corte4",
  "corte9",
  "renocup"
)

#' Convert income from August 2010 to January 2023 reais
inflate_income <- function(dat) {
  dat <- dplyr::mutate(
    dat,
    dplyr::across(dplyr::any_of(income_variables), \(x) x * cpi_adjust10)
  )

  return(dat)
}

#' Add up men and women by five-year age group
#'
#' @param dat Data with a `year` column and the Atlas population columns, such
#'   as `homem10a14`, `mulh10a14` and `homens80`.
#' @param id Name of the column that identifies each area.
#' @return One row per area, year and `age_min`, the youngest age in the group.
sum_population_by_age <- function(dat, id) {
  pop <- dat |>
    dplyr::select(
      dplyr::all_of(c(id, "year")),
      dplyr::matches("^(mulh|hom)"),
      -dplyr::ends_with("tot")
    ) |>
    tidyr::pivot_longer(
      cols = -dplyr::all_of(c(id, "year")),
      names_to = "age_group",
      values_to = "pop"
    )

  pop <- pop |>
    dplyr::mutate(
      age_min = as.integer(stringr::str_extract(age_group, "\\d+"))
    ) |>
    dplyr::summarise(
      pop = sum(pop),
      .by = dplyr::all_of(c(id, "year", "age_min"))
    )

  return(pop)
}

#' Add population by ten-year age group as `pop_1` (0-19) to `pop_8` (80+)
add_population_groups <- function(dat, id) {
  groups <- sum_population_by_age(dat, id) |>
    dplyr::mutate(group = pmax(age_min %/% 10, 1)) |>
    dplyr::summarise(
      pop = sum(pop),
      .by = dplyr::all_of(c(id, "year", "group"))
    ) |>
    tidyr::pivot_wider(
      names_from = "group",
      names_prefix = "pop_",
      values_from = "pop"
    )

  dat <- dplyr::left_join(dat, groups, by = c(id, "year"))

  return(dat)
}

#' Keep only the polygons of mixed geometries
#'
#' `sf::st_make_valid()` can return a collection of polygons and stray lines,
#' which tmap cannot fill.
keep_polygons <- function(shp) {
  geometry <- sf::st_geometry(shp)

  for (i in which(sf::st_is(geometry, "GEOMETRYCOLLECTION"))) {
    polygons <- sf::st_collection_extract(geometry[i], "POLYGON")
    geometry[i] <- sf::st_union(polygons)
  }
  sf::st_geometry(shp) <- geometry

  return(shp)
}
