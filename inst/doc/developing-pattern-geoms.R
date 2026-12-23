## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  dev = "ragg_png",
  fig.width = 6,
  fig.height = 3.5,
  comment = "#>"
)
has_hexbin <- requireNamespace("hexbin", quietly = TRUE)

## ----setup--------------------------------------------------------------------
library("ggplot2")
library("ggpattern")

## ----with-pattern, eval = requireNamespace("magick", quietly = TRUE)----------
ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  with_pattern(geom_smooth(method = "lm", formula = y ~ x),
               pattern = "plasma", pattern_alpha = 0.7)

## ----make-geom-pattern-function-----------------------------------------------
geom_smooth_pattern <- make_geom_pattern(geom_smooth)

ggplot(mtcars, aes(mpg, wt, colour = factor(am), pattern = factor(am))) +
  geom_point() +
  geom_smooth_pattern(method = "lm", formula = y ~ x,
                      pattern_colour = "grey40", pattern_spacing = 0.03)

## ----make-geom-pattern, eval = requireNamespace("ggridges", quietly = TRUE)----
GeomDensityRidgesPattern <- make_GeomPattern(ggridges::GeomDensityRidges)
geom_density_ridges_pattern <- make_constructor(GeomDensityRidgesPattern,
                                                stat = ggridges::StatDensityRidges,
                                                position = ggridges::position_points_sina())

ggplot(iris, aes(Sepal.Length, Species, pattern = Species)) +
  geom_density_ridges_pattern(pattern_spacing = 0.03)

## ----onload, eval = FALSE-----------------------------------------------------
# GeomDensityRidgesPattern <- NULL
# geom_density_ridges_pattern <- NULL
# 
# .onLoad <- function(libname, pkgname) {
#   GeomDensityRidgesPattern <<- ggpattern::make_GeomPattern(ggridges::GeomDensityRidges)
#   geom_density_ridges_pattern <<- ggplot2::make_constructor(GeomDensityRidgesPattern,
#                                                             stat = ggridges::StatDensityRidges,
#                                                             position = ggridges::position_points_sina())
# }

## ----hex, eval = has_hexbin---------------------------------------------------
GeomHexPattern2 <- ggproto("GeomHexPattern2", GeomHex,
  default_aes = aes(!!!GeomHex$default_aes, !!!default_pattern_aes()),
  draw_group = function(self, data, panel_params, coord, ...) {
    grob <- ggproto_parent(GeomHex, self)$draw_group(data, panel_params, coord, ...)
    with_pattern_aes(grob, data) # one row per hexagon
  },
  draw_key = function(data, params, size) {
    with_pattern_key(draw_key_polygon(data, params, size), data, size)
  }
)

ggplot(diamonds, aes(carat, price)) +
  stat_bin_hex(aes(pattern_fill = after_stat(count) > 1000),
               geom = GeomHexPattern2, bins = 12, pattern_density = 0.3) +
  labs(pattern_fill = "count > 1000")

