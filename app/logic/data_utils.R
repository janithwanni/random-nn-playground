box::use(
  arrow[read_parquet],
  dplyr[filter, bind_rows, mutate, row_number],
  tidyr[pivot_longer],
  glue[glue]
)
get_dataset <- function(seed, neuron, epoch, origin_filter = NULL) {
  d <- read_parquet(glue("fits/{neuron}_{seed}_{epoch}_fit.parquet.lz4"))
  if (is.null(origin_filter)) {
    return(d)
  } else {
    return(d |> filter(origin == origin_filter))
  }
}

process_metrics <- function(metrics) {
  metrics |> 
    bind_rows() |>
    mutate(row_id = row_number()) |>
    pivot_longer(c(f1, acc), names_to = "metric", values_to = "val")
}
