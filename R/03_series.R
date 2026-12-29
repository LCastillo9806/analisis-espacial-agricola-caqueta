# Serie histórica: área cosechada por cultivo y cambio entre 2007-2009 y 2023-2025.
source("R/00_config.R")
anual <- read_csv(file.path(DIR_RES, "eva_anual_municipio.csv"), show_col_types = FALSE,
                  col_types = cols(cod = col_character()))
PRINC <- c("PLATANO", "MAIZ", "YUCA", "CAÑA", "CAFE", "ARROZ", "CACAO", "CAUCHO", "PIÑA")

dep <- anual |> group_by(serie, anio, cultivo, estado) |>
  summarise(municipios = n_distinct(cod[cosechada > 0]), semestre_faltante = any(semestre_faltante),
            across(c(sembrada, cosechada, produccion), sum), .groups = "drop") |>
  mutate(rend = if_else(cosechada > 0, produccion / cosechada, NA_real_))
write_csv(dep, file.path(DIR_RES, "serie_departamental.csv"))

# Medias trienales para no depender de un año; los ausentes cuentan como cero.
tri <- function(d) d |>
  mutate(per = case_when(anio %in% 2007:2009 ~ "ini", anio %in% 2023:2025 ~ "fin")) |>
  filter(!is.na(per))
camb <- tri(anual) |> group_by(cultivo, per) |>
  summarise(ha = sum(cosechada) / 3, .groups = "drop") |>
  pivot_wider(names_from = per, values_from = ha, values_fill = 0) |>
  mutate(dif_ha = fin - ini, cambio_pct = if_else(ini > 0, 100 * dif_ha / ini, NA_real_)) |>
  arrange(desc(abs(dif_ha)))
write_csv(camb, file.path(DIR_RES, "cambio_area_cultivos.csv"))

camb_mun <- tri(anual) |> filter(cultivo %in% PRINC) |> group_by(cod, cultivo, per) |>
  summarise(ha = sum(cosechada) / 3, .groups = "drop") |>
  complete(cod, cultivo, per, fill = list(ha = 0)) |>
  pivot_wider(names_from = per, values_from = ha) |> mutate(dif_ha = fin - ini)
write_csv(camb_mun, file.path(DIR_RES, "cambio_area_municipio.csv"))

print(as.data.frame(camb |> filter(cultivo %in% PRINC) |> mutate(across(where(is.numeric), \(x) round(x, 1)))))
