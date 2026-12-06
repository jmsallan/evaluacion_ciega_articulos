#!/usr/bin/env Rscript
# =============================================================================
# 05_coherencia_textual.R · A001
#
# Registra las comparaciones entre dos lugares del artículo que describen lo
# mismo (Bloques 6, 7 y 8): definiciones, rótulos, referencias internas.
# Cada fila de datos/coherencia_textual.csv recoge los dos valores tal como se
# transcribieron; la comprobación es si coinciden.
#
# Uso (desde la raíz):  Rscript articulos/A001/analisis/05_coherencia_textual.R
# Lee:     datos/coherencia_textual.csv
# Escribe: comprobaciones.csv (filas con script = este archivo)
# =============================================================================

source("herramientas/R/comun.R")
source("articulos/A001/analisis/_util.R")
SCRIPT <- "analisis/05_coherencia_textual.R"

ct <- leer_datos("coherencia_textual.csv")
filas <- lapply(seq_len(nrow(ct)), function(i) {
  r <- ct[i, ]
  iguales <- trimws(tolower(r$valor_1)) == trimws(tolower(r$valor_2))
  fila(r$codigo, sprintf("%s frente a %s", r$ubicacion_1, r$ubicacion_2),
       reportado = sprintf("%s: «%s» frente a «%s»", r$elemento, r$valor_1, r$valor_2),
       recalculado = if (iguales) "iguales" else "distintos",
       intervalo_txt = "", resultado = if (iguales) "coincide" else "discrepa",
       hallazgo = r$hallazgo, script = SCRIPT)
})
escribir(do.call(rbind, filas), "TXT", SCRIPT)
