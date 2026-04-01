box::use(
  shiny[
    div,
    tags,
    checkboxGroupInput,
    numericInput,
    plotOutput,
    actionButton,
    textOutput,
    selectizeInput,
    uiOutput,
    icon
  ],
  shiny.semantic[icon],
  ggiraph[girafeOutput]
)

card_factory <- function(card, card_title, card_help, card_id) {
  return(function(ns) {
    list(
      div(
        div(
          class = "card-header",
          div(
            class = "title-info",
            id = card_id,
            div(card_title),
            div(
              class = "ui icon button",
              icon("question circle"),
              `data-tooltip` = card_help
            )
          )
        )
      ),
      div(
        div(card(ns), class = "content")
      )
    )
  })
}

card_editor <- card_factory(
  \(ns) {
    div(
      id = "app",
      style = "display: flex; justify-content: center; align-items: center; width: 80%; margin: 0 auto; padding:1em; flex-direction: column"
    )
  },
  "Editor",
  "Use this editor to generate a dataset with a boundary of your choice",
  "card-editor"
)

card_neurons <- card_factory(
  \(ns) {
    div(
      class = "neuron-config-panel",
      style = "display: flex; flex-direction: column; justify-content: flex-start; gap: 2em; align-items: center;",
      div(
        div(
          class = "ui label",
          "Select neurons to include"
        ),
        div(
          class = "ui buttons",
          lapply(3:10, function(i) {
            if (i %in% c(4, 5)) {
              actionButton(
                inputId = ns(paste0("btn_", i)),
                label = i,
                class = "ui primary button toggle-button"
              )
            } else {
              actionButton(
                inputId = ns(paste0("btn_", i)),
                label = i,
                class = "ui button toggle-button"
              )
            }
          })
        )
      ),
      # checkboxGroupInput("test_neurons", "Neurons to test", choices = seq(3, 10), selected = c(4, 5)),
      div(
        div(class = "ui label", "Replicates per neurons"),
        numericInput(ns("per_val"), label = " ", value = 2)
      ),
      div(textOutput(ns("hyperparam_status"))),
      div(
        actionButton(ns("fit_models"), label = "Fit models"),
        actionButton(ns("clear_state"), label = "Clear state")
      )
    )
  },
  "Hyperparameters",
  "For each neuron a set of models will be generated",
  "card-neurons"
)
card_fit <- card_factory(
  \(ns) {
    div(
      style = "padding:2rem;",
      div(
        class = "fit-status",
        textOutput(ns("fit_percentage")),
        textOutput(ns("fit_time")),
        textOutput(ns("fitted_models"))
      )
    )
  },
  "Fit status",
  "Monitor the status of your model here",
  "card-fit"
)

card_spread <- card_factory(
  \(ns) {
    div(girafeOutput(ns("metrics")))
  },
  "Metric spread",
  "The spread of metrics can be seen here",
  "card-spread"
)
# card_fit_extremes <- card_factory("Extreme fits", "Extreme fits", "Extreme fit help")
# card_animation <- card_factory(
#   \(ns) {
#     div(
#       class = "anim-panel",
#       div(
#         selectizeInput(
#           ns("anim_select_neuron"),
#           label = "Neuron to animate",
#           choices = NULL
#         ),
#         selectizeInput(
#           ns("anim_select_metric"),
#           label = "Metric to follow",
#           choices = NULL
#         )
#       ),
#       actionButton(ns("anim_btn"), label = div(icon("play"), "Show/hide")),
#       uiOutput(ns("anim_ui"))
#     )
#   },
#   "Fit progression",
#   "An animation of the spread of model boundary can be seen here",
#   "card-animation"
# )

card_train_fits <- card_factory(
  \(ns) {
    div(
      plotOutput(ns("truth")),
      plotOutput(ns("train"))
    )
  },
  "Train fit",
  "Click on a point in the metric spread to see the individual training fit and the model boundary",
  "card-train-fits"
)
