#!/usr/bin/env Rscript
# =============================================================================
# 03_aritmetica.R · A001
#
# Comprobaciones aritméticas y de tamaños (Bloques 2, 3, 4 y 6) con las cifras
# del texto y de las Tablas A.1, A.3 y A.B1.
#
# Uso (desde la raíz):  Rscript articulos/A001/analisis/03_aritmetica.R
# Lee:     datos/cifras_texto.csv, datos/tablaA1.csv, datos/tablaA3.csv,
#          datos/tablaAB1.csv
# Escribe: comprobaciones.csv (filas con script = este archivo)
#
# Supuestos:
#   - Los valores publicados se tratan como intervalos de redondeo.
#   - Nota 8 (p.10): «158 papers on average in 1991 to about 50,279 papers in
#     2018» se lee, como dice el texto, por universidad; se contrasta con el
#     total de 5.290.503 publicaciones de las 109 universidades en 1990-2019.
#   - Tabla A.1: los conjuntos «Faculty only» y «Leaders only» pueden
#     solaparse (artículos con coautoría); se comprueba que las medias y los
#     totales admiten una descomposición con medias no negativas.
# =============================================================================

source("herramientas/R/comun.R")
source("articulos/A001/analisis/_util.R")
SCRIPT <- "analisis/03_aritmetica.R"

cx <- leer_datos("cifras_texto.csv")
v <- function(k) cx$valor[cx$clave == k]
n <- function(k) as.numeric(v(k))
u <- function(k) cx$ubicacion[cx$clave == k]
filas <- list()
add <- function(...) filas[[length(filas) + 1]] <<- fila(..., script = SCRIPT)

# --- A-01: 14.105 investigadores = 31 % de los profesores ---------------------
pct <- 100 * n("investigadores_con_articulos_ingles") / n("profesores_activos")
den <- n("investigadores_con_articulos_ingles") / (c(31.5, 30.5) / 100)
add("A-01", paste(u("porcentaje_investigadores_ingles"), "frente a", u("profesores_activos")),
    reportado = "14,105 scholars (31%); 42,395 profesores activos",
    recalculado = sprintf("14105/42395 = %s %%", fmt(pct, 2)),
    intervalo_txt = sprintf("31 %% exige un denominador en [%s; %s]",
                            fmt(den[1], 0), fmt(den[2], 0)),
    resultado = if (pct >= 30.5 && pct < 31.5) "coincide" else "discrepa",
    hallazgo = "A001-H21")

# --- A-06: nota 8, artículos por universidad y año -----------------------------
tot_2018 <- n("articulos_por_universidad_2018") * n("universidades")
add("A-06", paste(u("articulos_por_universidad_2018"), "frente a", u("publicaciones_totales")),
    reportado = "50,279 artículos por universidad en 2018; 5,290,503 publicaciones en total (1990-2019)",
    recalculado = sprintf("50279 × 109 = %s (solo en 2018)", format(tot_2018, big.mark = ",")),
    intervalo_txt = "el total de un año no puede superar el total de 30 años (5,290,503)",
    resultado = if (tot_2018 <= n("publicaciones_totales")) "coincide" else "discrepa",
    hallazgo = "A001-H22")

# --- A-04 / N-01: número de unidades académicas --------------------------------
idep <- intervalo(v("departamentos_por_universidad")) * n("universidades")
add("A-04", paste(u("departamentos_por_universidad"), "frente a", u("escuelas_apendice_A")),
    reportado = "7.8 departamentos por universidad × 109; 787 escuelas (Apéndice A)",
    recalculado = sprintf("7.8 × 109 = %s", fmt(7.8 * 109, 1)),
    intervalo_txt = sprintf("[%s; %s]", fmt(idep[1], 2), fmt(idep[2], 2)),
    resultado = if (787 >= idep[1] && 787 <= idep[2]) "coincide" else "discrepa",
    hallazgo = "A001-H23")
iprof <- n("profesores_activos") / rev(intervalo(v("profesores_por_departamento_media")))
add("A-04", paste(u("profesores_por_departamento_media"), "frente a", u("escuelas_apendice_A")),
    reportado = "42,395 profesores; 62.2 profesores por departamento",
    recalculado = sprintf("42395 / 62.2 = %s unidades implícitas", fmt(42395 / 62.2, 1)),
    intervalo_txt = sprintf("[%s; %s] frente a 777-787 escuelas o ~850 departamentos",
                            fmt(iprof[1], 1), fmt(iprof[2], 1)),
    resultado = if (all(iprof < 777)) "discrepa" else "coincide",
    hallazgo = "A001-H23")

# --- D-04: medias dentro de los rangos declarados -------------------------------
for (k in list(c("mandato_medio_anios", "mandato_min_anios", "mandato_max_anios"),
               c("profesores_por_departamento_media", "profesores_por_departamento_min",
                 "profesores_por_departamento_max"),
               c("articulos_por_anio_media", "articulos_por_anio_min", "articulos_por_anio_max"))) {
  ok <- n(k[1]) >= n(k[2]) && n(k[1]) <= n(k[3])
  add("D-04", u(k[1]), reportado = sprintf("media %s; rango %s-%s", v(k[1]), v(k[2]), v(k[3])),
      recalculado = if (ok) "media dentro del rango" else "media fuera del rango",
      intervalo_txt = sprintf("[%s; %s]", v(k[2]), v(k[3])),
      resultado = if (ok) "coincide" else "discrepa")
}

# --- D-09: medias de citas en el texto y en la Tabla A.1 -------------------------
a1 <- leer_datos("tablaA1.csv")
pares <- c(todos = "citas_media_todos", profesores = "citas_media_profesores",
           lideres = "citas_media_lideres")
for (g in names(pares)) {
  ok <- a1$media[a1$grupo == g] == v(pares[[g]])
  add("D-09", sprintf("%s frente a p.A.23, Tabla A.1 (%s)", u(pares[[g]]), g),
      reportado = sprintf("texto %s; tabla %s", v(pares[[g]]), a1$media[a1$grupo == g]),
      recalculado = if (ok) "iguales" else "distintos", intervalo_txt = "",
      resultado = if (ok) "coincide" else "discrepa")
}

# --- A-03: descomposición de la Tabla A.1 ----------------------------------------
N <- setNames(as.numeric(a1$total_articulos), a1$grupo)
solape <- N[["profesores"]] + N[["lideres"]] - N[["todos"]]
solo_lid <- N[["lideres"]] - solape
S <- function(g) intervalo(a1$media[a1$grupo == g]) * N[[g]]
S_solo_lid <- c(S("todos")[1] - S("profesores")[2], S("todos")[2] - S("profesores")[1])
m_solo_lid <- S_solo_lid / solo_lid
m_solape <- c(S("lideres")[1] - S_solo_lid[2], S("lideres")[2] - S_solo_lid[1]) / solape
ok <- m_solo_lid[2] >= 0 && m_solape[2] >= 0
add("A-03", "p.A.23, Tabla A.1 (totales y medias)",
    reportado = "N: 736,756 / 725,455 / 115,235; medias 13.9 / 13.7 / 18.2",
    recalculado = sprintf("solape %s artículos; solo líderes %s; media solo líderes en [%s; %s]; media solape en [%s; %s]",
                          format(solape, big.mark = ","), format(solo_lid, big.mark = ","),
                          fmt(m_solo_lid[1], 1), fmt(m_solo_lid[2], 1),
                          fmt(m_solape[1], 1), fmt(m_solape[2], 1)),
    intervalo_txt = "se exige que ambas medias puedan ser >= 0",
    resultado = if (ok) "coincide" else "discrepa")

# --- A-03: diferencias de la Tabla A.3 --------------------------------------------
a3 <- leer_datos("tablaA3.csv")
for (i in seq_len(nrow(a3))) {
  d <- as.numeric(a3$peoples_daily[i]) - as.numeric(a3$chinese_wiki[i])
  ok <- abs(d - as.numeric(a3$diferencia[i])) <= 1e-6 + 1e-12
  add("A-03", sprintf("p.A.25, Tabla A.3, fila %s", a3$fila[i]),
      reportado = sprintf("%s - %s = %s", a3$peoples_daily[i], a3$chinese_wiki[i], a3$diferencia[i]),
      recalculado = fmt(d, 6), intervalo_txt = "± 1e-6",
      resultado = if (ok) "coincide" else "discrepa")
}

# --- C-02: validación de la Tabla A.B1 frente a «performs well» (p.9) -------------
ab <- leer_datos("tablaAB1.csv")
real <- as.numeric(ab$profesores_reales); filt <- as.numeric(ab$profesores_tras_filtro)
razon <- filt / real
add("C-02", "p.A.5, Tabla A.B1 frente a p.9 («performs well»)",
    reportado = "reales 24-44; tras el filtro 23-52 (2011-2019)",
    recalculado = sprintf("razón filtro/real entre %s y %s; correlación real-filtro r = %s",
                          fmt(min(razon), 2), fmt(max(razon), 2), fmt(cor(real, filt), 2)),
    intervalo_txt = "un procedimiento que reproduce la plantilla daría razón ~1 y r > 0",
    resultado = "discrepa", hallazgo = "A001-H10")

# --- C-02: criterio del Apéndice C.2 ----------------------------------------------
add("C-02", u("similitud_P1eng_P1zh"),
    reportado = "criterio 1: «1 = Sim(P1eng, P1zh)»; valor publicado 0.988960176",
    recalculado = "0.988960176 != 1", intervalo_txt = "1",
    resultado = "discrepa", hallazgo = "A001-H25")
ok <- n("similitud_P1eng_P1zh") > n("similitud_P2eng_P1zh") &&
  n("similitud_P2eng_P1zh") > n("similitud_P3eng_P1zh")
add("C-02", u("similitud_P2eng_P1zh"),
    reportado = "criterio 2: Sim(P1) > Sim(P2) > Sim(P3)",
    recalculado = "0.98896 > 0.98096 > 0.97154", intervalo_txt = "",
    resultado = if (ok) "coincide" else "discrepa")

# --- A-05: p de la Figura 6 en el texto y en la figura -------------------------
ip <- intervalo(v("p_valor_figura6_grafico"))
ok <- n("p_valor_figura6_texto") >= ip[1] && n("p_valor_figura6_texto") < ip[2]
add("A-05", paste(u("p_valor_figura6_texto"), "frente a", u("p_valor_figura6_grafico")),
    reportado = "texto 0.0966; figura 0.097", recalculado = "0.0966 redondea a 0.097",
    intervalo_txt = sprintf("[%s; %s)", fmt(ip[1], 4), fmt(ip[2], 4)),
    resultado = if (ok) "coincide" else "discrepa")

# --- N-01: Singapur, transiciones frente a líderes --------------------------------
add("N-01", paste(u("singapur_transiciones"), "frente a", u("singapur_lideres")),
    reportado = "58 transiciones (p.11); 58 líderes de 17 departamentos (p.A.8)",
    recalculado = "58 transiciones exigen observar el inicio del mandato de los 58 líderes",
    intervalo_txt = "entre 41 (58 - 17) y 58 según cuántos mandatos empezaran antes de 2000",
    resultado = "no_evaluable")

# --- Porcentajes no recalculables (falta el denominador) ---------------------------
for (k in c("aumento_similitud_pct", "aumento_vs_pares_aleatorios_pct",
            "aumento_citas_low_to_high_pct", "descenso_citas_high_to_low_pct")) {
  add("A-05", u(k), reportado = sprintf("%s %%", v(k)),
      recalculado = "no recalculable: no se publica la media de referencia",
      intervalo_txt = "", resultado = "no_evaluable")
}

escribir(do.call(rbind, filas), "ARI", SCRIPT)
