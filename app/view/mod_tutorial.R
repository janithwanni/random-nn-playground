box::use(
  shiny[
    NS,
    tagList,
    div,
    uiOutput,
    actionButton,
    moduleServer,
    renderUI,
    h2,
    h4,
    p,
    observeEvent,
    req,
    img
  ],
  glue[glue],
  shiny.semantic[semanticPage, icon],
)
box::use(
  app / view / partial_steps
)

ui <- function(id) {
  ns <- NS(id)
  semanticPage(
    # Tutorial overlay
    div(
      class = "tutorial-overlay",
      uiOutput(
        ns("tutorial_step_ui"),
        style = "width: 60%; height: 90%; font-size: 1rem"
      ),
      div(
        class = "tutorial-nav",
        actionButton(ns("prev_step"), "Previous"),
        actionButton(ns("next_step"), "Next"),
        actionButton(ns("end_tutorial"), "End Story")
      )
    )
  )
}

server <- function(id, tutorial_active, current_step) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    steps <- c(
      tagList(partial_steps$step_one_text),
      tagList(partial_steps$step_two_text),
      tagList(partial_steps$step_three_text),
      tagList(partial_steps$step_four_text)
    )

    imgs <- c(
      partial_steps$step_one_img,
      partial_steps$step_two_img,
      partial_steps$step_three_img,
      partial_steps$step_four_img
    )

    titles <- c(
      "Welcome to the Job",
      "First Model Attempt",
      "The Developer Dilemma",
      "The Second Chance"
    )

    output$tutorial_step_ui <- renderUI({
      div(
        class = "story-intro",
        h2(titles[current_step()]),
        div(
          style = "display: grid; grid-template-columns: repeat(2,1fr); gap: 1em;width: 100%; padding-top: 2rem",
          div(img(
            style = "width: 100%; padding: 0 2rem;",
            src = imgs[current_step()]
          )),
          div(style = "text-align: left;", steps[current_step()])
        )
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
      } else {
        tutorial_active(FALSE)
        session$sendCustomMessage("end_tutorial", 1)
      }
    })

    observeEvent(input$end_tutorial, {
      tutorial_active(FALSE)
      session$sendCustomMessage("end_tutorial", 1)
    })
  })
}
