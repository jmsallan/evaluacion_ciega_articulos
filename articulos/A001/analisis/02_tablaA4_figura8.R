#!/usr/bin/env Rscript
# =============================================================================
# 02_tablaA4_figura8.R · A001
#
# (a) Tabla A.4, panel B: compara las columnas 1-4 (citas perdidas excluidas)
#     con las columnas 5-8 (citas perdidas = 0), que según la nota de la tabla
#     usan variables de resultado distintas. Código C-05.
# (b) Figura 8 frente a la Tabla A.4: para cada valor leído en la figura se
#     comprueba con qué panel de la tabla (A o B, columnas 1-4) es compatible.
#     Código F-02.
#
# Uso (desde la raíz):  Rscript articulos/A001/analisis/02_tablaA4_figura8.R
# Lee:     datos/tablaA4.csv, datos/lecturas_figuras.csv
# Escribe: comprobaciones.csv (filas con script = este archivo)
#
# Supuestos: las lecturas de la figura tienen la precisión anotada en
# lecturas_figuras.csv (0,3 citas en la Figura 8; se leyó la imagen de la
# página a 300 ppp). Un valor leído es compatible con un valor de la tabla si
# la diferencia es menor o igual que esa precisión.
# Correspondencia de colores de la Figura 8 (leyenda): verde = high to low
# (col. 3), azul = high to high (col. 4), gris = low to high (col. 1).
# =============================================================================

source("herramientas/R/comun.R")
source("articulos/A001/analisis/_util.R")
SCRIPT <- "analisis/02_tablaA4_figura8.R"

a4 <- leer_datos("tablaA4.csv")
filas <- list()

# --- (a) Panel B: columnas 1-4 frente a 5-8 ---------------------------------------
b <- a4[a4$panel == "B", ]
for (col in 1:4) for (per in c("-2", "4")) for (campo in c("coef", "ee")) {
  v1 <- b[b$columna == col & b$periodo == per, campo]
  v2 <- b[b$columna == col + 4 & b$periodo == per, campo]
  iguales <- v1 == v2
  filas[[length(filas) + 1]] <- fila(
    "C-05",
    sprintf("p.A.26, Tabla A.4, panel B, col. %d frente a col. %d, %s, %s",
            col, col + 4, if (per == "-2") "2 years before" else "4 years after",
            if (campo == "coef") "coeficiente" else "EE"),
    reportado = sprintf("col. %d = %s; col. %d = %s", col, v1, col + 4, v2),
    recalculado = if (iguales) "valores idénticos" else "valores distintos",
    intervalo_txt = "se esperan valores distintos (variable de resultado distinta según la nota)",
    resultado = if (iguales) "discrepa" else "coincide",
    hallazgo = "A001-H03", script = SCRIPT)
}
# Control: en los paneles A y C las columnas 1-4 y 5-8 difieren.
for (p in c("A", "C")) {
  x <- a4[a4$panel == p, ]
  n_ig <- sum(x$coef[x$columna %in% 1:4] == x$coef[x$columna %in% 5:8])
  filas[[length(filas) + 1]] <- fila(
    "C-05", sprintf("p.A.26, Tabla A.4, panel %s, cols. 1-4 frente a 5-8", p),
    reportado = sprintf("8 coeficientes por bloque de columnas"),
    recalculado = sprintf("%d de 8 coeficientes idénticos", n_ig),
    intervalo_txt = "se esperan valores distintos",
    resultado = if (n_ig == 0) "coincide" else "discrepa",
    hallazgo = "A001-H03", script = SCRIPT)
}

# --- (b) Figura 8 frente a Tabla A.4 ----------------------------------------------
lf <- leer_datos("lecturas_figuras.csv")
lf <- lf[lf$figura == "Figura 8", ]
col_de <- c("high to low" = 3, "high to high" = 4, "low to high" = 1)
for (i in seq_len(nrow(lf))) {
  r <- lf[i, ]
  partes <- strsplit(r$serie, " - ")[[1]]
  panel_fig <- if (partes[1] == "Average Number") "B" else "A"   # etiqueta de la figura
  col <- col_de[[partes[2]]]
  leido <- as.numeric(r$estimacion)
  prec <- as.numeric(r$precision)
  vA <- as.numeric(a4$coef[a4$panel == "A" & a4$columna == col & a4$periodo == r$periodo])
  vB <- as.numeric(a4$coef[a4$panel == "B" & a4$columna == col & a4$periodo == r$periodo])
  esperado <- if (panel_fig == "B") vB else vA
  otro <- if (panel_fig == "B") vA else vB
  ok <- abs(leido - esperado) <= prec
  cruzado <- abs(leido - otro) <= prec
  filas[[length(filas) + 1]] <- fila(
    "F-02",
    sprintf("%s (%s, t = %s) frente a Tabla A.4, col. %d", r$ubicacion, r$serie,
            r$periodo, col),
    reportado = sprintf("figura: %s (lectura ±%s); tabla panel %s (mismo rótulo): %s; tabla panel %s: %s",
                        r$estimacion, r$precision, panel_fig, fmt(esperado, 3),
                        if (panel_fig == "B") "A" else "B", fmt(otro, 3)),
    recalculado = sprintf("|figura - mismo rótulo| = %s; |figura - otro panel| = %s",
                          fmt(abs(leido - esperado), 2), fmt(abs(leido - otro), 2)),
    intervalo_txt = sprintf("[%s; %s]", fmt(leido - prec, 2), fmt(leido + prec, 2)),
    resultado = if (ok) "coincide" else if (cruzado) "discrepa" else "no_evaluable",
    hallazgo = "A001-H04", script = SCRIPT)
}

escribir(do.call(rbind, filas), "PAN", SCRIPT)
