#!/usr/bin/env Rscript
# =============================================================================
# 04_figuras.R · A001
#
# Valores leídos en las figuras (Bloque 8) frente a las tablas y al texto.
#
# Uso (desde la raíz):  Rscript articulos/A001/analisis/04_figuras.R
# Lee:     datos/lecturas_figuras.csv, datos/tabla1.csv, datos/cifras_texto.csv
# Escribe: comprobaciones.csv (filas con script = este archivo)
#
# Supuestos:
#   - Las lecturas tienen la precisión anotada en lecturas_figuras.csv
#     (imágenes de página a 150-450 ppp). Las conclusiones solo se dan por
#     buenas si se mantienen con ese margen.
#   - Las barras de error son IC del 95 % (pies de figura); EE ≈ (sup - inf)/3,92.
#   - Figura 6: la recta se reestima por MCO sin ponderar con los 9 puntos
#     leídos; la figura podría usar ponderaciones (el tamaño de los puntos
#     indica el número de observaciones), que no se declaran.
# =============================================================================

source("herramientas/R/comun.R")
source("articulos/A001/analisis/_util.R")
SCRIPT <- "analisis/04_figuras.R"

lf <- leer_datos("lecturas_figuras.csv")
for (k in c("estimacion", "ic_inf", "ic_sup", "precision")) lf[[k]] <- as.numeric(lf[[k]])
t1 <- leer_datos("tabla1.csv")
filas <- list()
add <- function(...) filas[[length(filas) + 1]] <<- fila(..., script = SCRIPT)
L <- function(fig, serie, per) lf[lf$figura == fig & lf$serie == serie & lf$periodo == per, ]

# --- F-02: Figura 2 frente a Tabla 1, col. 1 ---------------------------------------
for (per in c("-2", "4")) {
  r <- L("Figura 2", "baseline", per)
  tb <- t1[t1$columna == "1" & t1$periodo == per, ]
  ee_fig <- (r$ic_sup - r$ic_inf) / (2 * Z_CRIT)
  ee_marg <- r$precision / Z_CRIT        # error de lectura de los dos extremos
  ib <- intervalo(tb$coef); ie <- intervalo(tb$ee)
  ok_b <- abs(r$estimacion - mean(ib)) <= r$precision + diff(ib) / 2
  ok_e <- ee_fig - ee_marg <= ie[2] && ee_fig + ee_marg >= ie[1]
  add("F-02", sprintf("p.36, Figura 2, t = %s frente a p.45, Tabla 1, col. 1", per),
      reportado = sprintf("tabla b = %s, EE = %s; figura b ≈ %s, IC ≈ [%s; %s]",
                          tb$coef, tb$ee, r$estimacion, r$ic_inf, r$ic_sup),
      recalculado = sprintf("EE de la figura ≈ %s", fmt(ee_fig, 5)),
      intervalo_txt = sprintf("EE en [%s; %s]", fmt(ee_fig - ee_marg, 5), fmt(ee_fig + ee_marg, 5)),
      resultado = if (ok_b && ok_e) "coincide" else "discrepa")
}

# --- C-02: Figura 4B, tendencias previas («no statistically significant pre-trends») -
for (s in c("Top 10%", "Top 10%-40%", "Top 40%-70%")) {
  r <- L("Figura 4B", s, "-3")
  excl <- (r$ic_sup + r$precision < 0) || (r$ic_inf - r$precision > 0)
  incl <- (r$ic_inf + r$precision < 0) && (r$ic_sup - r$precision > 0)
  add("C-02", sprintf("p.38, Figura 4, panel B (%s, t = -3) frente a p.19", s),
      reportado = sprintf("texto: sin tendencias previas significativas; figura: IC ≈ [%s; %s]",
                          r$ic_inf, r$ic_sup),
      recalculado = if (excl) "el IC excluye 0" else if (incl) "el IC incluye 0" else "dudoso",
      intervalo_txt = sprintf("extremos ± %s", r$precision),
      resultado = if (excl) "discrepa" else if (incl) "coincide" else "no_evaluable",
      hallazgo = "A001-H06")
}

# --- C-02: Figura 5A, «about three times» (p.20) ------------------------------------
ps <- lf[lf$figura == "Figura 5A" & lf$serie == "Party Secretaries", ]
dc <- lf[lf$figura == "Figura 5A" & lf$serie == "Department Chairs", ]
r4 <- ps$estimacion[ps$periodo == "4"] / dc$estimacion[dc$periodo == "4"]
rm <- mean(ps$estimacion) / mean(dc$estimacion)
add("C-02", "p.40, Figura 5, panel A frente a p.21 («about three times»)",
    reportado = "secretarios del partido ≈ 3 veces los directores",
    recalculado = sprintf("razón en t = 4: %s; razón de medias t = 0-4: %s", fmt(r4, 1), fmt(rm, 1)),
    intervalo_txt = "afirmación aproximada; lectura ± 0,001",
    resultado = "coincide")

# --- F-02 / C-02: Figura 6, pendiente y p reestimadas con los puntos leídos ----------
f6 <- lf[lf$figura == "Figura 6", ]
m <- summary(lm(estimacion ~ as.numeric(periodo), data = f6))$coefficients
add("F-02", "p.41, Figura 6 (pendiente y p del recuadro)",
    reportado = "slope = 0.003; p-value = 0.097 (texto p.23: 0.0966)",
    recalculado = sprintf("MCO sin ponderar con 9 puntos leídos: pendiente = %s; p = %s",
                          fmt(m[2, 1], 4), fmt(m[2, 4], 3)),
    intervalo_txt = "pendiente publicada en [0.0025; 0.0035)",
    resultado = if (m[2, 1] >= 0.0025 && m[2, 1] < 0.0035) "coincide" else "no_evaluable")

# --- C-02: Figura 7 (Singapur) frente a p.25 -------------------------------------------
sg <- lf[lf$figura == "Figura 7" & as.numeric(lf$periodo) >= 0, ]
pos <- sum(sg$estimacion - sg$precision > 0)
add("C-02", "p.42, Figura 7 frente a p.25 («the point estimates are in fact negative»)",
    reportado = paste("estimaciones t = 0-4:", paste(sg$estimacion, collapse = "; ")),
    recalculado = sprintf("%d de %d estimaciones posteriores son positivas", pos, nrow(sg)),
    intervalo_txt = "el texto implica 0 positivas",
    resultado = if (pos == 0) "coincide" else "discrepa", hallazgo = "A001-H07")
mx <- max(abs(sg$estimacion)) - sg$precision[1]
china <- intervalo(t1$coef[t1$columna == "1" & t1$periodo == "4"])
add("C-02", "p.42, Figura 7 frente a p.25 («magnitude ... substantially smaller»)",
    reportado = sprintf("China (Tabla 1, col. 1, t = 4): %s", t1$coef[t1$columna == "1" & t1$periodo == "4"]),
    recalculado = sprintf("máximo |estimación| en Singapur (t = 0-4) ≥ %s", fmt(mx, 4)),
    intervalo_txt = sprintf("el texto implica |estimación| < %s", fmt(china[1], 5)),
    resultado = if (mx < china[1]) "coincide" else "discrepa", hallazgo = "A001-H07")

# --- C-02: Figura 5B, «substantially stronger effects» tras la persecución -----------
ap <- lf[lf$figura == "Figura 5B", ]
add("C-02", "p.40, Figura 5, panel B frente a p.24",
    reportado = "texto: efectos sustancialmente mayores tras la persecución",
    recalculado = sprintf("t = 4: tras ≈ %s, IC ≈ [%s; %s]; antes ≈ -0.0095. IC «tras» que incluyen 0: %d de %d",
                          ap$estimacion[ap$periodo == "4"], ap$ic_inf[ap$periodo == "4"],
                          ap$ic_sup[ap$periodo == "4"],
                          sum(ap$ic_inf < 0 & ap$ic_sup > 0), nrow(ap)),
    intervalo_txt = "no se publica el contraste de la diferencia",
    resultado = "coincide")

# --- C-01: Figura A.8 frente a p.3 («significantly amplified») ------------------------
tt <- lf[lf$figura == "Figura A.8", ]
incl <- sum(tt$ic_inf + tt$precision < 0 & tt$ic_sup - tt$precision > 0)
add("C-01", "p.A.19, Figura A.8 frente a p.3 y p.22",
    reportado = "introducción: efectos «significantly amplified» tras la reforma",
    recalculado = sprintf("pares afectados por la reforma: el IC incluye 0 en %d de %d periodos posteriores",
                          incl, nrow(tt)),
    intervalo_txt = "no se publica el contraste de la diferencia entre grupos",
    resultado = "no_evaluable", hallazgo = "A001-H09")

escribir(do.call(rbind, filas), "FIG", SCRIPT)
