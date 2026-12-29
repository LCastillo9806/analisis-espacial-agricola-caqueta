# Autocorrelación espacial (Moran) del área cosechada, el rendimiento y el NBI.
# Con 16 municipios la potencia es baja: se usa permutación, dos matrices de
# vecindad y corrección de Benjamini-Hochberg.
source("R/00_config.R")
suppressPackageStartupMessages(library(spdep))
set.seed(2026)
mun <- st_read(file.path(DIR_RES, "municipios.gpkg"), quiet = TRUE) |> arrange(cod)
anual <- read_csv(file.path(DIR_RES, "eva_anual_municipio.csv"), show_col_types = FALSE,
                  col_types = cols(cod = col_character()))
rec <- anual |> filter(anio %in% 2019:2025)

area <- rec |> group_by(cod, cultivo) |> summarise(ha = sum(cosechada) / 7, .groups = "drop") |>
  filter(cultivo %in% c("PLATANO", "MAIZ", "YUCA", "CAÑA", "CACAO", "ARROZ", "CAFE")) |>
  complete(cod = mun$cod, cultivo, fill = list(ha = 0)) |>
  left_join(st_drop_geometry(mun)[c("cod", "area_km2")], by = "cod") |>
  mutate(v = log1p(100 * ha / area_km2), variable = paste("densidad", cultivo)) |>
  select(cod, variable, v)
rend <- rec |> filter((cultivo %in% c("PLATANO", "YUCA", "CAÑA", "CACAO")) |
                        (cultivo == "MAIZ" & estado == "GRANO SECO")) |>
  group_by(cod, cultivo) |> summarise(v = sum(produccion) / sum(cosechada), .groups = "drop") |>
  filter(is.finite(v)) |> mutate(variable = paste("rendimiento", cultivo)) |> select(cod, variable, v)
soc <- st_drop_geometry(mun) |> select(cod, nbi, miseria, nbi_rural) |>
  pivot_longer(-cod, names_to = "variable", values_to = "v")
todo <- bind_rows(area, rend, soc)

probar <- function(d, tipo) {
  g <- mun[match(d$cod, mun$cod), ]
  nb <- if (tipo == "reina") poly2nb(g, queen = TRUE, snap = 50) else
    knn2nb(knearneigh(st_coordinates(st_point_on_surface(st_geometry(g))), k = 4))
  w <- nb2listw(nb, style = "W", zero.policy = TRUE)
  m <- moran.mc(d$v, w, nsim = 9999, zero.policy = TRUE, alternative = "greater")
  tibble(vecindad = tipo, n = nrow(d), sin_vecinos = sum(card(nb) == 0),
         I = unname(m$statistic), esperado = -1 / (nrow(d) - 1), p = m$p.value)
}
res <- todo |> group_by(variable) |>
  group_modify(\(d, k) bind_rows(probar(d, "reina"), probar(d, "k4"))) |>
  group_by(vecindad) |> mutate(p_bh = p.adjust(p, "BH")) |> ungroup()
write_csv(res, file.path(DIR_RES, "moran_global.csv"))
write_csv(todo, file.path(DIR_RES, "moran_variables.csv"))
print(as.data.frame(res |> mutate(across(where(is.numeric), \(x) round(x, 4)))))
