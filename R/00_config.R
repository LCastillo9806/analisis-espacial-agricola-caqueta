# Configuración común: rutas relativas a la raíz del proyecto y parámetros.
suppressPackageStartupMessages({
  library(sf); library(terra); library(dplyr); library(tidyr); library(readr)
})
if (!file.exists("R/00_config.R"))
  stop("Ejecute los scripts desde la raíz del repositorio.")

DIR_DATOS <- "datos"; DIR_RES <- "resultados"; DIR_FIG <- "figuras"
for (d in c(DIR_DATOS, DIR_RES, DIR_FIG)) dir.create(d, showWarnings = FALSE)

DPTO <- "18"                 # código DANE de Caquetá
CRS_PLANO <- 9377            # MAGNA-SIRGAS / Origen-Nacional
ANIOS_CLIMA <- 2007:2025     # mismo periodo de las EVA
options(timeout = 600)
