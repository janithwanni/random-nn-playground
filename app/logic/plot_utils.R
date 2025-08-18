box::use(
  ggplot2[scale_color_manual, scale_fill_manual, scale_alpha_manual, scale_size_manual, ggplot, aes, theme_minimal, theme_void, labs, geom_point, geom_line, coord_equal],
  ggiraph[geom_point_interactive],
  ggbeeswarm[position_quasirandom],
  MetBrewer[met.brewer],
  jsonlite[fromJSON],
  dplyr[filter],
  stats[setNames],
  dplyr[mutate]
)
set_color_theme <- function(.discrete = TRUE) {
  j <- met.brewer("Java", 3)
  return(list(scale_color_manual(values = j), scale_fill_manual(values = j)))
}

plot_metrics <- function(metrics) {
  plot_obj <- ggplot(metrics, aes(y = metric, x = val, data_id = row_id, tooltip = seed, color = factor(neuron))) +
    geom_point_interactive(size = 2, hover_nearest = TRUE, position = position_quasirandom(), show.legend = TRUE) +
    theme_minimal() +
    labs(color = "# of neurons") + 
    #TODO: limit it to 0.8 and 1
    lims(x = c(0.8, 1)) +
    scale_color_manual(
      values = c(
        '#793a86', '#a963b2', '#dc8ee0',
        '#86311e', '#b35c41', '#e08868')
    )
  return(plot_obj)
}

plot_metrics_nonint <- function(metrics, .seed) {
  plot_obj <- metrics |> mutate(highlight = ifelse(seed == .seed, TRUE, FALSE)) |> 
    ggplot(aes(y = metric, x = val, data_id = row_id, tooltip = seed, color = neuron, size = factor(highlight), alpha = factor(highlight))) +
    geom_point(size = 1, position = position_quasirandom(), show.legend = FALSE) +
    theme_minimal() +
    scale_alpha_manual(values = c(0.3, 1))+
    scale_size_manual(values = c(0.5, 2))
  return(plot_obj)
}

plot_train <- function(dataset, svelte_data) {
  data_obj <- dataset |> filter(origin == "train")
  ggplot(data_obj, aes(x = x, y = y, color = factor(preds))) +
    geom_point(show.legend = F) +
    geom_line(data = fromJSON(svelte_data) |> as.data.frame() |> setNames(c("x", "y")),
              aes(x = x, y = y), linewidth = 2, alpha = 0.5, color = "white", inherit.aes = FALSE) +
    coord_equal() +
    labs(title = "Training set predictions") +
    theme_void() +
    set_color_theme()
}

plot_bound <- function(dataset, svelte_data) {
  data_obj <- dataset |> filter(origin == "truth")
  ggplot(data_obj, aes(x = x, y = y, color = factor(preds))) +
    geom_point(show.legend = F) +
    geom_line(data = fromJSON(svelte_data) |> as.data.frame() |> setNames(c("x", "y")),
              aes(x = x, y = y), linewidth = 2, alpha = 0.5, color = "white", inherit.aes = FALSE) +
    coord_equal() +
    labs(title = "Model boundary") +
    theme_void() +
    set_color_theme()
}


