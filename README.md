# Evaluación ciega de inconsistencias en artículos científicos

Este repositorio documenta una evaluación **ciega** y **reproducible** de inconsistencias internas y errores (numéricos, estadísticos, metodológicos y de presentación) en artículos publicados en revistas científicas.

Algunos de los artículos evaluados pueden haber sido retractados. La evaluación se hace **sin conocer su estado editorial**, que solo se incorpora cuando todas las evaluaciones están cerradas. Cada evaluación se cierra con una etiqueta de git (`cierre-<ID>`) antes de ese momento, de modo que el historial del repositorio permite comprobar el orden.

## Método

- El protocolo completo está en [`protocolo/protocolo.md`](protocolo/protocolo.md).
- Cada artículo tiene una carpeta en `articulos/<ID>/` con su evaluación (`evaluacion.md`), todas las comprobaciones realizadas (`comprobaciones.csv`), las discrepancias encontradas (`hallazgos.csv`) y los scripts que las reproducen (`analisis/`).
- Las evaluaciones describen inconsistencias verificables en el texto publicado. **No hacen afirmaciones sobre las intenciones ni la conducta de los autores.**

## Reproducir

```bash
pip install -r requirements.txt
python -I herramientas/extraer_texto.py articulos/A001
Rscript herramientas/R/barrido_statcheck.R articulos/A001
Rscript herramientas/R/grim_grimmer.R articulos/A001      # lee datos/descriptivos_enteros.csv
Rscript herramientas/R/tabla_cobertura.R articulos/A001   # escribe la cobertura en evaluacion.md
```

Requiere Python ≥ 3.9 y R ≥ 4.1 con el paquete `statcheck`. `grim_grimmer.R` y `tabla_cobertura.R` solo usan R base.

## Licencia

- Código: MIT.
- Evaluaciones, protocolo y documentación: CC BY 4.0.
- Los artículos y su material suplementario conservan su licencia original y **no se distribuyen en este repositorio**, sea cual sea esa licencia. Tampoco se suben el texto extraído ni las imágenes de página (`texto/`), que son reproducciones del artículo. Sí se publican los valores concretos transcritos de tablas y figuras (`datos/*.csv`), necesarios para reproducir los recálculos.
- Para reproducir una evaluación, obtén el artículo de su editor a partir de la referencia de `metadatos.yml`, guárdalo como `articulos/<ID>/articulo.pdf` y comprueba que es la misma versión con la suma SHA-256 que figura allí:

  ```bash
  shasum -a 256 articulos/A001/articulo.pdf
  ```

Ver [`LICENSE`](LICENSE).
