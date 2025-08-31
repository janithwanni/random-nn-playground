box::use(
  shiny[
    bootstrapPage,
    div,
    moduleServer,
    NS,
    renderUI,
    tags,
    uiOutput,
    reactiveVal,
    req,
    observeEvent
  ],
  future[plan, multisession]
)
box::use(
  app / view / mod_tutorial,
  app / view / mod_primary
)

#' @export
ui <- function(id) {
  ns <- NS(id)
  bootstrapPage(
    uiOutput(ns("tutorial_ui")),
    uiOutput(ns("primary_ui"))
  )
}

#' @export
server <- function(id) {
  moduleServer(id, function(input, output, session) {
    plan(multisession(workers = 2))
    ns <- session$ns
    tutorial_active <- reactiveVal(NULL)
    observeEvent(input$tutorial_seen, {
      tutorial_active(!input$tutorial_seen)
    })
    current_step <- reactiveVal(1)

    mod_tutorial$server("tutorial", tutorial_active, current_step)
    mod_primary$server("primary")

    output$primary_ui <- renderUI({
      req(!is.null(tutorial_active()))
      if (!tutorial_active()) {
        mod_primary$ui(ns("primary"))
      }
    })

    output$tutorial_ui <- renderUI({
      print(input$tutorial_seen)
      print(tutorial_active())
      req(!is.null(input$tutorial_seen))
      if (!input$tutorial_seen) {
        mod_tutorial$ui(ns("tutorial"))
      }
    })
  })
}
