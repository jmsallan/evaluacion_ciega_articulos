# Evaluación del artículo <ID>

| Campo | Valor |
|---|---|
| ID | <ID> |
| Versión del protocolo | 1.0 |
| Fecha de inicio | AAAA-MM-DD |
| Fecha de cierre | AAAA-MM-DD (etiqueta `cierre-<ID>`) |
| Evaluadores | |
| Material evaluado | `articulo.pdf` · suplementario: sí/no · datos brutos: sí/no · código: sí/no |

> Esta evaluación se basa exclusivamente en el contenido del artículo y de su material suplementario. Describe inconsistencias verificables y no hace afirmaciones sobre intenciones ni sobre conducta de los autores.

---

## Síntesis

<!-- Se escribe al final (10.6). Entre 1 y 3 párrafos: hallazgos principales y su efecto
     en los resultados clave, en lenguaje neutro. -->

**Resumen de hallazgos**

| Severidad | Verificado | Probable | Posible |
|---|---|---|---|
| Crítica | | | |
| Importante | | | |
| Menor | | | |
| Indeterminada | | | |

---

## 0 · Control de cegado

- [ ] 0.1 Sin avisos editoriales en el PDF ni en el material suplementario (`extraer_texto.py` sin indicios, o forzado tras revisión humana)
- [ ] 0.2 `metadatos.yml` sin campos de estado editorial
- [ ] 0.4 Versión del protocolo anotada

### Contaminación del cegado

<!-- «Ninguna», o una línea: «El artículo resulta reconocible para el evaluador». Sin detalles. -->

Ninguna.

---

## 1 · Inventario

### 1.1 Pregunta e hipótesis

### 1.2 Diseño

### 1.3 Tamaño muestral declarado

| Sección | N | Ubicación |
|---|---|---|
| Resumen | | |
| Métodos | | |
| Resultados | | |
| Tablas | | |

### 1.4 Variables e instrumentos

| Variable | Instrumento | Ítems | Rango | Tipo (entera/continua) |
|---|---|---|---|---|

### 1.5 Análisis anunciados en métodos

1.

### 1.6 Resultados clave

| # | Afirmación | Valor que la respalda | Ubicación |
|---|---|---|---|
| R1 | | | |
| R2 | | | |
| R3 | | | |

### 1.7 Tablas y figuras

| Elemento | Contenido | Transcrito a `datos/` |
|---|---|---|
| Tabla 1 | | sí/no |
| Figura 1 | | sí/no |

### 1.8 Material suplementario y datos

---

## 2 · Tamaños muestrales (N)

<!-- Para cada bloque: qué se comprobó, qué se encontró y los ID de los hallazgos.
     Si no aplica: «No aplica: <motivo>». -->

## 3 · Aritmética y tablas (A)

## 4 · Estadística descriptiva (D)

## 5 · Estadística inferencial (I)

## 6 · Coherencia interna (C)

## 7 · Métodos frente a resultados (M)

### Análisis anunciados frente a presentados

| # (1.5) | Análisis anunciado | ¿Presentado? | Ubicación |
|---|---|---|---|

## 8 · Figuras (F)

## 9 · Material suplementario y datos (S)

---

## Hallazgos

<!-- Uno por hallazgo de hallazgos.csv, en el mismo orden. -->

### <ID>-H01 · <código> · <severidad> · <certeza>

- **Ubicación:**
- **Observado:**
- **Recálculo:** `analisis/<script>.R` → valor
- **Explicaciones alternativas consideradas:**
- **Efecto en los resultados clave:** (R1…R5, o ninguno)

---

## 10 · Cierre

### Cobertura

<!-- Se genera con: Rscript herramientas/R/tabla_cobertura.R articulos/<ID>
     (sustituye lo que hay entre las marcas; no editar a mano). -->

<!-- cobertura:inicio -->
| Bloque | Comprobaciones | Coincide | Discrepa | No evaluable |
|---|---|---|---|---|
| 2 · N | | | | |
| 3 · A | | | | |
| 4 · D | | | | |
| 5 · I | | | | |
| 6 · C | | | | |
| 7 · M | | | | |
| 8 · F | | | | |
| 9 · S | | | | |
| **Total** | | | | |
<!-- cobertura:fin -->

### Lista de cierre

- [ ] 10.1 Los scripts se ejecutan desde la raíz y regeneran `comprobaciones.csv`
- [ ] 10.2 Cada `discrepa` tiene un hallazgo o una explicación benigna
- [ ] 10.3 Cada hallazgo tiene ubicación, severidad, certeza y alternativas
- [ ] 10.4 Severidad revisada frente a los resultados clave
- [ ] 10.5 Tabla de cobertura completa
- [ ] 10.6 Síntesis redactada
- [ ] 10.7 Lenguaje revisado (`CLAUDE.md`)
- [ ] 10.8 Entregada para revisión

---

## Adenda

<!-- Solo tras la etiqueta de cierre. Cada entrada con fecha y motivo. -->
