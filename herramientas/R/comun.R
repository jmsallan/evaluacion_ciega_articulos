# =============================================================================
# comun.R
#
# Funciones compartidas por los scripts de herramientas/R/.
# Se carga desde la raíz del repositorio:  source("herramientas/R/comun.R")
# =============================================================================

COLUMNAS_COMPROBACIONES <- c("id", "bloque", "codigo", "ubicacion",
                             "valor_reportado", "valor_recalculado",
                             "intervalo_compatible", "resultado", "hallazgo",
                             "script")

RESULTADOS_VALIDOS <- c("coincide", "discrepa", "no_evaluable")

# Lee comprobaciones.csv como texto (sin convertir números ni perder ceros).
leer_comprobaciones <- function(ruta) {
  if (!file.exists(ruta)) {
    return(as.data.frame(setNames(
      replicate(length(COLUMNAS_COMPROBACIONES), character(0), simplify = FALSE),
      COLUMNAS_COMPROBACIONES)))
  }
  d <- read.csv(ruta, colClasses = "character", fileEncoding = "UTF-8",
                check.names = FALSE, na.strings = character(0))
  faltan <- setdiff(COLUMNAS_COMPROBACIONES, names(d))
  if (length(faltan)) stop(ruta, " no tiene las columnas: ",
                           paste(faltan, collapse = ", "))
  d[, COLUMNAS_COMPROBACIONES]
}

# Sustituye en comprobaciones.csv las filas generadas por `script` por `nuevas`
# y conserva el resto. Los hallazgos asignados a mano a filas de este script se
# mantienen, asociados por ubicación + valor reportado (no por id, que depende
# del orden de las filas).
fusionar_comprobaciones <- function(ruta, nuevas, script) {
  previas <- leer_comprobaciones(ruta)
  clave <- function(d) paste(d$ubicacion, d$valor_reportado, sep = "\r")
  asignados <- previas[previas$script == script & previas$hallazgo != "", ]
  previas <- previas[previas$script != script, ]
  if (nrow(asignados) && nrow(nuevas)) {
    idx <- match(clave(nuevas), clave(asignados))
    nuevas$hallazgo[!is.na(idx)] <- asignados$hallazgo[idx[!is.na(idx)]]
  }
  perdidos <- setdiff(asignados$hallazgo, nuevas$hallazgo)
  if (length(perdidos)) {
    warning("Hallazgos asignados que ya no corresponden a ninguna fila ",
            "(¿datos retranscritos?): ", paste(perdidos, collapse = ", "),
            call. = FALSE)
  }
  total <- rbind(previas, nuevas[, COLUMNAS_COMPROBACIONES])
  write.csv(total, ruta, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  invisible(total)
}

# Número de decimales de un valor transcrito como texto («3.50» -> 2).
decimales <- function(x) {
  x <- trimws(x)
  ifelse(grepl("\\.", x), nchar(sub("^[^.]*\\.", "", x)), 0L)
}

# Normaliza un número transcrito: coma decimal, signos menos tipográficos.
normalizar_numero <- function(x) {
  x <- trimws(as.character(x))
  x <- gsub("[−‒–—]", "-", x)
  gsub(",", ".", x, fixed = TRUE)
}

# Formato numérico sin notación científica ni ceros superfluos.
fmt <- function(x, digitos = 4) {
  formatC(round(x, digitos), format = "f", digits = digitos, drop0trailing = TRUE)
}
