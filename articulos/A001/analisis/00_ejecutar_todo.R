#!/usr/bin/env Rscript
# Regenera articulos/A001/comprobaciones.csv desde cero ejecutando, en orden,
# todos los scripts de recálculo (punto 10.1 del protocolo).
# Uso (desde la raíz):  Rscript articulos/A001/analisis/00_ejecutar_todo.R
ruta <- "articulos/A001/comprobaciones.csv"
if (file.exists(ruta)) file.remove(ruta)
for (s in c("01_coeficientes", "02_tablaA4_figura8", "03_aritmetica",
            "04_figuras", "05_coherencia_textual")) {
  st <- system2("Rscript", file.path("articulos/A001/analisis", paste0(s, ".R")))
  if (st != 0) stop("Falló ", s)
}
