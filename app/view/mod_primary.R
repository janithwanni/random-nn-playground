box::use(
  shiny[
    NS,
    fluidPage,
    h2,
    p,
    moduleServer,
    tags,
    tabsetPanel,
    tabPanel,
    fluidRow,
    checkboxGroupInput,
    numericInput,
    column,
    actionButton,
    plotOutput,
    textOutput,
    renderPlot,
    div,
    img,
    reactiveVal,
    reactiveValues,
    observe,
    observeEvent,
    renderText,
    req,
    invalidateLater,
    isolate,
    renderUI,
    updateSelectizeInput
  ],
  ggiraph[renderGirafe, girafe],
  shiny.semantic[semanticPage, icon],
  r / core[...],
  glue[glue],
  here[here],
  arrow[read_parquet],
  dplyr[filter]
)

box::use(
  app / view / partial_cards,
  app / logic / parallel_fit[par_task, anim_task],
  app / logic / plot_utils[plot_metrics, plot_train, plot_bound],
  app / logic / data_utils[process_metrics, get_dataset]
)

ui <- function(id) {
  ns <- NS(id)
  semanticPage(
    div(
      class = "ui three column grid",
      style = "padding: 2rem;",
      # Column 1
      div(
        class = "column",
        div(
          class = "column-wrapper",
          style = "display: grid; grid-template-rows: 3rem 1fr 1fr 1fr; grid-template-columns: 1fr; height: 100%;",
          div(class = "header-banner", "Design and Fit"),
          div(
            class = "ui card custom-height",
            style = "height: fit-content",
            partial_cards$card_editor(ns)
          ),
          div(class = "ui card custom-height", partial_cards$card_neurons(ns)),
          div(
            class = "ui card custom-height",
            style = "height: fit-content",
            partial_cards$card_fit(ns)
          )
        )
      ),

      # Column 2
      div(
        class = "column",
        div(
          class = "column-wrapper",
          style = "display: grid; grid-template-rows: 3rem minmax(32rem, max-content) 1fr; grid-template-columns: 1fr; height: 100%",
          div(class = "header-banner", "Model spread"),
          div(
            class = "ui card custom-height",
            style = "height: 90%",
            partial_cards$card_spread(ns)
          ) #,
          # div(class = "ui card custom-height",partial_cards$card_fit_extremes),
          # div(class = "ui card custom-height", partial_cards$card_animation(ns))
        )
      ),

      # Column 3
      div(
        class = "column",
        div(
          class = "column-wrapper",
          style = "height: 100%",
          div(class = "header-banner", "Individual models"),
          div(
            class = "ui card custom-height",
            style = "display: grid; grid-template-rows: 3rem 1fr; grid-template-columns: 1fr",
            partial_cards$card_train_fits(ns)
          )
        )
      )
    ),
    tags$script(src = "static/index.js", type = "module")
  )
}

server <- function(id) {
  # NOTE: There are several reactives at play
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    selected <- reactiveVal(c(4, 5)) # INFO: The selected number of neurons in the hyperparam card
    model_opts <- reactiveValues(
      seed = NULL,
      neuron = NULL,
      epochs = NULL
    ) # INFO: The details of the current selected point
    dataset_r <- reactiveVal(NULL) # INFO: The fits dataset containing the train test fits

    metric_files <- list.files(
      here("metrics"),
      pattern = "*.lz4",
      full.names = TRUE
    )
    # If the metrics are on disk then populate the reactive variable
    if (length(metric_files) != 0) {
      metrics <- lapply(metric_files, read_parquet) |>
        process_metrics()
      metrics_r <- reactiveVal(metrics)
    } else {
      metrics_r <- reactiveVal(NULL)
    }

    # INFO: State for the fit progress card
    fit_diag <- reactiveValues(
      progress = NULL,
      start_time = NULL,
      time_spent = NULL,
      to_be_fitted = NULL,
      fitted = list.files("fits", pattern = ".lz4") |> length()
    )

    # INFO: This observe does:
    # Continuously monitors the status of a task (par_task) and processes metrics related to that task.
    # if the task is running, it calls a function 'metrics_r' to potentially update metrics.
    # If the task encounters an error, it prints the resulting error data.
    # it requires the task to be in a "success" state before proceeding.
    # Upon success, it prints the final result, reads all .lz4 metric files from the "metrics" directory,
    # processes these metrics using a 'process_metrics' function, updates the select inputs with selected neurons
    # and finally invokes an animation task with the processed metrics
    # and specified metric names ("f1", "acc").
    observe({
      print(par_task$status())
      if (par_task$status() == "running") {
        metrics_r(NULL)
      }
      if (par_task$status() == "error") {
        print(par_task$result())
      }
      req(par_task$status() == "success")
      print("-------- success -------- ")
      print(par_task$result())

      print("reading metric files")
      metric_files <- list.files(
        here("metrics"),
        pattern = "*.lz4",
        full.names = TRUE
      )
      metrics <- lapply(metric_files, read_parquet) |>
        process_metrics()
      print(metrics)
      metrics_r(metrics)
      neuron_vec <- unique(metrics$neuron)
      names(neuron_vec) <- paste(neuron_vec, "neurons")
      print(neuron_vec)
      updateSelectizeInput(
        session,
        "anim_select_neuron",
        choices = neuron_vec
      )
      updateSelectizeInput(
        session,
        "anim_select_metric",
        choices = c("F1 Score" = "f1", "Accuracy" = "acc")
      )
      anim_task$invoke(
        unique(metrics$neuron)[1],
        "f1",
        metrics,
        isolate(input$svelte_data)
      )
    })

    # INFO: This observe event does:
    # basically reruns the animation task if the controls change
    # requires that the animation controls are selected and that the metrics table is ready along with the decision boundary
    # finally invokes the animation task
    observeEvent(c(input$anim_select_neuron, input$anim_select_metric), {
      req(
        !is.null(input$anim_select_neuron),
        !is.null(input$anim_select_metric),
        !is.null(isolate(metrics_r())),
        !is.null(isolate(input$svelte_data))
      )
      print(list(
        input$anim_select_neuron,
        input$anim_select_metric,
        isolate(metrics_r()),
        isolate(input$svelte_data)
      ))
      anim_task$invoke(
        input$anim_select_neuron,
        input$anim_select_metric,
        isolate(metrics_r()),
        isolate(input$svelte_data)
      )
    })

    output$anim_ui <- renderUI({
      print(glue("anim task status {anim_task$status()}"))
      print(anim_task$result())
      if (anim_task$status() == "success") {
        if (input$anim_btn %% 2 == 1) {
          return(
            list(
              img(src = anim_task$result(), style = "width: 100%")
            )
          )
        } else {
          return(list())
        }
      }
    })

    output$fit_percentage <- renderText({
      req(fit_diag)
      return(
        glue(
          "{fit_diag$progress} / {fit_diag$to_be_fitted} fitted, {round((fit_diag$progress / fit_diag$to_be_fitted) * 100)}% done"
        )
      )
    })

    output$fit_time <- renderText({
      req(fit_diag$time_spent)
      print(fit_diag$time_spent)
      return(glue("in {round(fit_diag$time_spent, 2)} seconds"))
    })

    output$fitted_models <- renderText({
      req(fit_diag)
      return(glue("{fit_diag$fitted} models saved on disk before"))
    })

    # INFO: This ensures that the timer in the model fit gets updated
    observe({
      # print(par_task$status())
      if (par_task$status() == "running") {
        invalidateLater(500)
        currently_fitted <- list.files("fits", pattern = ".lz4") |> length()
        finished_fitted <- currently_fitted - fit_diag$fitted
        fit_diag$progress <- finished_fitted
        fit_diag$time_spent <- as.numeric(Sys.time()) - fit_diag$start_time
      } else {
        fit_diag$fitted <- list.files("fits", pattern = ".lz4") |> length()
      }
    })

    # INFO: This runs when the a dot is selected and the individual spread is updated
    observeEvent(input$metrics_selected, {
      print(input$metrics_selected)
      req(input$metrics_selected)
      sel_id <- input$metrics_selected[length(input$metrics_selected)]
      row <- metrics_r() |> filter(row_id == sel_id)
      if (nrow(row) > 0) {
        print("====================")
        print(row)
        model_opts$seed <- as.numeric(row$seed[1])
        model_opts$neuron <- as.numeric(row$neuron[1])
        model_opts$epochs <- as.numeric(row$epoch[1])
        dataset_r(get_dataset(
          model_opts$seed,
          model_opts$neuron,
          model_opts$epochs
        ))
      }
    })

    # INFO: After clear state,
    # The spread plot needs to hide
    # The model fit diagnostics needs to be cleared
    # The animation needs to be hidden
    # The individual plots needs to be hidden
    observeEvent(input$clear_state, {
      system2(
        "rm",
        args = c(
          "-f",
          "fits/*.lz4",
          "metrics/*.lz4",
          "data/*.lz4",
          "plots/*.png"
        )
      )
      fit_diag$fitted <- list.files("fits", pattern = ".lz4") |> length()
      fit_diag$progress <- NULL
      dataset_r(NULL)
      # progress(NULL)
    })

    # INFO: Toggle each button with css colors
    lapply(3:10, function(i) {
      btn_id <- paste0("btn_", i)
      observeEvent(input[[btn_id]], {
        current <- selected()
        if (i %in% current) {
          selected(setdiff(current, i))
          session$sendCustomMessage(
            "removeClass",
            list(selector = paste0("#", ns(btn_id)), class = "active")
          )
          session$sendCustomMessage(
            "removeClass",
            list(selector = paste0("#", ns(btn_id)), class = "primary")
          )
        } else {
          selected(c(current, i))
          session$sendCustomMessage(
            "addClass",
            list(selector = paste0("#", ns(btn_id)), class = "active")
          )
          session$sendCustomMessage(
            "addClass",
            list(selector = paste0("#", ns(btn_id)), class = "primary")
          )
        }
      })
    })

    output$train <- renderPlot({
      req(dataset_r())
      plot_train(dataset_r(), isolate(input$svelte_data))
    })

    output$truth <- renderPlot({
      req(dataset_r())
      plot_bound(dataset_r(), isolate(input$svelte_data))
    })

    output$metrics <- renderGirafe({
      req(metrics_r())
      plot_obj <- plot_metrics(metrics_r())
      return(girafe(ggobj = plot_obj))
    })

    output$hyperparam_status <- renderText({
      req(input$per_val, length(selected()))
      fit_diag$to_be_fitted <- input$per_val * length(selected())
      return(glue("Fitting {input$per_val * length(selected())} models"))
    })

    # observeEvent(input$svelte_data, {
    #   print("in observeEvent")
    #   print(input$svelte_data)
    # })

    # INFO: Fits models given that the decision boundary is given
    observeEvent(input$fit_models, {
      # if(!"svelte_data" %in% input) {
      #   session$sendCustomMessage("getSvelteData", 1)
      # }
      req(input$svelte_data)
      print("Received from Svelte:")
      # print(input$svelte_data)
      req(length(selected()) != 0)
      fit_diag$start_time <- as.numeric(Sys.time())
      fit_diag$progress <- 0
      print("starting parallel task")
      par_task$invoke(input$svelte_data, selected(), input$per_val)
    })
  })
}
