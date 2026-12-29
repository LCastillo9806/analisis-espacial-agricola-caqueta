# Cartografía temática del NBI 2018: total, brecha urbano-rural y componentes.
source("R/00_config.R"); source("R/tema_figuras.R")
mun <- st_read(file.path(DIR_RES, "municipios.gpkg"), quiet = TRUE)
nombre <- function(x) {
  x <- tools::toTitleCase(tolower(x)); x <- gsub(" De ", " de ", x); gsub(" Los ", " los ", gsub(" Del ", " del ", x))
}
mun$municipio <- nombre(mun$municipio)
coma <- function(x) formatC(x, format = "f", digits = 1, decimal.mark = ",")
GRANDES <- c("18756", "18150", "18753", "18592")
pts <- centro_interior(mun)
claro <- function(v, corte) ifelse(v >= corte, "white", TINTA)

# --- Figura 1: NBI total, con ampliación del piedemonte --------------------
clases <- scale_fill_stepsn(colours = RAMPA, breaks = c(20, 25, 30, 40), limits = c(10, 50),
                            values = scales::rescale(c(15, 22.5, 27.5, 35, 45), from = c(10, 50)),
                            name = "Personas en NBI (%)",
                            guide = guide_coloursteps(barwidth = 14, barheight = 0.5, title.position = "top",
                                                      even.steps = TRUE, show.limits = TRUE))
peq <- mun[!mun$cod %in% GRANDES, ]; bb <- st_bbox(peq)
marco <- st_as_sfc(bb)
etiq <- function(d) paste0(gsub("(San Vicente|Cartagena|San José|Belén de|Puerto) ", "\\1\n", d$municipio), "\n", coma(d$nbi))
capa <- function(d, tam) {
  p <- pts[pts$cod %in% d, ]
  geom_sf_text(data = p, aes(label = etiq(p)), colour = claro(p$nbi, 30), size = tam, lineheight = 0.9)
}
a <- ggplot(mun) + geom_sf(aes(fill = nbi), colour = "white", linewidth = 0.35) +
  capa(GRANDES, 2.5) + geom_sf(data = marco, fill = NA, colour = TINTA, linewidth = 0.4) +
  clases + annotation_scale(location = "bl", style = "ticks", line_col = TINTA_SUAVE, text_col = TINTA_SUAVE) +
  annotation_north_arrow(location = "tr", style = north_arrow_minimal(text_size = 7),
                         height = unit(0.8, "cm"), width = unit(0.8, "cm")) +
  labs(subtitle = "Departamento (el recuadro marca la ampliación)") + tema_mapa()
b <- ggplot(mun) + geom_sf(aes(fill = nbi), colour = "white", linewidth = 0.35) +
  capa(peq$cod, 2.3) + clases + coord_sf(xlim = bb[c(1, 3)], ylim = bb[c(2, 4)]) +
  annotation_scale(location = "bl", style = "ticks", line_col = TINTA_SUAVE, text_col = TINTA_SUAVE) +
  labs(subtitle = "Piedemonte") + tema_mapa() +
  theme(panel.border = element_rect(fill = NA, colour = TINTA, linewidth = 0.4))
g1 <- (a | b) + plot_layout(guides = "collect") +
  plot_annotation(title = "Milán y Solano triplican el NBI de Florencia",
                  caption = FUENTE_NBI, theme = tema_base()) & theme(legend.position = "bottom")
guardar(g1, "fig01_nbi_total.png", 11, 6.6)

# --- Figura 2: cabecera frente a zona rural --------------------------------
d <- st_drop_geometry(mun) |> mutate(municipio = reorder(municipio, nbi_rural), brecha = nbi_rural - nbi_cab)
largo <- d |> select(municipio, Cabecera = nbi_cab, `Centros poblados y rural disperso` = nbi_rural) |>
  pivot_longer(-municipio, names_to = "zona", values_to = "v")
g2 <- ggplot(d, aes(y = municipio)) +
  geom_segment(aes(x = nbi_cab, xend = nbi_rural, yend = municipio), colour = "#c9c9c9", linewidth = 1.1) +
  geom_point(data = largo, aes(x = v, colour = zona), size = 3.4) +
  geom_text(aes(x = pmax(nbi_rural, nbi_cab), label = coma(nbi_rural)), hjust = -0.45, size = 3, colour = TINTA) +
  geom_text(aes(x = pmin(nbi_rural, nbi_cab), label = coma(nbi_cab)), hjust = 1.45, size = 3, colour = TINTA) +
  scale_colour_manual(values = c(AZUL, NARANJA), name = NULL) +
  scale_x_continuous(limits = c(0, 58), expand = c(0, 0)) +
  labs(title = "La pobreza por NBI es mayor en la zona rural de los 16 municipios",
       x = "Personas en NBI (%)", y = NULL, caption = "Fuente: DANE, NBI del CNPV 2018 (actualización 2021).") +
  tema_base() + theme(legend.position = "top", legend.justification = "left", panel.grid.major.y = element_blank())
stopifnot(all(d$brecha > 0))   # el título depende de esto
guardar(g2, "fig02_nbi_urbano_rural.png", 9, 6.2)

# --- Figura 3: los cinco componentes, con una escala común ------------------
comp <- c(vivienda = "Vivienda inadecuada", servicios = "Servicios inadecuados",
          hacinamiento = "Hacinamiento crítico", inasistencia = "Inasistencia escolar",
          dependencia = "Dependencia económica")
m <- mun |> select(cod, all_of(names(comp))) |>
  pivot_longer(all_of(names(comp)), names_to = "k", values_to = "v") |>
  mutate(k = factor(comp[k], comp))
g3 <- ggplot(m) + geom_sf(aes(fill = v), colour = "white", linewidth = 0.2) + facet_wrap(~k, nrow = 2) +
  scale_fill_gradientn(colours = RAMPA, limits = c(0, NA), name = "Personas (%)",
                       guide = guide_colourbar(barwidth = 11, barheight = 0.5, title.position = "top")) +
  labs(title = "Los servicios inadecuados se concentran en Milán y Solano",
       subtitle = "Los cinco componentes del NBI con una misma escala", caption = FUENTE_NBI) +
  tema_mapa() + theme(legend.position = "inside", legend.position.inside = c(0.84, 0.25),
                      legend.direction = "horizontal")
guardar(g3, "fig03_nbi_componentes.png", 10, 6)

res <- d |> select(cod, municipio, nbi, nbi_cab, nbi_rural, brecha, all_of(names(comp))) |> arrange(desc(nbi))
write_csv(res, file.path(DIR_RES, "nbi_brecha_componentes.csv"))
print(res |> mutate(across(where(is.numeric), \(x) round(x, 1))))
cat("razón Milán, Solano / Florencia:", round(res$nbi[1:2] / min(res$nbi), 2), "\n")
