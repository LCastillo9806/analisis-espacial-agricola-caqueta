# Ejecuta el análisis completo, cada paso en su propio proceso de R.
# Antes: Rscript R/01_descarga.R
rscript <- file.path(R.home("bin"), "Rscript")
for (s in c("02_limpieza", "03_series", "04_moran", "05_mapas_nbi",
            "06_mapas_poblacion", "07_figuras_agro", "08_interpolacion",
            "09_clima_produccion", "10_figuras_clima")) {
  cat("\n==", s, "\n")
  if (system2(rscript, file.path("R", paste0(s, ".R"))) != 0) stop("Falló ", s, ".R")
}
