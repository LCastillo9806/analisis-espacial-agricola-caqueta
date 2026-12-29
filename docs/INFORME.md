# Agricultura y condiciones de vida en Caquetá: análisis espacial municipal, 2007-2025

**Luis Alberto Castillo Sanabria**

## Resumen

Este trabajo reúne 19 años de Evaluaciones Agropecuarias Municipales (EVA), el índice de Necesidades Básicas Insatisfechas (NBI) de 2018, la lluvia estimada por satélite y la cartografía oficial de los 16 municipios de Caquetá.

- **El área cosechada de cacao se multiplicó por once** entre 2007-2009 y 2023-2025, de 350 a 3.916 ha. La de maíz cayó 38 %.
- **Las toneladas de las EVA no se pueden comparar antes y después de 2019.** La caña pasó de reportarse como panela a reportarse en verde, y eso infla la producción total en los datos.
- **Milán (47,1 %) y Solano (44,7 %) triplican el NBI de Florencia (14,5 %)**, y en los 16 municipios la zona rural está peor que la cabecera.
- **El kriging ordinario interpola la lluvia mejor que el IDW y los polígonos de Thiessen**, con entre 11 % y 25 % menos error que el IDW.
- **No se detecta un efecto de la lluvia anual sobre los rendimientos** en seis cultivos.
- **Hay poca evidencia de agrupamiento espacial.** Solo la densidad de café resulta significativa, y con una de las dos definiciones de vecindad probadas.

## 1. Origen y preguntas

El informe rehace cuatro trabajos publicados en RPubs en 2020 (671249, 672527, 685725 y 702090). Aquellos describían los datos por separado; este los une para responder cuatro preguntas:

1. ¿Qué cultivos han ganado y perdido área en Caquetá desde 2007, y dónde?
2. ¿Los municipios vecinos se parecen en su agricultura y en sus condiciones de vida?
3. ¿Dónde se concentran las necesidades básicas insatisfechas?
4. ¿Qué método interpola mejor la lluvia, y se relaciona esta con los rendimientos?

## 2. Datos y métodos

| Fuente | Contenido | Periodo |
|---|---|---|
| EVA, datos.gov.co (`2pnw-mmge` y `uejq-wxrr`) | Área, producción y rendimiento por cultivo y municipio | 2007-2025 |
| DANE, CNPV 2018 | NBI municipal, versión actualizada en 2021 | 2018 |
| DANE, proyecciones PPED | Población municipal | 2018 |
| CHIRPS v2.0, copia de IRI | Lluvia mensual en celdas de 0,05° (unos 5,5 km) | 2007-2025 |
| DANE, Marco Geoestadístico Nacional | Límites municipales | 2018 |

**Cambio de área.** Se comparan las medias de 2007-2009 y 2023-2025, para no depender de un solo año. Los años sin registro de un cultivo cuentan como cero.

**Autocorrelación espacial.** Se calculó el índice de Moran con 9.999 permutaciones (prueba unilateral de agrupamiento), dos definiciones de vecindad (contigüidad reina y cuatro vecinos más cercanos) y corrección de Benjamini-Hochberg. Se usan las EVA de 2019-2025; la densidad de cultivo es el área cosechada por cada 100 km², en escala logarítmica.

**Personas en NBI.** Se estiman multiplicando la población de 2018 por el porcentaje de NBI. Es una aproximación, redondeada a centenas.

**Interpolación.** CHIRPS ya es una superficie completa, y eso permite medir el error. Se toman 30, 60 o 120 celdas al azar como si fueran estaciones, se interpola el resto y se compara con el valor conocido. Se repite 30 veces por caso, con las mismas muestras para todos los métodos. El exponente del IDW y el variograma se ajustan solo con los puntos de muestra.

**Lluvia y rendimiento.** Para cada cultivo se ajusta el logaritmo del rendimiento anual contra la lluvia del año, con efectos fijos de municipio y serie, y de año. Así se descuenta lo propio de cada municipio, el cambio de serie de 2019 y lo común a todo el departamento. Los errores se agrupan por municipio.

### 2.1. Por qué no se comparan toneladas entre series

La producción total pasa de 239.829 t en 2018 a 414.193 t en 2019, mientras el área cosechada baja de 54.100 a 49.740 ha. No es un auge agrícola:

| Qué cambia | 2007-2018 | 2019-2025 |
|---|---|---|
| Caña | Panela, unas 5-6 t/ha | Caña en verde, unas 44-56 t/ha |
| Café | Café verde equivalente | Pergamino seco |
| Maíz | Solo grano seco | Grano seco y maíz en fresco, por separado |
| Caucho | Con registros | Sin registros |

Además, 2018 solo trae el primer semestre de los cultivos transitorios. Por todo esto, **la comparación entre periodos se hace con área cosechada**.

## 3. Cambios en la agricultura

![Series de área cosechada](../figuras/fig05_series_cultivos.png)

*Figura 1. Área cosechada de los nueve cultivos principales.*

| Cultivo | 2007-2009 (ha) | 2023-2025 (ha) | Cambio |
|---|---|---|---|
| Plátano | 12.773 | 14.959 | +17 % |
| Yuca | 5.721 | 7.224 | +26 % |
| Maíz | 8.042 | 4.974 | −38 % |
| Caña | 2.029 | 4.626 | +128 % |
| Cacao | 350 | 3.916 | ×11 |
| Café | 2.454 | 3.173 | +29 % |
| Arroz | 1.551 | 1.913 | +23 % |
| Piña | 272 | 375 | +38 % |

**El cacao creció a saltos.** Pasó de 1.407 ha en 2016 a 3.710 en 2018, y en 2025 bajó a 3.318 desde las 4.256 de 2024. San José del Fragua, San Vicente del Caguán y Solano sumaron más de 500 ha cada uno.

**La caída del maíz depende mucho de un municipio.** Curillo pasó de 1.959 a 153 ha, mientras Cartagena del Chairá subió de 238 a 1.720. El total departamental disminuye todos los años desde 2019.

**El plátano se redistribuyó.** Cartagena del Chairá pasó de 580 a 4.278 ha; Puerto Rico bajó de 2.100 a 1.147, y Curillo de 710 a cero. Un descenso a cero puede reflejar falta de reporte y conviene verificarlo con la fuente.

## 4. Condiciones de vida

![NBI total](../figuras/fig01_nbi_total.png)

*Figura 2. Personas en NBI, 2018.*

El promedio municipal esconde la diferencia entre campo y cabecera. En Milán, el 52,1 % de la población rural está en NBI, frente al 15,3 % de la cabecera.

![NBI urbano y rural](../figuras/fig02_nbi_urbano_rural.png)

*Figura 3. NBI en la cabecera y en la zona rural.*

El componente de servicios inadecuados separa a los dos municipios con mayor NBI: 32,8 % en Milán y 26,6 % en Solano, frente a un máximo de 13,8 % en los demás.

![Componentes del NBI](../figuras/fig03_nbi_componentes.png)

*Figura 4. Los cinco componentes del NBI.*

El orden cambia al contar personas. Florencia tiene el porcentaje más bajo, pero también el mayor número: unas 24.500 de las 96.200 personas en NBI estimadas para el departamento. Le sigue San Vicente del Caguán, con 15.400.

![Personas en NBI](../figuras/fig04_nbi_personas.png)

*Figura 5. Número aproximado de personas en NBI. La posición de los puntos dentro de cada municipio es simulada.*

## 5. Precipitación

### 5.1. Cuánto y cuándo llueve

![Lluvia media anual y régimen mensual](../figuras/fig07_lluvia.png)

*Figura 6. Lluvia media anual y régimen mensual, 2007-2025.*

La media municipal va de 2.336 mm al año en Puerto Rico a 3.716 en Curillo. Mayo es el mes más lluvioso (392 mm en promedio) y enero el más seco (144 mm). El año con menos lluvia fue 2015, con 2.344 mm frente a valores de entre 2.862 y 3.467 en los demás.

### 5.2. Qué método de interpolación acierta más

![Métodos de interpolación](../figuras/fig08_interpolacion.png)

*Figura 7. Superficies de marzo de 2020 a partir de 60 puntos y error de cada método.*

El kriging ordinario tiene el menor error en los seis casos probados, entre 11 % y 25 % menos que el IDW. Error medio (RECM, en mm):

| Variable | Puntos | Thiessen | IDW | Kriging ordinario |
|---|---|---|---|---|
| Marzo de 2020 | 30 | 32,4 | 28,6 | **23,6** |
| Marzo de 2020 | 60 | 25,8 | 21,2 | **17,4** |
| Marzo de 2020 | 120 | 20,0 | 16,2 | **13,6** |
| Media anual | 30 | 189,3 | 173,9 | **154,7** |
| Media anual | 60 | 149,9 | 128,8 | **104,9** |
| Media anual | 120 | 117,3 | 99,8 | **75,2** |

Con las mismas muestras, el kriging superó al IDW en al menos 25 de las 30 repeticiones de cada caso. Usar más puntos también importa: con el mismo método, pasar de 30 a 120 reduce el error entre 38 % y 51 %.

### 5.3. Una corrección al trabajo de 2020

El mapa publicado en 2020 no mostraba la lluvia de marzo, sino la de su última péntada, del 26 al 31. El archivo usado era `chirps-v2.0.2020.03.6`, donde el 6 indica la péntada. La comprobación es exacta: esa péntada da 2.920 celdas en Caquetá, con mínimo de 1,017 mm y máximo de 67,122, los mismos valores publicados. En el mes completo, el promedio fue de unos 219 mm.

### 5.4. Lluvia y rendimientos

![Lluvia y rendimiento](../figuras/fig09_lluvia_rendimiento.png)

*Figura 8. Cambio estimado en el rendimiento por cada 100 mm más de lluvia al año.*

**En ninguno de los seis cultivos hay un efecto detectable de la lluvia anual.** Las estimaciones van de 0,0 % en cacao a −3,3 % en caña por cada 100 mm, y todos los intervalos incluyen el cero.

Esto no significa que la lluvia no importe. El total anual oculta excesos o sequías en momentos críticos del cultivo, y los rendimientos de las EVA son estimaciones que pueden variar menos que los reales.

Tampoco hay asociación clara entre municipios (n = 16) del NBI con la lluvia (ρ = −0,19; p = 0,47) ni con la densidad de cultivos (ρ = −0,31; p = 0,25).

## 6. Agrupamiento espacial

![Índice de Moran](../figuras/fig06_moran.png)

*Figura 9. Índice de Moran con dos definiciones de vecindad.*

La densidad de café es la única variable significativa tras la corrección, con cuatro vecinos más cercanos (I = 0,64; p ajustado = 0,0015). Con contigüidad reina el índice baja a 0,32 y deja de serlo (p ajustado = 0,080). El patrón es coherente con el mapa: solo siete municipios registran café, con las mayores densidades en Florencia, Puerto Rico y El Doncello.

El NBI tiene un índice positivo, pero no significativo tras la corrección (I = 0,27; p ajustado = 0,087 con cuatro vecinos). **Esto no demuestra que no haya agrupamiento:** con 16 municipios la prueba solo detecta patrones muy fuertes.

## 7. Limitaciones

- Las EVA se construyen por consenso con informantes locales; no son mediciones de campo.
- Hay 91 registros de 2007-2018 cuyo rendimiento reportado no coincide con producción entre área, y 99 de 2022-2025 con más área cosechada que sembrada, 96 de ellos en cultivos transitorios. Se conservaron y quedaron marcados. Los rendimientos se recalcularon en todos los casos.
- El cambio de serie de 2019 también pudo afectar el área, no solo las toneladas.
- El NBI es de 2018: no permite hablar de cambios en el tiempo.
- La comparación de métodos usa celdas de CHIRPS, que es una superficie suave y ya incluye interpolación. Con pluviómetros reales los errores serían mayores y el orden podría cambiar.
- CHIRPS no se contrastó con estaciones del IDEAM.
- El análisis es municipal. Sus relaciones no se pueden trasladar a hogares ni a fincas.

## 8. Conclusiones

1. La agricultura de Caquetá ganó área en cacao y caña y la perdió en maíz, con fuertes diferencias entre municipios.
2. Quien use las EVA debe tratar 2019 como un corte: comparar toneladas a través de ese año lleva a conclusiones falsas.
3. La brecha entre campo y cabecera aparece en todos los municipios. Los porcentajes señalan a Milán y Solano; el número de personas, a Florencia y San Vicente del Caguán.
4. Para interpolar la lluvia en Caquetá conviene el kriging ordinario. Con datos anuales y municipales no se detecta que la lluvia explique los rendimientos; haría falta información por ciclo de cultivo.

## Fuentes

- Funk, C. et al. (2015). The climate hazards infrared precipitation with stations. *Scientific Data*, 2, 150066. [doi:10.1038/sdata.2015.66](https://doi.org/10.1038/sdata.2015.66). Datos: [IRI Data Library](https://iridl.ldeo.columbia.edu/SOURCES/.UCSB/.CHIRPS/.v2p0/).
- Evaluaciones Agropecuarias Municipales. Datos Abiertos Colombia: [2007-2018](https://www.datos.gov.co/d/2pnw-mmge) y [2019-2025](https://www.datos.gov.co/d/uejq-wxrr).
- DANE. [Necesidades Básicas Insatisfechas, CNPV 2018](https://www.dane.gov.co/index.php/estadisticas-por-tema/pobreza-y-condiciones-de-vida/necesidades-basicas-insatisfechas-nbi).
- DANE. [Proyecciones de población municipal 2018-2042](https://www.dane.gov.co/index.php/estadisticas-por-tema/demografia-y-poblacion/proyecciones-de-poblacion).
- DANE. [Marco Geoestadístico Nacional 2018](https://geoportal.dane.gov.co/).
