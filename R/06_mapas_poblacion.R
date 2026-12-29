# Número aproximado de personas en NBI: símbolos proporcionales y mapa de puntos.
source("R/00_config.R"); source("R/tema_figuras.R")
pob <- suppressMessages(readxl::read_excel(
  file.path(DIR_DATOS, "poblacion/PPED-AreaMun-2018-2042_VP.xlsx"),
  sheet = "PobMunicipalxÁrea", skip = 7, col_types = "text",
  col_names = c("dp", "dpto", "cod", "nombre", "anio", "zona", "personas"))) |>
  filter(dp == DPTO, anio == "2018", zona == "Total") |>
  transmute(cod, personas = as.numeric(personas))
mun <- st_read(file.path(DIR_RES, "municipios.gpkg"), quiet = TRUE) |> left_join(pob, by = "cod")
stopifnot(nrow(mun) == 16, !anyNA(mun$personas))
# Aproximación: el % de NBI se calcula sobre personas en hogares particulares,
# y aquí se aplica a la población total estimada; por eso se redondea a centenas.
mun$en_nbi <- round(mun$personas * mun$nbi / 100, -2)
miles <- function(x) formatC(x, format = "d", big.mark = ".", decimal.mark = ",")
stopifnot(all(diag(st_within(centro_interior(mun), mun, sparse = FALSE))))
base <- geom_sf(data = mun, fill = "#f2f2f2", colour = "#bdbdbd", linewidth = 0.3)
pts <- centro_interior(mun) |> arrange(desc(en_nbi))

a <- ggplot() + base +
  geom_sf(data = pts, aes(size = en_nbi), shape = 21, fill = AZUL, colour = "white", alpha = 0.8, stroke = 0.6) +
  scale_size_area(max_size = 13, breaks = c(2000, 10000, 20000), labels = miles, name = "Personas en NBI") +
  labs(subtitle = "Símbolos proporcionales (área del círculo)") + tema_mapa() + theme(legend.position = "bottom")
set.seed(2026)
POR_PUNTO <- 200
dots <- st_sample(mun, size = round(mun$en_nbi / POR_PUNTO), exact = TRUE)
b <- ggplot() + base + geom_sf(data = dots, colour = AZUL, size = 0.55) +
  annotation_scale(location = "bl", style = "ticks", line_col = TINTA_SUAVE, text_col = TINTA_SUAVE) +
  labs(subtitle = paste0("Un punto = ", POR_PUNTO, " personas")) + tema_mapa()
g <- (a | b) + plot_annotation(
  title = "En número de personas, Florencia y San Vicente del Caguán van primero",
  caption = paste0("Posición de los puntos simulada: al azar dentro de cada municipio, no indica viviendas.\n",
                   "Personas en NBI = población 2018 (DANE, proyecciones PPED) × % de NBI; valor aproximado.\n", FUENTE_NBI), theme = tema_base())
guardar(g, "fig04_nbi_personas.png", 11, 6.2)
r <- st_drop_geometry(mun) |> select(cod, municipio, personas, nbi, en_nbi) |> arrange(desc(en_nbi))
write_csv(r, file.path(DIR_RES, "personas_nbi.csv")); print(r); cat("total", sum(r$personas), sum(r$en_nbi), "\n")
