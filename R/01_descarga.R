# Descarga los datos públicos. No repite lo que ya está en datos/.
source("R/00_config.R")

bajar <- function(url, destino) {
  if (file.exists(destino)) return(invisible(destino))
  dir.create(dirname(destino), showWarnings = FALSE, recursive = TRUE)
  tmp <- paste0(destino, ".parcial")
  download.file(url, tmp, mode = "wb", quiet = TRUE)
  file.rename(tmp, destino)
  cat("descargado:", destino, "\n")
}

# 1. Evaluaciones Agropecuarias Municipales (datos.gov.co)
socrata <- "https://www.datos.gov.co/resource/"
bajar(paste0(socrata, "2pnw-mmge.csv?c_d_dep=", DPTO, "&$limit=50000"),
      file.path(DIR_DATOS, "eva/eva_2007_2018_caqueta.csv"))
bajar(paste0(socrata, "uejq-wxrr.csv?c_digo_dane_departamento=", DPTO, "&$limit=50000"),
      file.path(DIR_DATOS, "eva/eva_2019_2025_caqueta.csv"))

# 2. Municipios: Marco Geoestadístico Nacional 2018 (DANE), capa 317.
#    Se usa FeatureServer: MapServer responde con la geometría vacía.
mgn <- paste0("https://geoportal.dane.gov.co/mparcgis/rest/services/MGN2018/",
              "Serv_CapasMGN_2018/FeatureServer/317/query?where=",
              URLencode(paste0("DPTO_CCDGO='", DPTO, "'"), reserved = TRUE),
              "&outFields=*&returnGeometry=true&outSR=4326&f=geojson")
bajar(mgn, file.path(DIR_DATOS, "mgn/municipios_caqueta.geojson"))

# 3. NBI del CNPV 2018, versión actualizada en 2021 (DANE)
bajar(paste0("https://www.dane.gov.co/files/censo2018/informacion-tecnica/",
             "CNPV-2018-NBI-DIVIPOLA-2021.xlsx"),
      file.path(DIR_DATOS, "nbi/CNPV-2018-NBI-DIVIPOLA-2021.xlsx"))

# 3b. Población municipal por área, 2018-2042 (DANE, proyecciones PPED)
bajar(paste0("https://www.dane.gov.co/files/censo2018/proyecciones-de-poblacion/",
             "Municipal/PPED-AreaMun-2018-2042_VP.xlsx"),
      file.path(DIR_DATOS, "poblacion/PPED-AreaMun-2018-2042_VP.xlsx"))

# 4. CHIRPS v2.0 mensual, recortado a Caquetá con un margen.
#    Se baja de la copia de IRI (Universidad de Columbia) en una sola petición,
#    porque el servidor original (data.chc.ucsb.edu) corta las conexiones.
nc <- file.path(DIR_DATOS, "chirps/chirps_v2_iri.nc")
bajar(paste0("https://iridl.ldeo.columbia.edu/SOURCES/.UCSB/.CHIRPS/.v2p0/.monthly/.global/",
             ".precipitation/X/-76.6/-71.0/RANGEEDGES/Y/-1.0/3.25/RANGEEDGES/T/",
             "(Jan%20", min(ANIOS_CLIMA), ")/(Dec%20", max(ANIOS_CLIMA), ")/RANGEEDGES/data.nc"), nc)
r <- rast(nc)
stopifnot(nlyr(r) == 12 * length(ANIOS_CLIMA),
          any(grepl("NETCDF_DIM_T_VALUES=\\{564.5,", describe(nc))))  # 564,5 meses desde 1960 = enero de 2007
# Dos correcciones, contrastadas con la copia de NOAA CoastWatch:
#   - terra interpreta mal el calendario de 360 días: se asignan los meses.
#   - IRI trae las longitudes corridas media celda: los centros de CHIRPS
#     terminan en ,x25 o ,x75 (p. ej. -76,575).
r <- shift(r, dx = 0.025)
time(r) <- NULL
names(r) <- sprintf("%d-%02d", rep(ANIOS_CLIMA, each = 12), 1:12)
crs(r) <- "EPSG:4326"
stopifnot(abs((xFromCol(r, 1) * 1000) %% 50 - 25) < 0.1, !anyNA(values(r)))
writeRaster(r, file.path(DIR_DATOS, "chirps/chirps_v2_mensual.tif"), overwrite = TRUE)
cat("CHIRPS:", nlyr(r), "meses\n")
