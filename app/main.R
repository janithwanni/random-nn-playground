box::use(
  shiny[bootstrapPage, div, moduleServer, NS, renderUI, tags, uiOutput, reactiveVal, req],
  cookies[cookie_dependency, get_cookie],
  future[plan, multisession]
)
box::use(
  app/view/mod_tutorial,
  app/view/mod_primary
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
    tutorial_active <- reactiveVal(FALSE)
    current_step <- reactiveVal(1)

    mod_tutorial$server("tutorial", tutorial_active, current_step)
    mod_primary$server("primary")

    output$primary_ui <- renderUI({
      req(!tutorial_active()) 
      mod_primary$ui(ns("primary"))
    })

    output$tutorial_ui <- renderUI({
      # cookie_val <- get_cookie("tutorial_done")
      # req(!is.null(cookie_val) && cookie_val == "true")
      mod_tutorial$ui(ns("tutorial"))
    })

  })
}
