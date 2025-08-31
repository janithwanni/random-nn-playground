box::use(
  dplyr[filter, arrange],
  shiny[ExtendedTask],
  future[future, plan, multisession],
  future.apply[future_lapply],
  glue[glue],
  gifski[gifski],
  ggplot2[ggsave],
  here[here],
  arrow[read_parquet]
)

box::use(
  app / logic / plot_utils[plot_metrics_nonint, plot_bound]
)

par_task <- ExtendedTask$new(function(jsonstr, test_neurons, per_val) {
  print(glue("ext task {jsonstr}"))
  future({
    neuronStr <- paste0(test_neurons, collapse = ",")
    exit_code <- system2(
      "uv",
      args = c(
        "run",
        "python",
        "sota_seed_run.py",
        jsonstr,
        neuronStr,
        per_val
      ),
      stdout = "out.log",
      stderr = "err.log"
    )
    print(glue("finished task with {exit_code}"))
    if (exit_code == 0) {
      return("done")
    } else {
      return("fail")
    }
  })
})

anim_task <- ExtendedTask$new(function(.neuron, sort_metric, metrics, bound) {
  future({
    width <- 1080
    height <- 2160
    static_path <- glue(
      "static/anims/animation_{round(as.numeric(Sys.time()))}.gif"
    )
    save_file <- glue("app/{static_path}")
    print(glue("anim_task ext task {.neuron} {sort_metric}"))
    m <- metrics |>
      filter(metric == sort_metric, neuron == .neuron) |>
      arrange(val)
    s <- m$seed
    pl <- lapply(s, function(x) {
      plot_file <- here(glue("plots/{x}_{.neuron}.png"))
      fit_data <- read_parquet(glue("fits/{.neuron}_{x}_500_fit.parquet.lz4"))
      p2 <- plot_metrics_nonint(m, x)
      p1 <- plot_bound(fit_data, bound)
      library(patchwork)
      combined <- p1 / p2
      print(plot_file)
      ggsave(
        plot = combined,
        filename = plot_file,
        width = width,
        height = height,
        units = "px",
        bg = "white",
        device = "png"
      )
      print("===== ")
      print(plot_file)
      return(plot_file)
    })
    gifski(
      png_files = unlist(pl),
      gif_file = here(save_file),
      delay = 0.1,
      width = width,
      height = height
    )
    return(static_path)
  })
})
