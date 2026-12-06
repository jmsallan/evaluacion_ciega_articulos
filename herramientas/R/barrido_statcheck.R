#!/usr/bin/env Rscript
# =============================================================================
# barrido_statcheck.R
#
# Primer barrido del Bloque 5 del protocolo (I-01, I-02): localiza en el texto
# los resultados reportados en formato APA (t, F, r, chi2, z, Q), recalcula el
# p a partir del estadístico y los gl, y añade cada comprobación a
# comprobaciones.csv.
#
# Uso (desde la raíz del repositorio):
#   Rscript herramientas/R/barrido_statcheck.R articulos/A001
#   Rscript herramientas/R/barrido_statcheck.R articulos/A001 --alpha=0.01
#
# Lee:
#   articulos/<ID>/texto/articulo.md   (generado por herramientas/extraer_texto.py)
#
# Escribe:
#   articulos/<ID>/analisis/statcheck_resultados.csv   salida completa de statcheck
#   articulos/<ID>/comprobaciones.csv                  filas de este script
#                                                      (se regeneran en cada ejecución;
#                                                      el resto de filas se conserva)
#
# LIMITACIONES (ver protocolo, Bloque 5):
#   - statcheck solo lee resultados escritos en el texto con formato APA. NO lee
#     tablas: las tablas se revisan a mano o con otros scripts.
#   - Una fila «discrepa» no es todavía un hallazgo. Antes hay que descartar
#     explicaciones benignas: prueba unilateral, corrección de Welch o de
#     continuidad, ajuste por comparaciones múltiples, errores de extracción
#     del PDF (signos menos, decimales, superíndices). Verificar siempre el
#     valor contra la imagen de la página.
#   - El script nunca crea hallazgos: la columna «hallazgo» queda vacía.
#
# Dependencias: statcheck (>= 1.4)
# =============================================================================

suppressPackageStartupMessages({
  if (!requireNamespace("statcheck", quietly = TRUE)) {
    stop("Falta el paquete statcheck: install.packages(\"statcheck\")")
  }
})

SCRIPT_ID <- "herramientas/R/barrido_statcheck.R"

COLUMNAS <- c("id", "bloque", "codigo", "ubicacion", "valor_reportado",
              "valor_recalculado", "intervalo_compatible", "resultado",
              "hallazgo", "script")

# --- Argumentos --------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
opciones <- grep("^--", args, value = TRUE)
posicionales <- setdiff(args, opciones)

if (length(posicionales) != 1) {
  stop("Uso: Rscript herramientas/R/barrido_statcheck.R articulos/<ID> [--alpha=0.05]")
}

carpeta <- sub("/+$", "", posicionales[1])
id_art  <- basename(carpeta)

alpha <- 0.05
op_alpha <- grep("^--alpha=", opciones, value = TRUE)
if (length(op_alpha)) alpha <- as.numeric(sub("^--alpha=", "", op_alpha))
if (is.na(alpha) || alpha <= 0 || alpha >= 1) stop("--alpha debe estar entre 0 y 1")

ruta_texto <- file.path(carpeta, "texto", "articulo.md")
if (!file.exists(ruta_texto)) {
  stop("No existe ", ruta_texto, ". Ejecuta antes herramientas/extraer_texto.py")
}

# --- Lectura y normalización del texto, por página ---------------------------

texto <- paste(readLines(ruta_texto, encoding = "UTF-8", warn = FALSE),
               collapse = "\n")

marca <- "<!-- pagina:([0-9]+) -->"
num_pag <- as.integer(sub(marca, "\\1",
                          regmatches(texto, gregexpr(marca, texto))[[1]]))
trozos <- strsplit(texto, marca)[[1]]

if (length(num_pag) == 0) {
  paginas <- c("sin_pagina" = texto)
} else {
  # El primer trozo es la cabecera anterior a la primera marca
  paginas <- trozos[-1]
  names(paginas) <- paste0("p.", num_pag)
}

normalizar <- function(x) {
  x <- gsub("([A-Za-z])-\n([a-z])", "\\1\\2", x)       # palabras cortadas
  x <- gsub("[\u2212\u2012\u2013\u2014]", "-", x)       # signos menos tipográficos
  x <- gsub("\u00a0|\u2009|\u202f", " ", x)            # espacios especiales
  x <- gsub("\\s*\n\\s*", " ", x)                       # saltos de línea
  x
}
paginas <- vapply(paginas, normalizar, character(1))

# --- statcheck ---------------------------------------------------------------

res <- statcheck::statcheck(
  paginas,
  alpha = alpha,
  OneTailedTxt = TRUE,   # detecta menciones a pruebas unilaterales en el texto
  messages = FALSE
)

dir.create(file.path(carpeta, "analisis"), showWarnings = FALSE)
ruta_raw <- file.path(carpeta, "analisis", "statcheck_resultados.csv")

if (is.null(res) || nrow(res) == 0) {
  res <- data.frame()
  write.csv(res, ruta_raw, row.names = FALSE)
  message("statcheck no ha encontrado resultados en formato APA en el texto.")
} else {
  write.csv(res, ruta_raw, row.names = FALSE, fileEncoding = "UTF-8")
}

# --- Intervalo de p compatible con el redondeo del estadístico ---------------
# Un estadístico publicado con d decimales representa [v - 0.5·10^-d, v + 0.5·10^-d].
# Se calcula el rango de p bilateral (unilateral si statcheck lo detecta) que
# corresponde a ese intervalo.

decimales_estadistico <- function(raw) {
  s <- gsub("N\\s*=\\s*[0-9,.]+", "", raw)              # quita «N = 50» del chi2
  m <- regmatches(s, regexpr("[=<>]\\s*-?\\s*[0-9]*\\.?[0-9]+", s))
  if (!length(m)) return(NA_integer_)
  num <- sub("^[=<>]\\s*-?\\s*", "", m)
  if (grepl("\\.", num)) nchar(sub("^[0-9]*\\.", "", num)) else 0L
}

p_desde_estadistico <- function(tipo, v, df1, df2, unilateral) {
  v <- abs(v)
  p <- switch(tipo,
    "t"    = 2 * pt(v, df2, lower.tail = FALSE),
    "F"    = pf(v, df1, df2, lower.tail = FALSE),
    "r"    = { v <- min(v, 1 - 1e-12)
               2 * pt(v * sqrt(df2 / (1 - v^2)), df2, lower.tail = FALSE) },
    "Chi2" = pchisq(v, df1, lower.tail = FALSE),
    "Q"    = pchisq(v, df1, lower.tail = FALSE),
    "Z"    = 2 * pnorm(v, lower.tail = FALSE),
    NA_real_)
  if (unilateral && tipo %in% c("t", "r", "Z")) p <- p / 2
  p
}

intervalo_p <- function(fila) {
  if (fila$test_comp != "=") return(NA_character_)    # «t > 2» no tiene intervalo
  d <- decimales_estadistico(fila$raw)
  if (is.na(d)) return(NA_character_)
  h <- 0.5 * 10^(-d)
  v <- abs(fila$test_value)
  lims <- c(max(v - h, 0), v + h)
  uni <- isTRUE(fila$one_tailed_in_txt)
  p <- vapply(lims, function(x)
    p_desde_estadistico(fila$test_type, x, fila$df1, fila$df2, uni), numeric(1))
  if (anyNA(p)) return(NA_character_)
  sprintf("[%s; %s]", signif(min(p), 3), signif(max(p), 3))
}

# --- Construcción de las filas de comprobaciones.csv -------------------------

# Escribe χ como «chi» para que el CSV sea legible en cualquier sistema/locale
texto_ascii <- function(x) {
  x <- enc2utf8(x)
  for (s in c("χ", "Χ")) x <- gsub(s, "chi", x, fixed = TRUE, useBytes = TRUE)
  x <- gsub("²", "2", x, fixed = TRUE, useBytes = TRUE)
  x
}

if (nrow(res) > 0) {
  filas <- lapply(seq_len(nrow(res)), function(i) {
    f <- res[i, ]
    data.frame(
      id                   = sprintf("%s-SC%03d", id_art, i),
      bloque               = "5",
      codigo               = if (isTRUE(f$decision_error)) "I-02" else "I-01",
      ubicacion            = f$source,
      valor_reportado      = texto_ascii(f$raw),
      valor_recalculado    = sprintf("p = %s", signif(f$computed_p, 3)),
      intervalo_compatible = intervalo_p(f),
      resultado            = if (isTRUE(f$error)) "discrepa" else "coincide",
      hallazgo             = "",
      script               = SCRIPT_ID,
      stringsAsFactors     = FALSE
    )
  })
  nuevas <- do.call(rbind, filas)
} else {
  nuevas <- as.data.frame(setNames(replicate(length(COLUMNAS), character(0),
                                             simplify = FALSE), COLUMNAS))
}

# --- Fusión con comprobaciones.csv existente ---------------------------------
# Se sustituyen solo las filas generadas por este script; las demás se conservan.

ruta_comp <- file.path(carpeta, "comprobaciones.csv")
if (file.exists(ruta_comp)) {
  previas <- read.csv(ruta_comp, colClasses = "character",
                      fileEncoding = "UTF-8", check.names = FALSE)
  faltan <- setdiff(COLUMNAS, names(previas))
  if (length(faltan)) stop("comprobaciones.csv no tiene las columnas: ",
                           paste(faltan, collapse = ", "))
  # Conserva los hallazgos ya asignados a mano a filas de este script.
  # Se asocian por ubicación + valor reportado (no por id, que depende del orden).
  clave <- function(d) paste(d$ubicacion, d$valor_reportado, sep = "\r")
  asignados <- previas[previas$script == SCRIPT_ID & previas$hallazgo != "", ]
  previas <- previas[previas$script != SCRIPT_ID, COLUMNAS]
  if (nrow(asignados) && nrow(nuevas)) {
    idx <- match(clave(nuevas), clave(asignados))
    nuevas$hallazgo[!is.na(idx)] <- asignados$hallazgo[idx[!is.na(idx)]]
    perdidos <- setdiff(asignados$hallazgo, nuevas$hallazgo)
    if (length(perdidos)) {
      warning("Hallazgos asignados que ya no corresponden a ninguna fila ",
              "(¿texto reextraído?): ", paste(perdidos, collapse = ", "),
              call. = FALSE)
    }
  }
  total <- rbind(previas, nuevas[, COLUMNAS])
} else {
  total <- nuevas[, COLUMNAS]
}

write.csv(total, ruta_comp, row.names = FALSE, na = "", fileEncoding = "UTF-8")

# --- Resumen -----------------------------------------------------------------

n      <- nrow(nuevas)
n_err  <- sum(nuevas$resultado == "discrepa")
n_dec  <- sum(nuevas$codigo == "I-02")
n_uni  <- if (nrow(res)) sum(res$one_tailed_in_txt, na.rm = TRUE) else 0

cat(sprintf("\nArtículo:                        %s\n", id_art))
cat(sprintf("alpha:                           %s\n", alpha))
cat(sprintf("Resultados APA encontrados:      %d\n", n))
cat(sprintf("  coinciden:                     %d\n", n - n_err))
cat(sprintf("  discrepan (I-01):              %d\n", n_err - n_dec))
cat(sprintf("  cambian la decisión (I-02):    %d\n", n_dec))
cat(sprintf("Menciones a pruebas unilaterales: %d\n", n_uni))
cat(sprintf("\nEscrito: %s\n         %s\n", ruta_comp, ruta_raw))

if (n_err > 0) {
  cat("\nRevisa cada «discrepa» contra la imagen de la página y descarta\n",
      "explicaciones benignas antes de registrar un hallazgo.\n", sep = "")
}
cat("\nRecuerda: statcheck no lee tablas. Las tablas se revisan aparte.\n")
