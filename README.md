# Atlas Brasil Explorer

> Interactive Shiny dashboard for exploring human development indicators across Brazilian metropolitan regions.

[![Live App](https://img.shields.io/badge/Live%20App-Posit%20Connect-blue)](https://viniciusoike-shiny-atlas-brasil.share.connect.posit.cloud)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## Overview

This dashboard visualizes data from [Atlas Brasil](http://www.atlasbrasil.org.br/), a Brazilian research initiative that maps human development at the sub-municipal level. Indicators are grouped into HDI, demographics, income, education, and work.

- **Interactive map**: explore indicators for 25 metropolitan regions in 2000 and 2010, by UDH (Human Development Unit) or, where available, by larger regions within each metropolitan area. The classification method, number of groups, and color palette can be changed.
- **Metro region rankings**: compare metropolitan regions in 2000, 2010, and 2024 for a selected indicator. Some regions and indicators do not have data for all three years.
- **Data download**: export the data behind the app as CSV, or as GeoPackage when the geometry is included.

Income values are in January 2023 reais.

## Live Demo

Access the app at: **https://viniciusoike-shiny-atlas-brasil.share.connect.posit.cloud**

## Tech Stack

| Tool | Purpose |
|------|---------|
| [Shiny](https://shiny.posit.co/) | Web application framework |
| [bslib](https://rstudio.github.io/bslib/) | Layout and theme |
| [tmap](https://r-tmap.github.io/tmap/) | Interactive choropleth maps |
| [sf](https://r-spatial.github.io/sf/) | Spatial data |
| [plotly](https://plotly.com/r/) | Ranking chart |
| [DT](https://rstudio.github.io/DT/) | Data preview table |
| [renv](https://rstudio.github.io/renv/) | Reproducible dependency management |

## Run Locally

The spatial data is stored with [Git LFS](https://git-lfs.com/), so install it before cloning. Without it, the `.rds` files are only text pointers and the app does not start.

```bash
git lfs install
git clone https://github.com/viniciusoike/shiny-atlas-brasil.git
```

Then open the project in R, install the packages recorded in `renv.lock`, and start the app.

```r
renv::restore()
shiny::runApp()
```

Run the tests from the project root with `Rscript tests/testthat.R`.

### Basemap

The map uses the Carto Positron basemap when it finds an API key, and an Esri basemap otherwise. No key is needed to run the app.

| Environment variable | Use |
|----------------------|-----|
| `CARTO_BASEMAP_SHINY` | Key for the deployed app, restricted to its URL |
| `CARTO_BASEMAP_INTERNAL_KEY` | Key for local sessions, used first when both are set |

## Deployment

The live app runs on Posit Connect Cloud and is published from a local copy of the repository with [Posit Publisher](https://github.com/posit-dev/publisher). Pushing to `main` does not update it.

1. Check out an up-to-date `main`.
2. Include `app.R`, `styles.css`, `renv.lock`, `R/`, `data/`, and `www/` in the published files.
3. Set `CARTO_BASEMAP_SHINY` in the app's variables on Connect Cloud.
4. Publish, then open the live app and check that the basemap loads without a watermark.

## Repository Structure

```
.
├── app.R              # Main Shiny app (UI + server)
├── R/
│   ├── _setup.R       # Data loading, brand colors, and UI choices
│   ├── map_fun.R      # Map and basemap helpers
│   ├── plot_fun.R     # plotly chart helpers
│   └── utils.R        # Shared utilities and About page text
├── data/              # Cleaned data (rds + csv)
├── data-raw/          # Raw Atlas Brasil files + cleaning scripts
├── tests/             # Data and app tests: Rscript tests/testthat.R
├── www/               # Images
├── styles.css         # Custom CSS
├── renv.lock          # Package versions
└── manifest.json      # Dependency manifest for Posit Connect
```

## Rebuild the Data

The raw files come from the [Atlas Brasil library](http://www.atlasbrasil.org.br/acervo/biblioteca). The processed files are already in `data/`, so this step is only needed to change them.

Extract `data-raw/atlas_data.zip` into `data-raw/atlas_data/`, then run the scripts below from the project root. They do not depend on each other's output.

| Script | Output in `data/` |
|--------|-------------------|
| `data-raw/shapes.R` | City borders, map centers, and metro region identifiers, from IBGE via [geobr](https://github.com/ipea/geobr) |
| `data-raw/process_data.R` | Map data by UDH and by region, and their dictionary |
| `data-raw/process_rms.R` | Ranking data by metropolitan region, and its dictionary |

The variable dictionaries (`data-raw/dictionary_*.xlsx`) hold the English titles and descriptions shown in the app.

## Related Dashboards

| Dashboard | Description |
|-----------|-------------|
| [shiny-firjan-ifdm](https://github.com/viniciusoike/shiny-firjan-ifdm) | FIRJAN Municipal Development Index (IFDM) across all 5,570 Brazilian municipalities (2013–2023) |
| [shiny-painel-mercado](https://github.com/viniciusoike/shiny-painel-mercado) | Brazilian real estate market indices: prices, credit, macro, and São Paulo housing indicators |
| [metrosp-explorer](https://github.com/viniciusoike/metrosp-explorer) | Passenger demand on the São Paulo metro, built with Shiny + bslib |

## Data Source

Atlas Brasil is produced by [PNUD Brasil](https://www.undp.org/pt/brazil), [Ipea](https://www.ipea.gov.br/), and [FJP](https://fjp.mg.gov.br/). It adapts the UN Human Development Index to Brazilian municipalities and sub-municipal areas.

Values for 2000 and 2010 come from the Demographic Census. Values for 2024 come from the Continuous National Household Sample Survey (PNAD Contínua). Both are conducted by [IBGE](https://www.ibge.gov.br/).
