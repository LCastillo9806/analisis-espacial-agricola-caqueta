# Estilo común de las figuras: paleta, tema y función de guardado.
suppressPackageStartupMessages({ library(ggplot2); library(patchwork); library(ggspatial) })
AZUL <- "#257de0"; NARANJA <- "#f47230"
TINTA <- "#191919"; TINTA_SUAVE <- "#666666"; REJILLA <- "#e8e8e8"
RAMPA <- c("#cce3fd", "#9dc8f7", "#6aabf1", "#2370cd", "#0e3d7e")  # secuencial, un tono

tema_base <- function(base = 11) theme_minimal(base_size = base) + theme(
  text = element_text(colour = TINTA),
  plot.title = element_text(face = "bold", size = rel(1.15), margin = margin(b = 4)),
  plot.subtitle = element_text(size = rel(0.92), colour = TINTA_SUAVE, margin = margin(b = 8)),
  plot.caption = element_text(size = rel(0.75), colour = TINTA_SUAVE, hjust = 0, margin = margin(t = 8)),
  axis.title = element_text(size = rel(0.9), colour = TINTA_SUAVE),
  axis.text = element_text(size = rel(0.85), colour = TINTA_SUAVE),
  panel.grid.minor = element_blank(),
  panel.grid.major = element_line(colour = REJILLA, linewidth = 0.3),
  legend.title = element_text(size = rel(0.85), colour = TINTA_SUAVE),
  strip.text = element_text(face = "bold", size = rel(0.9)),
  plot.title.position = "plot", plot.caption.position = "plot")
tema_mapa <- function(base = 11) tema_base(base) + theme(
  axis.title = element_blank(), axis.text = element_blank(), panel.grid.major = element_blank())
guardar <- function(g, nombre, ancho = 9, alto = 5.4) {
  ggsave(file.path(DIR_FIG, nombre), g, width = ancho, height = alto, dpi = 300, bg = "white")
  cat("figura:", nombre, "\n")
}
FUENTE_NBI <- paste("Fuente: DANE, NBI del CNPV 2018 (actualización 2021) y Marco Geoestadístico Nacional 2018.",
                    "Proyección: MAGNA-SIRGAS / Origen-Nacional (EPSG:9377).", sep = "\n")

# Centro del mayor círculo inscrito: a diferencia del centroide, siempre cae
# dentro del polígono y en su zona más holgada.
centro_interior <- function(x) {
  p <- lapply(st_geometry(x), \(g) {
    q <- st_cast(st_sfc(g, crs = st_crs(x)), "POLYGON"); q <- q[which.max(st_area(q))]
    st_centroid(st_inscribed_circle(q, dTolerance = 200))[1]
  })
  st_geometry(x) <- do.call(c, p)
  x
}
