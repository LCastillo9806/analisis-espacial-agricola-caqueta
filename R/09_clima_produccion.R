# Lluvia municipal, su relación con los rendimientos y con las condiciones sociales.
source("R/00_config.R")
r <- rast(file.path(DIR_DATOS, "chirps/chirps_v2_mensual.tif"))
mun <- st_read(file.path(DIR_RES, "municipios.gpkg"), quiet = TRUE)
z <- terra::extract(r, vect(st_transform(mun, 4326)), fun = mean, exact = TRUE, ID = FALSE)
ll <- cbind(cod = mun$cod, z) |> pivot_longer(-cod, names_to = "mes", values_to = "mm") |>
  separate(mes, c("anio", "mes"), sep = "-", convert = TRUE)
an <- ll |> group_by(cod, anio) |> summarise(mm = sum(mm), .groups = "drop") |>
  group_by(cod) |> mutate(media = mean(mm)) |> ungroup()
write_csv(ll, file.path(DIR_RES, "lluvia_mensual_municipio.csv"))
write_csv(an, file.path(DIR_RES, "lluvia_anual_municipio.csv"))

# Panel: log(rendimiento) ~ lluvia anual + municipio x serie + año.
# Los efectos fijos quitan lo propio de cada municipio, el cambio de serie de 2019
# y lo común a todo el departamento en un año. Errores agrupados por municipio.
eva <- read_csv(file.path(DIR_RES, "eva_anual_municipio.csv"), show_col_types = FALSE,
                col_types = cols(cod = col_character())) |>
  filter(!semestre_faltante, is.finite(rend), rend > 0) |>
  filter(cultivo %in% c("PLATANO", "YUCA", "CAÑA", "CACAO", "ARROZ") | (cultivo == "MAIZ" & estado == "GRANO SECO"),
         !(cultivo == "CAÑA" & estado == "MELAZA")) |>
  inner_join(an, by = c("cod", "anio")) |> mutate(x = mm / 100, y = log(rend), g = paste(cod, serie), a = factor(anio))
panel <- function(d) {
  d <- d |> group_by(g) |> filter(n() >= 3) |> ungroup()
  ex <- resid(lm(x ~ g + a, d)); ey <- resid(lm(y ~ g + a, d))
  b <- sum(ex * ey) / sum(ex^2); u <- ey - b * ex
  G <- n_distinct(d$cod); s <- tapply(ex * u, d$cod, sum)
  ee <- sqrt(G / (G - 1) * sum(s^2)) / sum(ex^2); t <- qt(0.975, G - 1)
  tibble(n = nrow(d), municipios = G, efecto_pct = 100 * (exp(b) - 1), ic_inf = 100 * (exp(b - t * ee) - 1),
         ic_sup = 100 * (exp(b + t * ee) - 1), p = 2 * pt(-abs(b / ee), G - 1), de_lluvia_mm = 100 * sd(ex))
}
ef <- eva |> group_by(cultivo) |> group_modify(\(d, k) panel(d)) |> ungroup() |> mutate(p_bh = p.adjust(p, "BH"))
write_csv(ef, file.path(DIR_RES, "efecto_lluvia_rendimiento.csv")); print(as.data.frame(ef))

# Asociaciones entre municipios (n = 16, Spearman): descriptivas, no causales.
rec <- read_csv(file.path(DIR_RES, "eva_anual_municipio.csv"), show_col_types = FALSE,
                col_types = cols(cod = col_character())) |> filter(anio >= 2019) |>
  group_by(cod) |> summarise(ha = sum(cosechada) / 7)
d <- st_drop_geometry(mun) |> left_join(rec, by = "cod") |> left_join(distinct(an, cod, lluvia = media), by = "cod") |>
  mutate(densidad = ha / area_km2)
pares <- list(c("nbi", "lluvia"), c("nbi_rural", "lluvia"), c("nbi", "densidad"), c("nbi_rural", "densidad"), c("densidad", "lluvia"))
co <- bind_rows(lapply(pares, \(p) { k <- cor.test(d[[p[1]]], d[[p[2]]], method = "spearman", exact = TRUE)
  tibble(a = p[1], b = p[2], rho = unname(k$estimate), p = k$p.value) })) |> mutate(p_bh = p.adjust(p, "BH"))
write_csv(co, file.path(DIR_RES, "asociaciones_municipales.csv")); print(as.data.frame(co))
print(as.data.frame(d |> select(municipio, lluvia, densidad) |> arrange(desc(lluvia))))
print(ll |> group_by(mes) |> summarise(mm = mean(mm)) |> pull(mm) |> round())
print(an |> group_by(anio) |> summarise(mm = round(mean(mm))) |> as.data.frame())
