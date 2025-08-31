box::use(
  ggplot2[
    scale_color_manual,
    scale_fill_manual,
    scale_alpha_manual,
    scale_size_manual,
    ggplot,
    aes,
    theme_minimal,
    theme_void,
    labs,
    lims,
    geom_point,
    geom_line,
    coord_equal
  ],
  ggiraph[geom_point_interactive],
  ggbeeswarm[position_quasirandom],
  MetBrewer[met.brewer],
  jsonlite[fromJSON],
  dplyr[filter],
  stats[setNames],
  dplyr[mutate, case_when]
)
set_color_theme <- function(.discrete = TRUE) {
  j <- met.brewer("Java", 3)
  return(list(scale_color_manual(values = j), scale_fill_manual(values = j)))
}

plot_metrics <- function(metrics) {
  plot_data <- metrics |>
    mutate(tooltip_txt = paste(neuron, ' neuron with seed ', seed)) |>
    mutate(
      metric = case_when(
        metric == "f1" ~ "F1 Score",
        metric == "acc" ~ "Accuracy"
      )
    )
  plot_obj <- ggplot(
    plot_data,
    aes(
      y = metric,
      x = val,
      data_id = row_id,
      tooltip = tooltip_txt,
      color = factor(neuron)
    )
  ) +
    geom_point_interactive(
      size = 2,
      hover_nearest = TRUE,
      position = position_quasirandom(),
      show.legend = TRUE
    ) +
    theme_minimal() +
    labs(color = "Neurons", x = "Metric Name", y = "Metric Value") +
    lims(x = c(0.8, 1)) +
    scale_color_manual(
      values = c(
        '#793a86',
        '#a963b2',
        '#dc8ee0',
        '#86311e',
        '#b35c41',
        '#e08868'
      )
    )
  return(plot_obj)
}

# The non interactive version of the plot
plot_metrics_nonint <- function(metrics, .seed) {
  plot_obj <- metrics |>
    mutate(highlight = ifelse(seed == .seed, TRUE, FALSE)) |>
    mutate(
      metric = case_when(
        metric == "f1" ~ "F1 Score",
        metric == "acc" ~ "Accuracy"
      )
    ) |>
    ggplot(aes(
      y = metric,
      x = val,
      data_id = row_id,
      tooltip = seed,
      color = neuron,
      size = factor(highlight),
      alpha = factor(highlight)
    )) +
    geom_point(
      size = 1,
      position = position_quasirandom(),
      show.legend = FALSE
    ) +
    labs(color = "Neurons", x = "Metric Name", y = "") +
    lims(x = c(0.8, 1)) +
    theme_minimal() +
    scale_alpha_manual(values = c(0.3, 1)) +
    scale_size_manual(values = c(0.5, 2))
  return(plot_obj)
}

plot_train <- function(dataset, svelte_data) {
  data_obj <- dataset |> filter(origin == "train")
  ggplot(data_obj, aes(x = x, y = y, color = factor(preds))) +
    geom_point(show.legend = F) +
    geom_line(
      data = fromJSON(svelte_data) |> as.data.frame() |> setNames(c("x", "y")),
      aes(x = x, y = y),
      linewidth = 2,
      alpha = 0.5,
      color = "white",
      inherit.aes = FALSE
    ) +
    coord_equal() +
    labs(title = "Training set predictions") +
    theme_void() +
    set_color_theme()
}

plot_bound <- function(dataset, svelte_data) {
  data_obj <- dataset |> filter(origin == "truth")
  ggplot(data_obj, aes(x = x, y = y, color = factor(preds))) +
    geom_point(show.legend = F) +
    geom_line(
      data = fromJSON(svelte_data) |> as.data.frame() |> setNames(c("x", "y")),
      aes(x = x, y = y),
      linewidth = 2,
      alpha = 0.5,
      color = "white",
      inherit.aes = FALSE
    ) +
    coord_equal() +
    labs(title = "Model boundary", x = "", y = "") +
    theme_void() +
    set_color_theme()
}
