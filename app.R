library(shiny)
library(bslib)

# EKIO brand theme ------------------------------------------------------------
# Color source of truth: ekioplot/inst/ekio-palettes.yaml
ekio_font <- font_collection(
  font_google("Host Grotesk", wght = "300..800", ital = c(0, 1)),
  "Helvetica Neue",
  "Helvetica",
  "Arial",
  "sans-serif"
)

ekio_theme <- bs_theme(
  version = 5,
  bg = "#FBFBF6",
  fg = "#191A1C",
  primary = "#1E3A5F",
  secondary = "#3A71A8",
  success = "#00605E",
  warning = "#CF7126",
  danger = "#AF4942",
  "navbar-bg" = "#1E3A5F",
  # ekioplot basic.card: cards sit one step above the offwhite page
  "card-bg" = "#FFFFFC",
  # Tables, pagination and inputs sit on cards and panels; by default they
  # take the off-white page background and a gray disabled-button fill
  "table-bg" = "#FFFFFC",
  "pagination-disabled-bg" = "#FFFFFC",
  "input-bg" = "#FFFFFC",
  base_font = ekio_font,
  heading_font = ekio_font
)

ui <- page_navbar(
  title = tags$a(
    "Atlas Brasil",
    href = "#",
    class = "atlas-brand",
    style = "font-weight: 600; letter-spacing: 0.03em;",
    onclick = "Shiny.setInputValue('go_home', Math.random(), {priority: 'event'}); return false;"
  ),
  id = "nav",
  theme = ekio_theme,
  header = tags$head(
    includeCSS("styles.css"),
    useBusyIndicators(),
    busyIndicatorOptions(spinner_color = ekio$blue_700)
  ),

  # Interactive Map -------------------------------------------------------------
  nav_panel(
    "Interactive Map",
    fillable = FALSE,
    div(
      class = "outer",
      tmapOutput("map", width = "100%", height = "100%"),
      absolutePanel(
        id = "controls",
        fixed = TRUE,
        draggable = TRUE,
        top = 72,
        left = 75,
        right = "auto",
        bottom = "auto",
        width = 300,
        height = "auto",
        tags$button(
          "Filters",
          type = "button",
          class = "btn btn-primary btn-sm d-md-none",
          `data-bs-toggle` = "collapse",
          `data-bs-target` = "#controls-body",
          `aria-controls` = "controls-body",
          `aria-expanded` = "false"
        ),
        div(
          id = "controls-body",
          class = "collapse d-md-block",
          selectInput(
            "resolution",
            "Level of Aggregation",
            c("UDH", "Region"),
            selected = "UDH"
          ),
          selectInput(
            "metro",
            "Metro Region",
            choices = NULL,
            selected = "Baixada Santista"
          ),
          selectInput("year", "Year", choice_years, selected = 2010),
          selectInput(
            "category",
            "Category",
            unique(dict$category),
            selected = "HDI"
          ),
          selectInput(
            "variable",
            "Variable",
            choices = NULL,
            selected = "HDI (overall)"
          ),
          selectInput(
            "maptype",
            "Type of Map",
            names(choice_type),
            selected = "Natural Breaks (Jenks)"
          ),
          numericInput(
            "ngroup",
            "Number of Groups",
            5,
            min = 3,
            max = 10,
            step = 1
          ),
          selectInput(
            "palette",
            "Palette",
            names(choice_pal),
            selected = "Blue"
          ),
          h5("Variable Description"),
          htmlOutput("description")
        )
      )
    )
  ),

  # Rank Metro Regions ----------------------------------------------------------
  nav_panel(
    "Rank Metro Regions",
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        h5("Ranking and Evolution"),
        p(
          class = "text-muted small",
          "Compare variables across Metropolitan Regions.",
          "Census data (2000, 2010) combined with PNAD estimates (2024)."
        ),
        selectInput(
          "cat_plot",
          "Category",
          unique(dict_rm$category),
          selected = "HDI"
        ),
        selectInput(
          "var_plot",
          "Variable",
          choices = NULL,
          selected = "HDI (overall)"
        ),
        hr(),
        h6("Variable Description"),
        # Wrapped so the bslib sidebar gap container treats the description as
        # one flex item: htmlOutput gets display:contents, which otherwise
        # stacks the bold title and the text on separate lines
        div(htmlOutput("desc_plot"))
      ),
      card(
        full_screen = TRUE,
        card_body(
          plotlyOutput("plot", height = "700px", width = "100%")
        )
      )
    )
  ),

  # Download the Data -----------------------------------------------------------
  nav_panel(
    "Download the Data",
    layout_sidebar(
      sidebar = sidebar(
        width = 280,
        h5("Download Data"),
        selectInput(
          "dwn_geo",
          "Aggregation Level",
          choices = c("Metro Region", "Region", "UDH"),
          selected = "Metro Region"
        ),
        conditionalPanel(
          "input.dwn_geo != 'Metro Region'",
          checkboxInput("dwn_checkbox", "Include geometry?", value = FALSE)
        ),
        downloadButton(
          "dwn_button",
          "Download",
          icon = icon("download"),
          class = "btn-primary w-100 mt-2"
        )
      ),
      card(
        full_screen = TRUE,
        card_header("Data Preview"),
        card_body(
          DT::dataTableOutput("dwn_table", width = "100%")
        )
      )
    )
  ),

  # About -----------------------------------------------------------------------
  nav_panel(
    "About",
    fillable = FALSE,
    layout_columns(
      col_widths = c(-2, 8, -2),
      card(
        card_body(
          class = "p-4",
          h3("Vinicius Oike Reginatto"),
          h5("About Me", class = "text-primary mt-3"),
          p(aboutme_en),
          h5("About this app", class = "text-primary mt-3"),
          p(about_app1),
          p(about_app2),
          p(about_app3),
          h5("About the data", class = "text-primary mt-3"),
          p(
            about_data1,
            " See the ",
            tags$a(
              "Atlas Brasil",
              href = "https://www.atlasbrasil.org.br/",
              target = "_blank"
            ),
            " platform for the original dataset."
          ),
          p(
            about_data2,
            " See the ",
            tags$a(
              "IBGE",
              href = "https://www.ibge.gov.br/",
              target = "_blank"
            ),
            " for information about the original statistical sources."
          ),
          h6("Links", class = "mt-4"),
          tags$ul(
            class = "list-unstyled",
            tags$li(tags$a(
              href = "https://github.com/viniciusoike",
              target = "_blank",
              icon("github"),
              " GitHub"
            )),
            tags$li(tags$a(
              href = "https://www.linkedin.com/in/vinicius-oike-993826a9/",
              target = "_blank",
              icon("linkedin"),
              " LinkedIn"
            )),
            tags$li(tags$a(
              href = "https://www.modelodomundo.com",
              target = "_blank",
              icon("globe"),
              " Personal Website"
            ))
          ),
          div(
            class = "ekio-badge-about mt-4 pt-3 border-top",
            tags$a(
              href = "https://www.ekio.com.br",
              target = "_blank",
              rel = "noopener",
              tags$img(
                src = "ekio-badge-developed-by.svg",
                alt = "Developed by EKIO"
              )
            )
          )
        )
      )
    )
  ),

  nav_spacer(),
  nav_item(
    div(
      class = "ekio-badge-navbar",
      tags$a(
        href = "https://www.ekio.com.br",
        target = "_blank",
        rel = "noopener",
        tags$img(
          src = "ekio-badge-developed-by.svg",
          alt = "Developed by EKIO"
        )
      )
    )
  )
)

server <- function(input, output, session) {
  # Navbar brand acts as a home link ------------------------------------------

  observeEvent(input$go_home, {
    nav_select("nav", "Interactive Map")
  })

  # Interactive Map -------------------------------------------------------------

  category <- reactive({
    dplyr::filter(dict, category == input$category)
  })

  observeEvent(category(), {
    choices <- unique(category()$title_var_en)
    updateSelectInput(inputId = "variable", choices = choices)
  })

  selected_vals <- reactiveValues(
    resolution = "UDH",
    metro = "Baixada Santista"
  )
  res <- reactive({
    input$resolution
  })

  observe({
    req(res(), input$metro)
    selected_vals$resolution <- res()
    selected_vals$metro <- input$metro
  })

  observe({
    metro_choices <- if (res() == "UDH") {
      metro_choice_udh
    } else {
      metro_choice_region
    }
    displayVal <- if (selected_vals$metro %in% metro_choices) {
      selected_vals$metro
    } else {
      NULL
    }
    updateSelectInput(
      session,
      "metro",
      choices = metro_choices,
      selected = displayVal
    )
  })

  city <- reactive({
    req(input$metro)
    input$metro
  })
  variable <- reactive({
    input$variable
  })

  output$description <- renderUI({
    title <- paste0("<b>", variable(), "</b>:")
    description <- subset(dict, title_var_en == variable())$desc_var_en
    htmltools::HTML(paste(title, description))
  })

  output$map <- renderTmap({
    req(input$year, input$maptype, input$palette)
    # Keep the current map while the number of groups is being typed
    req(isTRUE(input$ngroup >= 3 && input$ngroup <= 10), cancelOutput = TRUE)
    map_atlas(
      metro = city(),
      year_sel = input$year,
      geo = res(),
      type = input$maptype,
      pal = input$palette,
      var_sel = variable(),
      n = input$ngroup
    )
  })

  # Rank Plot -------------------------------------------------------------------

  category_rank <- reactive({
    dplyr::filter(dict_rm, category == input$cat_plot)
  })

  observeEvent(category_rank(), {
    choices <- unique(category_rank()$title_var_en)
    updateSelectInput(inputId = "var_plot", choices = choices)
  })

  variable_rank <- reactive({
    input$var_plot
  })

  output$desc_plot <- renderUI({
    title <- paste0("<b>", variable_rank(), "</b>:")
    description <- subset(dict_rm, title_var_en == variable_rank())$desc_var_en
    htmltools::HTML(paste(title, description))
  })

  output$plot <- renderPlotly({
    req(variable_rank())
    plot_rank(variable_rank())
  })

  # Download Data ---------------------------------------------------------------

  sel_geo <- reactive({
    input$dwn_geo
  })

  data <- reactive({
    switch(
      sel_geo(),
      "UDH" = atlas,
      "Region" = atlas_region,
      "Metro Region" = rmdata
    )
  })

  preview_rows <- 1000

  preview <- reactive({
    head(sf::st_drop_geometry(data()), preview_rows)
  })

  # The metro region data has no geometry
  is_geo <- reactive({
    input$dwn_checkbox && sel_geo() != "Metro Region"
  })

  output$dwn_table <- DT::renderDataTable({
    is_cut <- nrow(data()) > preview_rows

    DT::datatable(
      preview(),
      caption = if (is_cut) "First 1,000 rows",
      extensions = "FixedColumns",
      options = list(scrollX = TRUE, fixedColumns = TRUE, pageLength = 5)
    )
  })

  output$dwn_button <- downloadHandler(
    filename = function() {
      base_name <- tolower(gsub(" ", "_", input$dwn_geo))
      if (is_geo()) paste0(base_name, ".gpkg") else paste0(base_name, ".csv")
    },
    content = function(file) {
      if (is_geo()) {
        sf::st_write(data(), file)
      } else {
        readr::write_csv(sf::st_drop_geometry(data()), file)
      }
    }
  )
}

shinyApp(ui, server)
