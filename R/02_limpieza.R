# Une las dos series de las EVA, el NBI 2018 y los municipios.
#
# Las series 2007-2018 y 2019-2025 NO miden la producción igual:
#   - Caña: panela hasta 2018, caña en verde desde 2019 (~6 frente a ~50 t/ha).
#   - Café: verde equivalente hasta 2018, pergamino seco desde 2019.
#   - Maíz: desde 2019 incluye registros en fresco, separados del grano seco.
#   - Caucho: sin registros desde 2019.
#   - 2018 solo trae el primer semestre de los cultivos transitorios.
# Por eso la comparación entre periodos se hace con área cosechada, y las
# toneladas solo se comparan dentro de una misma serie y estado del producto.
source("R/00_config.R")
library(readxl)

norm <- function(x) trimws(chartr("ÁÉÍÓÚÜ", "AEIOUU", toupper(x)))

v <- read_csv(file.path(DIR_DATOS, "eva/eva_2007_2018_caqueta.csv"), show_col_types = FALSE) |>
  transmute(serie = "2007-2018", cod = as.character(c_d_mun), cultivo = norm(cultivo),
            grupo = norm(grupo_de_cultivo), ciclo = norm(ciclo_de_cultivo),
            estado = norm(estado_fisico_produccion), anio = a_o, periodo,
            sembrada = rea_sembrada_ha, cosechada = rea_cosechada_ha,
            produccion = producci_n_t, rend_reportado = rendimiento_t_ha)
n <- read_csv(file.path(DIR_DATOS, "eva/eva_2019_2025_caqueta.csv"), show_col_types = FALSE) |>
  transmute(serie = "2019-2025", cod = as.character(c_digo_dane_municipio), cultivo = norm(cultivo),
            grupo = norm(grupo_cultivo), ciclo = norm(ciclo_del_cultivo),
            estado = norm(estado_f_sico_del_cultivo), anio = a_o, periodo,
            sembrada = rea_sembrada, cosechada = rea_cosechada,
            produccion = producci_n, rend_reportado = rendimiento)

eva <- bind_rows(v, n) |>
  filter(anio >= 2007) |>   # 2006 solo tiene el segundo semestre
  mutate(cultivo = if_else(cultivo %in% c("CAÑA PANELERA", "CAÑA MIEL"), "CAÑA", cultivo),
         rend = if_else(cosechada > 0, produccion / cosechada, NA_real_),
         rend_incoherente = !is.na(rend) & !is.na(rend_reportado) &
           abs(rend - rend_reportado) > 0.05 * pmax(rend_reportado, 0.1),
         cosecha_mayor_siembra = cosechada > sembrada,
         semestre_faltante = anio == 2018 & ciclo == "TRANSITORIO")

# Los transitorios suman sus dos semestres; el rendimiento queda ponderado por área.
anual <- eva |>
  group_by(serie, cod, anio, cultivo, estado, semestre_faltante) |>
  summarise(across(c(sembrada, cosechada, produccion), sum), .groups = "drop") |>
  mutate(rend = if_else(cosechada > 0, produccion / cosechada, NA_real_))

# NBI: hoja municipal; bloques total / cabecera / centros poblados y rural disperso
comp <- c("nbi", "miseria", "vivienda", "servicios", "hacinamiento", "inasistencia", "dependencia")
crudo <- suppressMessages(read_excel(
  file.path(DIR_DATOS, "nbi/CNPV-2018-NBI-DIVIPOLA-2021.xlsx"),
  sheet = "Municipios", col_names = FALSE, col_types = "text"))
stopifnot(ncol(crudo) == 25, crudo[[5]][6] == "Total", crudo[[12]][6] == "Cabeceras")
names(crudo) <- c("dpto", "ndpto", "mpio", "nombre", comp, paste0(comp, "_cab"), paste0(comp, "_rural"))
nbi <- crudo |> filter(dpto == DPTO) |>
  mutate(cod = paste0(dpto, mpio), across(nbi:dependencia_rural, as.numeric)) |>
  select(cod, nbi:dependencia_rural)

mun <- st_read(file.path(DIR_DATOS, "mgn/municipios_caqueta.geojson"), quiet = TRUE) |>
  transmute(cod = MPIO_CCNCTNDO, municipio = trimws(MPIO_CNMBRE)) |>
  st_make_valid() |> st_transform(CRS_PLANO) |>
  mutate(area_km2 = as.numeric(st_area(geometry)) / 1e6) |>
  left_join(nbi, by = "cod")

stopifnot(nrow(mun) == 16, !anyNA(mun$nbi), all(eva$cod %in% mun$cod),
          n_distinct(eva$cod) == 16, all(st_is_valid(mun)))

write_csv(eva, file.path(DIR_RES, "eva_unida.csv"))
write_csv(anual, file.path(DIR_RES, "eva_anual_municipio.csv"))
write_csv(st_drop_geometry(mun), file.path(DIR_RES, "municipios_nbi.csv"))
st_write(mun, file.path(DIR_RES, "municipios.gpkg"), delete_dsn = TRUE, quiet = TRUE)

control <- eva |> group_by(serie) |>
  summarise(registros = n(), anios = n_distinct(anio), cultivos = n_distinct(cultivo),
            rend_incoherente = sum(rend_incoherente),
            cosecha_mayor_siembra = sum(cosecha_mayor_siembra),
            sin_cosecha = sum(cosechada == 0))
write_csv(control, file.path(DIR_RES, "control_calidad_eva.csv"))
print(control)
print(st_drop_geometry(mun) |> select(cod, municipio, area_km2, nbi, miseria, nbi_rural) |> arrange(desc(nbi)))
