box::use(
  shiny[NS, tagList, div, uiOutput, actionButton, moduleServer, renderUI, h2, p, observeEvent, req]
)
ui <- function(id) {
  ns <- NS(id)
  tagList(
    # Tutorial overlay
    div(
      id = ns("tutorial_overlay"),
      class = "tutorial-overlay",
      uiOutput(ns("tutorial_step_ui")),
      div(
        class = "tutorial-nav",
        actionButton(ns("prev_step"), "Previous"),
        actionButton(ns("next_step"), "Next"),
        actionButton(ns("end_tutorial"), "End Tutorial")
      )
    )
  )
}

server <- function(id, tutorial_active, current_step) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    steps <- c(
      "Welcome to the app! This is step 1.",
      "This is step 2. Here's more explanation.",
      "Step 3: You're almost ready!",
      "Final step: Click end to proceed."
    )
    
    output$tutorial_step_ui <- renderUI({
      div(
        class = "tutorial-content",
        h2(sprintf("Step %d", current_step())),
        p(steps[current_step()])
      )
    })
    
    observeEvent(input$prev_step, {
      if (current_step() > 1) {
        current_step(current_step() - 1)
      }
    })
    
    observeEvent(input$next_step, {
      if (current_step() < length(steps)) {
        current_step(current_step() + 1)
      }
    })
    
    observeEvent(input$end_tutorial, {
      tutorial_active(FALSE)
      session$sendCustomMessage("end_tutorial", 1)
    })
  })
}

