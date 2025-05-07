# This file is to generate the images to be used for the tutorial. It is going to be fixed most likely so just go cuckoo bananas

library(tidyverse)
library(arrow)
library(MetBrewer)
library(here)
library(jsonlite)
g <- glue::glue

svelte_data <- "[[-10,-10],[-8.875,-3.75],[-4.21875,-3.75],[-0.3125,1.25],[5,-5],[10,10]]"

set_color_theme <- function(.discrete = TRUE) {
  j <- met.brewer("Java", 3)
  return(list(scale_color_manual(values = j), scale_fill_manual(values = j)))
}
trdata <- read_parquet("data/train_df_e8c249741a6216445c1edd117488ef326fa93d20.parquet.lz4")


first_seed <- 87353 
second_seed <- 95851
third_seed <- 79536

pl <- function(.data){
  ggplot(.data, aes(x = x, y = y, color = factor(preds))) +
    geom_point(show.legend = F) +
    geom_line(data = fromJSON(svelte_data) |> as.data.frame() |> setNames(c("x", "y")),
              aes(x = x, y = y), linewidth = 2, alpha = 0.5, color = "white", inherit.aes = FALSE) +
    coord_equal() +
    theme_void() +
    set_color_theme()
}

sv <- function(p, f){
  ggsave(plot = p,filename=f,width=540,height=540,units="px",bg="white",device="png")
}

first_fit <- read_parquet(g("fits/5_{first_seed}_500_fit.parquet.lz4"))
second_fit <- read_parquet(g("fits/5_{second_seed}_500_fit.parquet.lz4"))
third_fit <- read_parquet(g("fits/5_{third_seed}_500_fit.parquet.lz4"))

tpl <- ggplot(trdata, aes(x = x, y = y, color = factor(class))) +
    geom_point(size = 0.5, show.legend = F) +
    coord_equal() +
    theme_void() +
    set_color_theme()

sv(tpl, here("app/static/tut_1.png"))
sv(pl(first_fit), here("app/static/tut_2.png"))
sv(pl(second_fit), here("app/static/tut_3.png"))
sv(pl(third_fit), here("app/static/tut_4.png"))

