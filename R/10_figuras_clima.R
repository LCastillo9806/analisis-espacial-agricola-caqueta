# Figuras de lluvia: régimen, interpolación y relación con los rendimientos.
source("R/00_config.R"); source("R/tema_figuras.R")
r <- rast(file.path(DIR_DATOS, "chirps/chirps_v2_mensual.tif"))
mun <- st_read(file.path(DIR_RES, "municipios.gpkg"), quiet = TRUE)
num <- function(x, d = 0) formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ",")
FUENTE <- "Fuente: CHIRPS v2.0 (Climate Hazards Center, UC Santa Barbara), copia de IRI; límites: DANE, MGN 2018."

# --- Figura 7: media anual y régimen mensual -------------------------------
m <- project(sum(r) / length(ANIOS_CLIMA), paste0("EPSG:", CRS_PLANO), res = 2500)
m <- as.data.frame(mask(m, vect(mun)), xy = TRUE); names(m)[3] <- "mm"
a <- ggplot() + geom_raster(data = m, aes(x, y, fill = mm)) +
  geom_sf(data = mun, fill = NA, colour = "white", linewidth = 0.3) +
  scale_fill_stepsn(colours = RAMPA, breaks = c(2500, 3000, 3500, 4000), labels = num, name = "mm por año",
                    guide = guide_coloursteps(barwidth = 11, barheight = 0.5, title.position = "top")) +
  annotation_scale(location = "bl", style = "ticks", line_col = TINTA_SUAVE, text_col = TINTA_SUAVE) +
  labs(subtitle = "Lluvia media anual, 2007-2025") + tema_mapa() + theme(legend.position = "bottom")
ll <- read_csv(file.path(DIR_RES, "lluvia_mensual_municipio.csv"), show_col_types = FALSE)
me <- ll |> group_by(anio, mes) |> summarise(mm = mean(mm), .groups = "drop") |> group_by(mes) |>
  summarise(med = mean(mm), lo = quantile(mm, 0.1), hi = quantile(mm, 0.9))
b <- ggplot(me, aes(mes, med)) + geom_ribbon(aes(ymin = lo, ymax = hi), fill = AZUL, alpha = 0.18) +
  geom_line(colour = AZUL, linewidth = 0.9) + geom_point(colour = AZUL, size = 2) +
  scale_x_continuous(breaks = 1:12, labels = c("E","F","M","A","M","J","J","A","S","O","N","D")) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.05))) +
  labs(subtitle = "Media de los 16 municipios (mm por mes)", x = NULL, y = NULL) + tema_base()
g7 <- (a | b) + plot_layout(widths = c(1.35, 1)) + plot_annotation(
  title = "Llueve más en el sur y el suroccidente, con un máximo en mayo",
  caption = paste0("Banda: entre los percentiles 10 y 90 de los años 2007-2025.\n", FUENTE), theme = tema_base())
stopifnot(which.max(me$med) == 5)
guardar(g7, "fig07_lluvia.png", 11, 5.8)

# --- Figura 8: superficies y error de cada método ---------------------------
ej <- readRDS(file.path(DIR_RES, "interpolacion_ejemplo.rds"))
MET <- c("Thiessen", "IDW", "Kriging ordinario")
cu <- ej$celdas; names(cu)[names(cu) == "Kriging.ordinario"] <- "Kriging ordinario"
xy <- st_coordinates(st_transform(cu, 4326))
lar <- cbind(as.data.frame(xy), st_drop_geometry(cu)) |> select(X, Y, `CHIRPS (referencia)` = v, all_of(MET)) |>
  pivot_longer(-c(X, Y), names_to = "k", values_to = "mm") |> mutate(k = factor(k, c("CHIRPS (referencia)", MET)))
pt <- cbind(as.data.frame(st_coordinates(st_transform(ej$puntos, 4326))))
a <- ggplot(lar, aes(X, Y)) + geom_tile(aes(fill = mm), width = 0.0505, height = 0.0505) +
  geom_point(data = pt, shape = 21, fill = "white", colour = TINTA, size = 0.9, stroke = 0.35) +
  facet_wrap(~k, nrow = 2) + coord_quickmap() +
  scale_fill_gradientn(colours = RAMPA, name = "mm", guide = guide_colourbar(barwidth = 0.6, barheight = 8)) +
  labs(subtitle = "Marzo de 2020 a partir de 60 puntos") + tema_mapa()
rs <- read_csv(file.path(DIR_RES, "interpolacion_resumen.csv"), show_col_types = FALSE) |> filter(metodo %in% MET) |>
  mutate(metodo = factor(metodo, MET), variable = factor(variable, c("marzo_2020", "media_anual"),
                                                       c("Marzo de 2020", "Media anual")))
b <- ggplot(rs, aes(n, recm_medio, colour = metodo)) + geom_line(linewidth = 0.9) + geom_point(size = 2.4) +
  facet_wrap(~variable, ncol = 1, scales = "free_y") +
  scale_colour_manual(values = c("#00b894", NARANJA, AZUL), name = NULL) +
  scale_x_continuous(breaks = c(30, 60, 120)) + scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.08))) +
  labs(subtitle = "Error en celdas ocultas (RECM, mm)", x = "Puntos usados", y = NULL) +
  tema_base() + theme(legend.position = "bottom")
g8 <- (a | b) + plot_layout(widths = c(1.9, 1)) + plot_annotation(
  title = "El kriging ordinario es el método con menor error",
  caption = paste0("RECM: raíz del error cuadrático medio, promedio de 30 muestras al azar. Puntos blancos: celdas usadas para interpolar.\n", FUENTE),
  theme = tema_base())
gan <- rs |> group_by(variable, n) |> slice_min(recm_medio, n = 1); stopifnot(all(gan$metodo == "Kriging ordinario"))
guardar(g8, "fig08_interpolacion.png", 11, 6.6)

# --- Figura 9: lluvia y rendimiento ----------------------------------------
ef <- read_csv(file.path(DIR_RES, "efecto_lluvia_rendimiento.csv"), show_col_types = FALSE)
bon <- c(PLATANO = "Plátano", MAIZ = "Maíz (grano)", YUCA = "Yuca", `CAÑA` = "Caña", CACAO = "Cacao", ARROZ = "Arroz")
ef <- ef |> mutate(nombre = reorder(paste0(bon[cultivo], "  (n = ", n, ")"), efecto_pct))
stopifnot(all(ef$ic_inf < 0 & ef$ic_sup > 0))
g9 <- ggplot(ef, aes(efecto_pct, nombre)) + geom_vline(xintercept = 0, colour = "#9a9a9a", linewidth = 0.5) +
  geom_segment(aes(x = ic_inf, xend = ic_sup, yend = nombre), colour = AZUL, linewidth = 1) +
  geom_point(colour = AZUL, size = 3.2) +
  geom_text(aes(label = sub("^-0,0$", "0,0", num(efecto_pct, 1))), vjust = -1, size = 3, colour = TINTA) +
  labs(title = "La lluvia anual no muestra un efecto detectable sobre los rendimientos",
       x = "Cambio en el rendimiento por cada 100 mm más de lluvia al año (%)", y = NULL,
       caption = paste("Líneas: intervalos de confianza del 95 %, con errores agrupados por municipio.",
                       "Modelo con efectos fijos de municipio y serie, y de año. n: observaciones municipio-año.",
                       "Fuentes: EVA 2007-2025; CHIRPS v2.0.", sep = "\n")) +
  tema_base() + theme(panel.grid.major.y = element_blank())
guardar(g9, "fig09_lluvia_rendimiento.png", 9, 5)
