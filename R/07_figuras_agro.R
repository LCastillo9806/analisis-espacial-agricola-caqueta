# Figuras de la serie histórica de cultivos y del índice de Moran.
source("R/00_config.R"); source("R/tema_figuras.R")
bonito <- c(PLATANO = "Plátano", MAIZ = "Maíz", YUCA = "Yuca", `CAÑA` = "Caña", CACAO = "Cacao",
            CAFE = "Café", ARROZ = "Arroz", CAUCHO = "Caucho", `PIÑA` = "Piña")
dep <- read_csv(file.path(DIR_RES, "serie_departamental.csv"), show_col_types = FALSE) |>
  filter(cultivo %in% names(bonito)) |> group_by(serie, cultivo, anio) |>
  summarise(ha = sum(cosechada) / 1000, parcial = any(semestre_faltante), .groups = "drop") |>
  mutate(cultivo = factor(bonito[cultivo], bonito))
g5 <- ggplot(dep, aes(anio, ha, group = serie)) +
  geom_vline(xintercept = 2018.5, linetype = "22", colour = "#9a9a9a", linewidth = 0.4) +
  geom_line(colour = AZUL, linewidth = 0.8) +
  geom_point(data = filter(dep, parcial), shape = 21, fill = "white", colour = AZUL, size = 2, stroke = 0.9) +
  facet_wrap(~cultivo, scales = "free_y", ncol = 3) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1)),
                     labels = \(x) format(x, decimal.mark = ",", drop0trailing = TRUE, trim = TRUE)) +
  scale_x_continuous(breaks = c(2007, 2013, 2019, 2025)) +
  labs(title = "El cacao se multiplicó desde 2007 y el maíz retrocede desde 2019", x = NULL, y = "Área cosechada (miles de ha)",
       subtitle = "Cada panel tiene su propia escala vertical",
       caption = paste("Línea punteada: cambio de serie de las EVA. Círculo vacío: 2018 solo trae el primer semestre.",
                       "Caucho: sin registros desde 2019. Fuente: EVA, datos.gov.co (2007-2025).", sep = "\n")) +
  tema_base() + theme(panel.spacing.x = unit(1.2, "lines"))
guardar(g5, "fig05_series_cultivos.png", 10, 7)

m <- read_csv(file.path(DIR_RES, "moran_global.csv"), show_col_types = FALSE)
et <- c(nbi = "NBI total", nbi_rural = "NBI rural", miseria = "Miseria")
partes <- strsplit(m$variable, " ")
m$nombre <- sapply(partes, \(p) if (length(p) == 1) et[[p]] else bonito[[p[2]]])
m$bloque <- factor(sapply(partes, \(p) c(densidad = "Densidad de cultivo", rendimiento = "Rendimiento")[p[1]]),
                   c("Densidad de cultivo", "Rendimiento", "Social"))
m$bloque[is.na(m$bloque)] <- "Social"
m <- m |> mutate(vecindad = factor(vecindad, c("reina", "k4"), c("Contigüidad reina", "4 vecinos más cercanos")),
                 sig = p_bh < 0.05)
orden <- m |> group_by(bloque, nombre) |> summarise(o = mean(I), .groups = "drop") |> arrange(o)
m$nombre <- factor(m$nombre, unique(orden$nombre))
g6 <- ggplot(m, aes(I, nombre)) +
  geom_vline(xintercept = -1 / 15, linetype = "22", colour = "#9a9a9a", linewidth = 0.4) +
  geom_point(aes(fill = sig), shape = 21, colour = AZUL, size = 3, stroke = 0.9) +
  geom_text(data = filter(m, sig), aes(label = paste0("p = ", format(round(p_bh, 4), decimal.mark = ","))),
            hjust = 1.25, size = 3, colour = TINTA) +
  facet_grid(bloque ~ vecindad, scales = "free_y", space = "free_y", switch = "y") +
  scale_fill_manual(values = c(`FALSE` = "white", `TRUE` = AZUL), name = NULL,
                    labels = c(`FALSE` = "No significativo", `TRUE` = "Significativo (p ajustado < 0,05)")) +
  scale_x_continuous(labels = \(x) format(x, decimal.mark = ",", trim = TRUE), expand = expansion(mult = 0.08)) +
  labs(title = "Solo el café muestra agrupamiento, y depende de la vecindad elegida",
       x = "Índice de Moran", y = NULL,
       caption = paste("Línea punteada: valor esperado sin agrupamiento. 9.999 permutaciones, corrección de Benjamini-Hochberg.",
                       "n = 16 municipios (14 en rendimiento de maíz, 15 en plátano). Fuentes: EVA 2019-2025; DANE, CNPV 2018.", sep = "\n")) +
  tema_base() + theme(legend.position = "top", legend.justification = "left", strip.placement = "outside",
                      panel.spacing.y = unit(0.9, "lines"))
stopifnot(sum(m$sig) == 1)   # el título depende de esto
guardar(g6, "fig06_moran.png", 10, 6.6)
