# Compara métodos de interpolación prediciendo celdas que no se usaron.
# CHIRPS ya es una superficie completa: se toman n celdas al azar como si fueran
# estaciones, se interpola el resto y se mide el error en las celdas ocultas.
source("R/00_config.R")
suppressPackageStartupMessages({ library(gstat); library(parallel) })
r <- rast(file.path(DIR_DATOS, "chirps/chirps_v2_mensual.tif"))
mun <- st_read(file.path(DIR_RES, "municipios.gpkg"), quiet = TRUE)
capas <- c(r[["2020-03"]], sum(r) / length(ANIOS_CLIMA))
names(capas) <- c("marzo_2020", "media_anual")
cel <- st_as_sf(as.data.frame(capas, xy = TRUE), coords = c("x", "y"), crs = 4326)
cel <- st_transform(cel, CRS_PLANO)
cel <- cel[lengths(st_intersects(cel, st_union(mun))) > 0, ]
cat("celdas:", nrow(cel), "\n")

# IDW con los 12 vecinos más cercanos, por matrices (equivale a gstat::idw).
idw_mat <- function(D, v, p, k = 12) {
  apply(D, 1, \(d) { o <- order(d)[1:k]; o <- o[is.finite(d[o])]
    if (d[o[1]] == 0) v[o[1]] else sum(v[o] / d[o]^p) / sum(1 / d[o]^p) })
}
interpolar <- function(ent, pru) {
  # Exponente del IDW elegido solo con los puntos de entrenamiento
  ps <- c(1, 1.5, 2, 2.5, 3, 4)
  ce <- st_coordinates(ent); cp <- st_coordinates(pru)
  dist2 <- function(a, b) sqrt(outer(a[, 1], b[, 1], "-")^2 + outer(a[, 2], b[, 2], "-")^2)
  De <- dist2(ce, ce); diag(De) <- Inf; Dp <- dist2(cp, ce)
  ecm <- sapply(ps, \(p) mean((idw_mat(De, ent$v, p) - ent$v)^2))
  p <- ps[which.min(ecm)]
  vg <- variogram(v ~ 1, ent); s2 <- var(ent$v); d <- max(vg$dist)
  aj <- lapply(c("Sph", "Exp"), \(m) tryCatch(suppressWarnings(
    fit.variogram(vg, vgm(0.9 * s2, m, d / 2, 0.05 * s2))), error = \(e) NULL))
  ok <- sapply(aj, \(a) !is.null(a) && !isTRUE(attr(a, "singular")) && all(a$psill >= 0) && all(a$range >= 0))
  kr <- if (any(ok)) {
    aj <- aj[ok]; m <- aj[[which.min(sapply(aj, attr, "SSErr"))]]
    krige(v ~ 1, ent, pru, model = m, nmax = 24, debug.level = 0)$var1.pred
  } else rep(NA_real_, nrow(pru))
  list(`Media (referencia)` = rep(mean(ent$v), nrow(pru)),
       Thiessen = ent$v[max.col(-Dp, ties.method = "first")],
       IDW = idw_mat(Dp, ent$v, p),
       `Kriging ordinario` = kr)
}
# Control: la versión por matrices debe dar lo mismo que gstat
local({ set.seed(1); x <- cel; x$v <- x$marzo_2020; s <- sample(nrow(x), 60); a <- x[s, ]; b <- x[-s, ][1:200, ]
  D <- sqrt(outer(st_coordinates(b)[, 1], st_coordinates(a)[, 1], "-")^2 +
            outer(st_coordinates(b)[, 2], st_coordinates(a)[, 2], "-")^2)
  g <- idw(v ~ 1, a, b, idp = 2, nmax = 12, debug.level = 0)$var1.pred
  stopifnot(max(abs(g - idw_mat(D, a$v, 2))) < 1e-6) })
REP <- 30
casos <- expand.grid(rep = 1:REP, n = c(30, 60, 120), variable = names(capas), stringsAsFactors = FALSE)
uno <- function(i) {
  k <- casos[i, ]; set.seed(2026 + k$rep * 1000 + k$n)   # mismos puntos en ambas variables
  x <- cel; x$v <- x[[k$variable]]; s <- sample(nrow(x), k$n)
  pr <- interpolar(x[s, "v"], x[-s, "v"]); obs <- x$v[-s]
  do.call(rbind, lapply(names(pr), \(m) data.frame(k, metodo = m,
    recm = sqrt(mean((pr[[m]] - obs)^2)), sesgo = mean(pr[[m]] - obs))))
}
cl <- makeCluster(min(4, max(1, detectCores() - 2)))
invisible(clusterEvalQ(cl, suppressPackageStartupMessages({ library(sf); library(gstat) })))
clusterExport(cl, c("casos", "cel", "interpolar", "idw_mat"), envir = environment())
res <- do.call(rbind, parLapplyLB(cl, seq_len(nrow(casos)), uno)); stopCluster(cl)
cat("kriging sin ajuste válido:", sum(is.na(res$recm)), "de", nrow(casos), "\n")
write_csv(res, file.path(DIR_RES, "interpolacion_repeticiones.csv"))
rs <- res |> group_by(variable, n, metodo) |>
  summarise(validas = sum(!is.na(recm)), recm_medio = mean(recm, na.rm = TRUE), recm_de = sd(recm, na.rm = TRUE),
            sesgo = mean(sesgo, na.rm = TRUE), .groups = "drop")
write_csv(rs, file.path(DIR_RES, "interpolacion_resumen.csv"))
# Comparación pareada: mismas muestras para los dos métodos
par <- res |> select(rep, n, variable, metodo, recm) |> pivot_wider(names_from = metodo, values_from = recm) |>
  filter(!is.na(`Kriging ordinario`)) |> group_by(variable, n) |>
  summarise(pares = n(), dif = mean(IDW - `Kriging ordinario`), gana_kriging = sum(`Kriging ordinario` < IDW),
            p_wilcoxon = wilcox.test(IDW, `Kriging ordinario`, paired = TRUE)$p.value, .groups = "drop")
write_csv(par, file.path(DIR_RES, "interpolacion_pareada.csv"))
print(as.data.frame(rs)); print(as.data.frame(par))

# Un ejemplo para el mapa: marzo de 2020, 60 puntos
set.seed(2026); x <- cel; x$v <- x$marzo_2020; s <- sample(nrow(x), 60)
pr <- interpolar(x[s, "v"], x[, "v"])
saveRDS(list(celdas = cbind(x[, "v"], as.data.frame(pr, check.names = FALSE)), puntos = x[s, "v"]),
        file.path(DIR_RES, "interpolacion_ejemplo.rds"))
