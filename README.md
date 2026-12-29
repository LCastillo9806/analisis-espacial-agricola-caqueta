# Agricultura y condiciones de vida en Caquetá

Análisis espacial de los 16 municipios de Caquetá (Colombia) con datos públicos: 19 años de Evaluaciones Agropecuarias Municipales, Necesidades Básicas Insatisfechas de 2018, lluvia de CHIRPS y cartografía del DANE. Rehace, con código reproducible, cuatro trabajos publicados en RPubs en 2020.

![NBI por municipio](figuras/fig01_nbi_total.png)

## Qué encontró

1. **El cacao se multiplicó por once** entre 2007-2009 y 2023-2025, de 350 a 3.916 ha cosechadas. El maíz perdió 38 %.
2. **Las toneladas de las EVA no son comparables antes y después de 2019.** La caña dejó de reportarse como panela y pasó a reportarse en verde. Por eso aquí se compara área cosechada.
3. **Milán y Solano triplican el NBI de Florencia**, y la zona rural está peor que la cabecera en los 16 municipios.
4. **El kriging ordinario interpola mejor la lluvia** que el IDW y los polígonos de Thiessen, medido en celdas ocultas.
5. **No se detecta un efecto de la lluvia anual sobre los rendimientos** en seis cultivos.
6. **El agrupamiento espacial es débil.** Solo la densidad de café resulta significativa, y depende de cómo se definan los vecinos.

![Series de cultivos](figuras/fig05_series_cultivos.png)

![Métodos de interpolación](figuras/fig08_interpolacion.png)

## Documentos

- Informe: [Markdown](docs/INFORME.md) · [PDF](docs/INFORME.pdf)
- Manual técnico: [Markdown](docs/MANUAL_TECNICO.md) · [PDF](docs/MANUAL_TECNICO.pdf)

## Cómo reproducirlo

```
Rscript R/01_descarga.R
Rscript R/ejecutar_todo.R
```

Los paquetes necesarios están en el [manual técnico](docs/MANUAL_TECNICO.md). Los datos no se incluyen: el primer script los descarga de sus fuentes oficiales.

## Contenido

| Carpeta | Contenido |
|---|---|
| `R/` | Scripts, numerados en orden de ejecución |
| `resultados/` | Tablas en CSV |
| `figuras/` | Figuras a 300 ppp |
| `docs/` | Informe y manual técnico |

## Autor

Luis Alberto Castillo Sanabria
