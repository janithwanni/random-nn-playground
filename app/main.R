box::use(
  shiny[bootstrapPage, div, moduleServer, NS, renderUI, tags, uiOutput, reactiveVal, req],
)
box::use(
  app/view/mod_tutorial,
  app/view/mod_primary
)

#' @export
ui <- function(id) {
  ns <- NS(id)
  bootstrapPage(
    mod_tutorial$ui(ns("tutorial")),
    uiOutput(ns("primary_ui"))
  )
}

#' @export
server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    tutorial_active <- reactiveVal(TRUE)
    current_step <- reactiveVal(1)

    mod_tutorial$server("tutorial", tutorial_active, current_step)
    mod_primary$server("primary")

    output$primary_ui <- renderUI({
     req(!tutorial_active()) 
     mod_primary$ui(ns("primary"))
    })
  })
}
