# =============================================================================
# _util.R · funciones comunes de los scripts de articulos/A001/analisis/
#
# Se carga desde la raíz del repositorio después de herramientas/R/comun.R:
#   source("herramientas/R/comun.R"); source("articulos/A001/analisis/_util.R")
#
# Supuestos generales (declarados también en evaluacion.md):
#   - Los coeficientes y errores estándar publicados se tratan como intervalos
#     de redondeo [x - 0,5·10^-d, x + 0,5·10^-d], con d = decimales publicados.
#   - El contraste de significación es bilateral, con distribución normal
#     (z = b/EE). Los EE están agrupados por departamento y el número de
#     grupos no se publica; con cientos de departamentos la aproximación
#     normal es la habitual. Umbral: alfa = 0,05 (los IC de las figuras son
#     del 95 %).
# =============================================================================

CARPETA <- "articulos/A001"
RUTA_COMP <- file.path(CARPETA, "comprobaciones.csv")
Z_CRIT <- qnorm(0.975)

leer_datos <- function(nombre) {
  read.csv(file.path(CARPETA, "datos", nombre), colClasses = "character",
           fileEncoding = "UTF-8", check.names = FALSE)
}

# Intervalo de redondeo de un valor transcrito como texto.
intervalo <- function(x) {
  x <- normalizar_numero(x)
  v <- as.numeric(x)
  h <- 0.5 * 10^(-decimales(x))
  c(v - h, v + h)
}

# Intervalo compatible de z = b/EE propagando el redondeo de b y de EE.
z_intervalo <- function(b, ee) {
  ib <- intervalo(b)
  ie <- intervalo(ee)
  esquinas <- c(ib[1] / ie[1], ib[1] / ie[2], ib[2] / ie[1], ib[2] / ie[2])
  range(esquinas)
}

# Valor p bilateral (normal) para un intervalo de z.
p_intervalo <- function(zi) {
  p <- 2 * pnorm(-abs(zi))
  if (zi[1] < 0 && zi[2] > 0) c(min(p), 1) else range(p)
}

# Clasifica un intervalo de z frente a una afirmación del texto.
#   esperado = "nulo"     -> el texto afirma ausencia de efecto
#   esperado = "no_nulo"  -> el texto afirma un efecto
juzgar <- function(zi, esperado) {
  sig <- all(abs(zi) > Z_CRIT) && (all(zi > 0) || all(zi < 0))
  nosig <- all(abs(zi) < Z_CRIT)
  if (!sig && !nosig) return("no_evaluable")   # el redondeo no permite decidir
  ok <- if (esperado == "nulo") nosig else sig
  if (ok) "coincide" else "discrepa"
}

fila <- function(codigo, ubicacion, reportado, recalculado, intervalo_txt,
                 resultado, hallazgo = "", script, bloque = NULL) {
  if (is.null(bloque)) bloque <- c(N = "2", A = "3", D = "4", I = "5", C = "6",
                                   M = "7", F = "8", S = "9")[substr(codigo, 1, 1)]
  data.frame(id = "", bloque = unname(bloque), codigo = codigo,
             ubicacion = ubicacion, valor_reportado = reportado,
             valor_recalculado = recalculado,
             intervalo_compatible = intervalo_txt, resultado = resultado,
             hallazgo = ifelse(resultado == "coincide", "", hallazgo),
             script = script, stringsAsFactors = FALSE)
}

# Asigna ids correlativos con un prefijo propio de cada script y escribe.
escribir <- function(nuevas, prefijo, script) {
  nuevas$id <- sprintf("A001-%s%02d", prefijo, seq_len(nrow(nuevas)))
  fusionar_comprobaciones(RUTA_COMP, nuevas, script)
  r <- table(factor(nuevas$resultado, RESULTADOS_VALIDOS))
  cat(sprintf("%s: %d comprobaciones (coincide %d · discrepa %d · no_evaluable %d)\n",
              script, nrow(nuevas), r[["coincide"]], r[["discrepa"]],
              r[["no_evaluable"]]))
  invisible(nuevas)
}
