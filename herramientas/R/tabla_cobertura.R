#!/usr/bin/env Rscript
# =============================================================================
# tabla_cobertura.R
#
# Punto 10.5 del protocolo: genera la tabla de cobertura (comprobaciones por
# bloque y por código, con coincide / discrepa / no_evaluable) a partir de
# comprobaciones.csv, y la escribe en evaluacion.md.
#
# Uso (desde la raíz del repositorio):
#   Rscript herramientas/R/tabla_cobertura.R articulos/A001
#   Rscript herramientas/R/tabla_cobertura.R articulos/A001 --solo-mostrar
#
# Lee     articulos/<ID>/comprobaciones.csv
# Escribe articulos/<ID>/evaluacion.md, sustituyendo lo que haya entre
#           <!-- cobertura:inicio -->  y  <!-- cobertura:fin -->
#         Si no existen las marcas (o con --solo-mostrar), solo imprime la tabla.
#
# Además avisa de:
#   - filas con un «resultado» no válido;
#   - filas «discrepa» sin hallazgo asignado (punto 10.2: necesitan un hallazgo
#     o una explicación benigna anotada en evaluacion.md);
#   - hallazgos citados en comprobaciones.csv que no están en hallazgos.csv.
# =============================================================================

source("herramientas/R/comun.R")

BLOQUES <- c("2" = "2 · N", "3" = "3 · A", "4" = "4 · D", "5" = "5 · I",
             "6" = "6 · C", "7" = "7 · M", "8" = "8 · F", "9" = "9 · S")
MARCA_INI <- "<!-- cobertura:inicio -->"
MARCA_FIN <- "<!-- cobertura:fin -->"

args <- commandArgs(trailingOnly = TRUE)
opciones <- grep("^--", args, value = TRUE)
posicionales <- setdiff(args, opciones)
if (length(posicionales) != 1) {
  stop("Uso: Rscript herramientas/R/tabla_cobertura.R articulos/<ID> [--solo-mostrar]")
}
carpeta <- sub("/+$", "", posicionales[1])
solo_mostrar <- "--solo-mostrar" %in% opciones

ruta_comp <- file.path(carpeta, "comprobaciones.csv")
if (!file.exists(ruta_comp)) stop("No existe ", ruta_comp)
comp <- leer_comprobaciones(ruta_comp)

# --- Validación --------------------------------------------------------------

avisos <- character(0)
invalidos <- which(!comp$resultado %in% RESULTADOS_VALIDOS)
if (length(invalidos)) {
  avisos <- c(avisos, sprintf("Resultado no válido en %s: «%s»",
                              comp$id[invalidos], comp$resultado[invalidos]))
}
fuera <- setdiff(unique(comp$bloque), names(BLOQUES))
if (length(fuera)) {
  avisos <- c(avisos, paste0("Bloques no reconocidos (se cuentan aparte): ",
                             paste(fuera, collapse = ", ")))
}
sin_hallazgo <- comp$id[comp$resultado == "discrepa" & comp$hallazgo == ""]
if (length(sin_hallazgo)) {
  avisos <- c(avisos, paste0(
    "«discrepa» sin hallazgo asignado (10.2: hallazgo o explicación benigna): ",
    paste(sin_hallazgo, collapse = ", ")))
}
ruta_hall <- file.path(carpeta, "hallazgos.csv")
citados <- unique(unlist(strsplit(comp$hallazgo[comp$hallazgo != ""], "[;, ]+")))
if (length(citados)) {
  existentes <- if (file.exists(ruta_hall))
    read.csv(ruta_hall, colClasses = "character", fileEncoding = "UTF-8")$id else character(0)
  huerfanos <- setdiff(citados, existentes)
  if (length(huerfanos)) {
    avisos <- c(avisos, paste0("Hallazgos citados que no están en hallazgos.csv: ",
                               paste(huerfanos, collapse = ", ")))
  }
}

# --- Tablas ------------------------------------------------------------------

contar <- function(r) c(length(r), sum(r == "coincide"), sum(r == "discrepa"),
                        sum(r == "no_evaluable"))
fila_md <- function(etiqueta, cuentas) {
  paste0("| ", etiqueta, " | ", paste(cuentas, collapse = " | "), " |")
}
cabecera <- function(primera) c(
  paste0("| ", primera, " | Comprobaciones | Coincide | Discrepa | No evaluable |"),
  "|---|---|---|---|---|")

# Por bloque: todos los bloques 2–9, aunque tengan 0 (un 0 también informa).
fuera <- sort(fuera)
etiquetas <- c(BLOQUES, setNames(sprintf("%s · ?", fuera), fuera))
t_bloque <- c(cabecera("Bloque"),
              vapply(names(etiquetas), function(b)
                fila_md(etiquetas[[b]], contar(comp$resultado[comp$bloque == b])),
                character(1)),
              fila_md("**Total**", sprintf("**%d**", contar(comp$resultado))))

# Por código: solo los códigos con alguna comprobación.
codigos <- sort(unique(comp$codigo))
t_codigo <- c(cabecera("Código"),
              vapply(codigos, function(cd)
                fila_md(paste0("`", cd, "`"), contar(comp$resultado[comp$codigo == cd])),
                character(1)))

bloque_md <- c(
  MARCA_INI,
  sprintf("<!-- Generado por herramientas/R/tabla_cobertura.R a partir de comprobaciones.csv (%d filas). No editar a mano. -->",
          nrow(comp)),
  "",
  t_bloque,
  "",
  "**Por código**",
  "",
  if (length(codigos)) t_codigo else "Sin comprobaciones registradas.",
  "",
  MARCA_FIN)

# --- Salida ------------------------------------------------------------------

ruta_eval <- file.path(carpeta, "evaluacion.md")
escrito <- FALSE
if (!solo_mostrar && file.exists(ruta_eval)) {
  ev <- readLines(ruta_eval, encoding = "UTF-8", warn = FALSE)
  ini <- which(trimws(ev) == MARCA_INI); fin <- which(trimws(ev) == MARCA_FIN)
  if (length(ini) == 1 && length(fin) == 1 && ini < fin) {
    ev <- c(ev[seq_len(ini - 1)], bloque_md, ev[-seq_len(fin)])
    con <- file(ruta_eval, open = "w", encoding = "UTF-8")
    writeLines(ev, con); close(con)
    escrito <- TRUE
  } else {
    avisos <- c(avisos, paste0("evaluacion.md no tiene una pareja de marcas ",
                               MARCA_INI, " / ", MARCA_FIN, ": no se modifica"))
  }
}

cat(paste(t_bloque, collapse = "\n"), "\n\n", sep = "")
if (escrito) cat("Tabla escrita en ", ruta_eval, "\n", sep = "")
if (length(avisos)) {
  cat("\nAVISOS\n", paste0("  - ", avisos, collapse = "\n"), "\n", sep = "")
}
