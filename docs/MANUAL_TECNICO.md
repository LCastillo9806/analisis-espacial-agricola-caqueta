# Manual técnico

Cómo reproducir el análisis espacial agrícola de Caquetá y qué hace cada script.

## 1. Requisitos

R 4.5 o posterior y conexión a internet para la primera ejecución. Versiones con las que se generaron los resultados (R 4.5.3):

| Paquete | Versión | Uso |
|---|---|---|
| sf | 1.1.4 | Datos vectoriales |
| terra | 1.9.67 | Rásteres de lluvia |
| gstat | 2.1.7 | Variogramas y kriging |
| spdep | 1.4.3 | Vecindades e índice de Moran |
| dplyr, tidyr, readr, readxl | 1.2.1, 1.3.2, 2.2.0, 1.6.0 | Lectura y limpieza |
| ggplot2, patchwork, ggspatial, scales | 4.0.5, 1.3.2, 1.1.11, 1.4.0 | Figuras |

```r
install.packages(c("sf", "terra", "spdep", "gstat", "dplyr", "tidyr", "readr", "readxl",
                   "ggplot2", "patchwork", "ggspatial", "scales"))
```

## 2. Ejecución

Desde la raíz del repositorio:

```
Rscript R/01_descarga.R
Rscript R/ejecutar_todo.R
```

La descarga va aparte porque depende de servidores externos. No repite archivos que ya existen; si se corta, basta con ejecutarla de nuevo. El archivo de lluvia (unos 9 MB) puede tardar un par de minutos.

## 3. Scripts

| Script | Entrada | Salida |
|---|---|---|
| `00_config.R` | | Rutas, código del departamento y proyección |
| `tema_figuras.R` | | Paleta, tema y posición de etiquetas |
| `01_descarga.R` | Servicios web | `datos/` |
| `02_limpieza.R` | EVA, NBI y municipios | `eva_unida.csv`, `eva_anual_municipio.csv`, `municipios_nbi.csv`, `municipios.gpkg`, `control_calidad_eva.csv` |
| `03_series.R` | `eva_anual_municipio.csv` | `serie_departamental.csv`, `cambio_area_cultivos.csv`, `cambio_area_municipio.csv` |
| `04_moran.R` | EVA anual y municipios | `moran_global.csv`, `moran_variables.csv` |
| `05_mapas_nbi.R` | Municipios | Figuras 01 a 03, `nbi_brecha_componentes.csv` |
| `06_mapas_poblacion.R` | Municipios y población | Figura 04, `personas_nbi.csv` |
| `07_figuras_agro.R` | Series y Moran | Figuras 05 y 06 |
| `08_interpolacion.R` | Lluvia | `interpolacion_*.csv` y un ejemplo en `.rds` |
| `09_clima_produccion.R` | Lluvia, EVA y NBI | `lluvia_*.csv`, `efecto_lluvia_rendimiento.csv`, `asociaciones_municipales.csv` |
| `10_figuras_clima.R` | Resultados de 08 y 09 | Figuras 07 a 09 |

La numeración es la de los archivos en `figuras/`; el informe las numera por orden de aparición.

## 4. Decisiones de procesamiento

**Unión de las EVA.** Las dos series tienen columnas y nombres distintos. Se homologan sin tildes y en mayúsculas. `CAÑA PANELERA` y `CAÑA MIEL` se agrupan como `CAÑA`, pero se conserva el estado del producto, y las toneladas nunca se suman entre estados distintos. Se excluye 2006, que solo trae el segundo semestre.

**Rendimiento.** Se recalcula como producción entre área cosechada. En los transitorios se suman antes los dos semestres, de modo que queda ponderado por área.

**Marcas de calidad en `eva_unida.csv`.**

| Columna | Significado |
|---|---|
| `rend_incoherente` | El rendimiento reportado difiere más de 5 % del calculado |
| `cosecha_mayor_siembra` | Área cosechada mayor que la sembrada |
| `semestre_faltante` | Transitorios de 2018, sin segundo semestre |

**Proyección.** Los municipios llegan en coordenadas geográficas y se transforman a MAGNA-SIRGAS / Origen-Nacional (EPSG:9377) para medir áreas y distancias.

**Interpolación.** El IDW usa los 12 vecinos más cercanos y elige el exponente (de 1 a 4) por validación cruzada interna. Está programado con matrices por velocidad, y el script comprueba que coincida con `gstat::idw`. El kriging elige entre variograma esférico y exponencial y usa 24 vecinos. El cálculo se reparte en hasta cuatro procesos.

**Semilla.** Las permutaciones de Moran, el mapa de puntos y las muestras de la interpolación parten de la semilla 2026.

## 5. Problemas conocidos de las fuentes

- **Municipios del DANE.** `MapServer` devuelve los registros con la geometría vacía; hay que consultar `FeatureServer`. El script comprueba que lleguen 16 polígonos no vacíos.
- **Población.** La capa municipal del MGN integrado 2018 rechaza las consultas. Se usan las proyecciones PPED.
- **CHIRPS.** El servidor original (`data.chc.ucsb.edu`) cortó las conexiones durante el desarrollo. Se usa la copia de IRI, con dos correcciones: los meses se asignan a mano, porque `terra` interpreta mal su calendario de 360 días, y las longitudes se corren 0,025°, porque llegan desplazadas media celda.
- **Validación de esa copia.** Frente a la de NOAA CoastWatch, enero de 2007, julio de 2015 y diciembre de 2024 coinciden exactamente. Marzo de 2020 difiere en el extremo sur de Solano: 267,4 mm frente a 271,4 en la media de ese municipio, e igual en los otros 15.

## 6. Controles automáticos

Los scripts se detienen si no hay 16 municipios, si falta algún NBI, si un código municipal no coincide o si una geometría es inválida. También se detienen si los datos dejan de respaldar el título de las figuras 02 (la zona rural supera a la cabecera en todos los municipios), 06 (una sola prueba significativa), 07 (máximo en mayo), 08 (el kriging tiene el menor error) o 09 (ningún efecto significativo).
