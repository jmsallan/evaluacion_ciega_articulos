#!/usr/bin/env Rscript
# =============================================================================
# grim_grimmer.R
#
# Bloque 4 del protocolo: GRIM (D-01) y GRIMMER (D-02) para medias y DE de
# variables cuyos valores individuales son enteros (o medias de k ítems
# enteros). Añade cada comprobación a comprobaciones.csv.
#
# Uso (desde la raíz del repositorio):
#   Rscript herramientas/R/grim_grimmer.R articulos/A001
#   Rscript herramientas/R/grim_grimmer.R articulos/A001 --datos=datos/tabla2.csv
#
# Lee  articulos/<ID>/datos/descriptivos_enteros.csv  (o el indicado en --datos,
# relativo a la carpeta del artículo), con estas columnas:
#
#   ubicacion  p. ej. «p.5, Tabla 2, fila 3»
#   variable   nombre de la variable y del grupo («Ansiedad, control»)
#   n          tamaño de la celda (entero)
#   items      nº de ítems enteros promediados en la puntuación de cada
#              persona. 1 (o vacío) si cada persona aporta un entero:
#              ítem único, recuento o puntuación SUMA de una escala.
#   media      media tal como se publica, con sus ceros finales («3.50»)
#   de         DE tal como se publica (vacío si no se publica)
#
# Transcribe los números como texto, con punto decimal y SIN quitar ceros
# finales: los decimales publicados definen el intervalo de redondeo.
#
# Escribe articulos/<ID>/comprobaciones.csv: sustituye las filas generadas por
# este script y conserva las demás (y los hallazgos ya asignados).
#
# MÉTODO (base R, sin dependencias; los supuestos se repiten en evaluacion.md)
#
#   Un valor publicado con d decimales representa [x - h, x + h], h = 0.5·10^-d
#   (intervalo cerrado: admite redondeo hacia arriba o hacia abajo en el .5).
#
#   GRIM (D-01). Con n personas y k ítems, la suma de las respuestas enteras T
#   es entera y la media es T/(n·k). Hay coincidencia si existe un entero T
#   con T/(n·k) en [x - h, x + h]. Si n·k >= 10^d cualquier media publicada es
#   posible y la comprobación es «no_evaluable».
#
#   GRIMMER (D-02). Para cada T compatible con GRIM, la suma de cuadrados de
#   las puntuaciones enteras de cada persona (S_i, suma de sus k ítems) es
#       Q = k²·(n-1)·DE² + T²/n.
#   Hay coincidencia si existe un entero Q tal que:
#     (a) la DE resultante cae en [s - h_s, s + h_s];
#     (b) Q tiene la misma paridad que T (S² y S tienen la misma paridad);
#     (c) Q es al menos el mínimo posible para n enteros que suman T
#         (todos los valores iguales o diferenciados en 1).
#   Son condiciones NECESARIAS: «coincide» significa que no se detecta
#   incompatibilidad, no que exista con seguridad una muestra con esos valores
#   (no se usan los límites de la escala; eso es D-05).
#   Supuesto: DE muestral (denominador n - 1). Si la media no supera GRIM,
#   GRIMMER se marca «no_evaluable» para no contar dos veces la misma
#   discrepancia.
#
# LIMITACIONES
#   - Solo para datos enteros. No aplicar a variables continuas (edad en años
#     con decimales, tiempos, puntuaciones estandarizadas o ponderadas).
#   - Una fila «discrepa» no es todavía un hallazgo. Antes hay que descartar:
#     n de la celda distinto del supuesto (datos perdidos), número de ítems,
#     DE poblacional (n) en lugar de muestral, EE publicado como DE, errores
#     de transcripción. Verificar siempre contra la imagen de la página.
#   - El script nunca crea hallazgos: la columna «hallazgo» queda vacía.
# =============================================================================

source("herramientas/R/comun.R")

SCRIPT_ID <- "herramientas/R/grim_grimmer.R"
EPS <- 1e-9

# --- Argumentos --------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
opciones <- grep("^--", args, value = TRUE)
posicionales <- setdiff(args, opciones)

if (length(posicionales) != 1) {
  stop("Uso: Rscript herramientas/R/grim_grimmer.R articulos/<ID> ",
       "[--datos=datos/descriptivos_enteros.csv]")
}

carpeta <- sub("/+$", "", posicionales[1])
id_art  <- basename(carpeta)

rel_datos <- "datos/descriptivos_enteros.csv"
op_datos <- grep("^--datos=", opciones, value = TRUE)
if (length(op_datos)) rel_datos <- sub("^--datos=", "", op_datos)
ruta_datos <- file.path(carpeta, rel_datos)
if (!file.exists(ruta_datos)) stop("No existe ", ruta_datos)

# --- Lectura -----------------------------------------------------------------

d <- read.csv(ruta_datos, colClasses = "character", fileEncoding = "UTF-8",
              check.names = FALSE, na.strings = character(0),
              strip.white = TRUE)
necesarias <- c("ubicacion", "variable", "n", "media")
faltan <- setdiff(necesarias, names(d))
if (length(faltan)) stop(ruta_datos, " no tiene las columnas: ",
                         paste(faltan, collapse = ", "))
if (!"items" %in% names(d)) d$items <- ""
if (!"de" %in% names(d)) d$de <- ""

d$media <- normalizar_numero(d$media)
d$de    <- normalizar_numero(d$de)
d$items[d$items == ""] <- "1"

num <- function(x, col) {
  v <- suppressWarnings(as.numeric(x))
  malos <- which(is.na(v) & x != "")
  if (length(malos)) stop("Valor no numérico en la columna «", col,
                          "», filas ", paste(malos + 1, collapse = ", "),
                          " de ", ruta_datos)
  v
}
n_v <- num(d$n, "n"); k_v <- num(d$items, "items")
m_v <- num(d$media, "media"); s_v <- num(d$de, "de")

if (any(is.na(n_v) | n_v < 1 | n_v != round(n_v)))
  stop("La columna «n» debe contener enteros >= 1")
if (any(is.na(k_v) | k_v < 1 | k_v != round(k_v)))
  stop("La columna «items» debe contener enteros >= 1")
if (any(is.na(m_v))) stop("Falta la media en alguna fila")
if (any(!is.na(s_v) & s_v < 0)) stop("Hay DE negativas en ", ruta_datos)

# --- GRIM --------------------------------------------------------------------

# Sumas enteras T compatibles con la media publicada.
sumas_compatibles <- function(x, h, nk) {
  lo <- ceiling((x - h) * nk - EPS)
  hi <- floor((x + h) * nk + EPS)
  if (lo > hi) integer(0) else seq(lo, hi)
}

grim <- function(x, dm, n, k) {
  h  <- 0.5 * 10^(-dm)
  nk <- n * k
  intervalo <- sprintf("[%s; %s]", fmt(x - h, dm + 1), fmt(x + h, dm + 1))
  rep <- sprintf("M = %s; n = %d; items = %d", formatC(x, format = "f", digits = dm), n, k)
  if (nk >= 10^dm) {
    return(list(res = "no_evaluable", T = NULL, rep = rep, int = intervalo,
                calc = sprintf("n·items = %d >= 10^%d: cualquier media es posible", nk, dm)))
  }
  T <- sumas_compatibles(x, h, nk)
  if (length(T)) {
    calc <- sprintf("M = %d/%d = %s", T[1], nk, fmt(T[1] / nk, dm + 3))
    return(list(res = "coincide", T = T, rep = rep, int = intervalo, calc = calc))
  }
  vecinos <- c(floor(x * nk), ceiling(x * nk))
  calc <- paste0("medias posibles más próximas: ",
                 paste(sprintf("%s (%d/%d)", fmt(vecinos / nk, dm + 3), vecinos, nk),
                       collapse = ", "))
  list(res = "discrepa", T = integer(0), rep = rep, int = intervalo, calc = calc)
}

# --- GRIMMER -----------------------------------------------------------------

# Mínima suma de cuadrados de n enteros que suman T.
q_minimo <- function(T, n) {
  q <- floor(T / n); r <- T - q * n
  n * q^2 + 2 * q * r + r
}

de_desde_q <- function(Q, T, n, k) sqrt(pmax(Q - T^2 / n, 0) / (n - 1)) / k

grimmer <- function(x, dm, s, ds, n, k, T_grim, res_grim) {
  h  <- 0.5 * 10^(-ds)
  rep <- sprintf("M = %s; DE = %s; n = %d; items = %d",
                 formatC(x, format = "f", digits = dm),
                 formatC(s, format = "f", digits = ds), n, k)
  intervalo <- sprintf("[%s; %s]", fmt(max(s - h, 0), ds + 1), fmt(s + h, ds + 1))
  if (n < 2) {
    return(list(res = "no_evaluable", rep = rep, int = intervalo,
                calc = "n < 2: la DE no está definida"))
  }
  if (res_grim == "discrepa") {
    return(list(res = "no_evaluable", rep = rep, int = intervalo,
                calc = "la media no supera GRIM (ver D-01)"))
  }
  # Si GRIM no discrimina, se usan todas las sumas compatibles con la media.
  T_cand <- if (length(T_grim)) T_grim else sumas_compatibles(x, 0.5 * 10^(-dm), n * k)
  if (!length(T_cand)) {
    return(list(res = "no_evaluable", rep = rep, int = intervalo,
                calc = "no hay sumas enteras compatibles con la media"))
  }

  k2n1 <- k^2 * (n - 1)
  mejor_bajo <- -Inf; mejor_alto <- Inf
  for (T in T_cand) {
    base <- T^2 / n
    qmin <- q_minimo(T, n)
    qlo  <- k2n1 * max(s - h, 0)^2 + base
    qhi  <- k2n1 * (s + h)^2 + base
    tol  <- EPS * max(1, abs(qhi))
    a <- max(ceiling(qlo - tol), qmin)
    b <- floor(qhi + tol)
    if (a %% 2 != abs(T) %% 2) a <- a + 1          # misma paridad que T
    if (a <= b) {
      return(list(res = "coincide", rep = rep, int = intervalo,
                  calc = sprintf("DE = %s (suma = %d, suma de cuadrados = %d)",
                                 fmt(de_desde_q(a, T, n, k), ds + 3), T, a)))
    }
    # DE posibles más próximas por debajo y por encima del intervalo
    abajo <- a - 2
    if (abajo >= qmin) mejor_bajo <- max(mejor_bajo, de_desde_q(abajo, T, n, k))
    mejor_alto <- min(mejor_alto, de_desde_q(a, T, n, k))
  }
  vecinas <- c(if (is.finite(mejor_bajo)) fmt(mejor_bajo, ds + 3),
               if (is.finite(mejor_alto)) fmt(mejor_alto, ds + 3))
  list(res = "discrepa", rep = rep, int = intervalo,
       calc = paste0("DE posibles más próximas: ", paste(vecinas, collapse = ", ")))
}

# --- Comprobaciones ----------------------------------------------------------

filas <- list()
agregar <- function(codigo, ubic, r) {
  filas[[length(filas) + 1]] <<- data.frame(
    id = "", bloque = "4", codigo = codigo, ubicacion = ubic,
    valor_reportado = r$rep, valor_recalculado = r$calc,
    intervalo_compatible = r$int, resultado = r$res, hallazgo = "",
    script = SCRIPT_ID, stringsAsFactors = FALSE)
}

for (i in seq_len(nrow(d))) {
  ubic <- paste(d$ubicacion[i], d$variable[i], sep = ", ")
  dm <- decimales(d$media[i])
  g <- grim(m_v[i], dm, n_v[i], k_v[i])
  agregar("D-01", ubic, g)
  if (!is.na(s_v[i])) {
    agregar("D-02", ubic, grimmer(m_v[i], dm, s_v[i], decimales(d$de[i]),
                                  n_v[i], k_v[i], g$T, g$res))
  }
}

nuevas <- if (length(filas)) do.call(rbind, filas) else
  as.data.frame(setNames(replicate(length(COLUMNAS_COMPROBACIONES), character(0),
                                   simplify = FALSE), COLUMNAS_COMPROBACIONES))
if (nrow(nuevas)) {
  pref <- ifelse(nuevas$codigo == "D-01", "GRIM", "GRIMMER")
  nuevas$id <- sprintf("%s-%s%03d", id_art, pref, ave(seq_along(pref), pref, FUN = seq_along))
}

ruta_comp <- file.path(carpeta, "comprobaciones.csv")
fusionar_comprobaciones(ruta_comp, nuevas, SCRIPT_ID)

# --- Resumen -----------------------------------------------------------------

resumen <- function(cod) {
  r <- nuevas$resultado[nuevas$codigo == cod]
  sprintf("%d (coincide %d · discrepa %d · no_evaluable %d)", length(r),
          sum(r == "coincide"), sum(r == "discrepa"), sum(r == "no_evaluable"))
}
cat(sprintf("\nArtículo:     %s\n", id_art))
cat(sprintf("Datos:        %s (%d filas)\n", ruta_datos, nrow(d)))
cat(sprintf("GRIM (D-01):    %s\n", resumen("D-01")))
cat(sprintf("GRIMMER (D-02): %s\n", resumen("D-02")))
cat(sprintf("\nEscrito: %s\n", ruta_comp))
if (any(nuevas$resultado == "discrepa")) {
  cat("\nRevisa cada «discrepa» contra la imagen de la página y descarta\n",
      "explicaciones benignas (n de la celda, nº de ítems, DE con denominador n,\n",
      "EE publicado como DE) antes de registrar un hallazgo.\n", sep = "")
}
