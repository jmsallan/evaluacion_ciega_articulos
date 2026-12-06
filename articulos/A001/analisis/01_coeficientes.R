#!/usr/bin/env Rscript
# =============================================================================
# 01_coeficientes.R · A001
#
# Contrasta la significación de los coeficientes publicados (b, EE) de las
# Tablas 1, A.2 y A.4 con lo que el texto afirma de ellos (Bloques 5 y 6).
#
# Uso (desde la raíz):  Rscript articulos/A001/analisis/01_coeficientes.R
# Lee:     datos/tabla1.csv, datos/tablaA2.csv, datos/tablaA4.csv
# Escribe: comprobaciones.csv (filas con script = este archivo)
#
# Supuestos: ver _util.R (z = b/EE, bilateral, normal, alfa = 0,05, intervalos
# de redondeo). En las tablas los periodos t = -2 y t = 4 se miden frente a
# t = -1 (normalizado a cero, ecuación 3): un coeficiente negativo en t = -2
# significa que la similitud aumentó entre t = -2 y t = -1, antes del cambio
# de líder.
# =============================================================================

source("herramientas/R/comun.R")
source("articulos/A001/analisis/_util.R")
SCRIPT <- "analisis/01_coeficientes.R"

comprobar <- function(b, ee, esperado, codigo, ubic, afirmacion, hallazgo) {
  zi <- z_intervalo(b, ee)
  pi <- p_intervalo(zi)
  fila(codigo, ubic,
       reportado = sprintf("b = %s; EE = %s; texto: %s", b, ee, afirmacion),
       recalculado = sprintf("z = %s; p = %s", fmt(as.numeric(b) / as.numeric(ee), 2),
                             fmt(2 * pnorm(-abs(as.numeric(b) / as.numeric(ee))), 4)),
       intervalo_txt = sprintf("z en [%s; %s]; p en [%s; %s]", fmt(zi[1], 2),
                               fmt(zi[2], 2), fmt(pi[1], 4), fmt(pi[2], 4)),
       resultado = juzgar(zi, esperado), hallazgo = hallazgo, script = SCRIPT)
}

filas <- list()

# --- Tabla 1 (p.45) ------------------------------------------------------------
t1 <- leer_datos("tabla1.csv")
afirm_pre <- c("1" = "sin aumento antes del cambio (p.15)",
               "2" = "sin aumento antes del cambio (p.16)",
               "3" = "sin aumento antes del cambio (p.16)",
               "4" = "resultados robustos (p.16)",
               "5" = "casi idénticos al baseline (p.16)",
               "6" = "efectos cualitativamente similares (p.16)")
for (i in seq_len(nrow(t1))) {
  r <- t1[i, ]
  pre <- r$periodo == "-2"
  filas[[length(filas) + 1]] <- comprobar(
    r$coef, r$ee, if (pre) "nulo" else "no_nulo", "C-02",
    sprintf("p.45, Tabla 1, col. %s, %s", r$columna,
            if (pre) "2 years before" else "4 years after"),
    if (pre) afirm_pre[[r$columna]] else "aumento significativo tras el cambio",
    hallazgo = "A001-H05")
}

# --- Tabla A.2 (p.A.24) ----------------------------------------------------------
a2 <- leer_datos("tablaA2.csv")
for (i in seq_len(nrow(a2))) {
  r <- a2[i, ]
  filas[[length(filas) + 1]] <- comprobar(
    r$coef, r$ee, "no_nulo", "C-02",
    sprintf("p.A.24, Tabla A.2, col. %s (%s)", r$columna, r$muestra),
    "similitud con el líder contratante mayor que con otros líderes (p.20)",
    hallazgo = "A001-H11")
}

# --- Tabla A.4 (p.A.26) ----------------------------------------------------------
a4 <- leer_datos("tablaA4.csv")
for (i in seq_len(nrow(a4))) {
  r <- a4[i, ]
  ubic <- sprintf("p.A.26, Tabla A.4, panel %s, col. %s (%s, pérdidas %s), %s",
                  r$panel, r$columna, r$transicion, r$perdidas,
                  if (r$periodo == "-2") "2 years before" else "4 years after")
  if (r$periodo == "-2") {
    filas[[length(filas) + 1]] <- comprobar(
      r$coef, r$ee, "nulo", "C-02", ubic,
      "«in none of these cases do we see any effect before the relevant switch» (p.27)",
      hallazgo = "A001-H01")
  } else if (r$panel == "C") {
    filas[[length(filas) + 1]] <- comprobar(
      r$coef, r$ee, "nulo", "C-02", ubic,
      "artículos poco similares al líder: «precise zeros» (p.26)",
      hallazgo = "A001-H02")
  } else if (r$transicion %in% c("low to low", "high to high") && r$panel == "B") {
    filas[[length(filas) + 1]] <- comprobar(
      r$coef, r$ee, "nulo", "C-02", ubic,
      "sin efectos en cambios entre líderes de la misma calidad (p.26)",
      hallazgo = "A001-H01")
  } else if (r$transicion %in% c("low to high", "high to low")) {
    filas[[length(filas) + 1]] <- comprobar(
      r$coef, r$ee, "no_nulo", "C-02", ubic,
      "efecto en las citas tras el cambio (p.26)", hallazgo = "")
  }
}

escribir(do.call(rbind, filas), "COEF", SCRIPT)
