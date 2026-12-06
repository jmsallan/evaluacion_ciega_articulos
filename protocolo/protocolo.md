# Protocolo de evaluación

Versión 1.0 · 2026-12-06

Este protocolo es la fuente de verdad para evaluar cada artículo. Se aplica **completo, en orden y con el mismo nivel de detalle a todos los artículos**. Si se cambia el protocolo, se sube la versión y se anota en `evaluacion.md` qué versión se usó.

---

## Principios

1. **Solo el artículo.** La evaluación usa exclusivamente el material de `articulos/<ID>/`. Nada de fuentes externas ni de conocimiento previo sobre el artículo (ver `CLAUDE.md`).
2. **Cobertura antes que caza.** Se registra lo que se comprobó, no solo lo que falló. Cada valor recalculado va a `comprobaciones.csv`, coincida o no. Sin esa cifra no se pueden comparar artículos.
3. **Redondeo primero.** Una discrepancia solo es hallazgo si no se explica por el redondeo de los valores publicados (ver *Tolerancia al redondeo*).
4. **Hechos, no intenciones.** Se describe lo observado. Las elecciones metodológicas discutibles no son errores; solo se registra lo que es objetivamente incompatible.
5. **Ningún bloque se salta.** Si un bloque no aplica, se escribe «No aplica» y el motivo.

---

## Archivos de registro

| Archivo | Contenido |
|---|---|
| `evaluacion.md` | Informe narrativo, siguiendo la plantilla; una sección por bloque |
| `comprobaciones.csv` | Todas las comprobaciones cuantitativas realizadas (coincidan o no) |
| `hallazgos.csv` | Solo las discrepancias, con el formato definido en `CLAUDE.md` |
| `datos/*.csv` | Valores transcritos del artículo, verificados contra la imagen de la página |
| `analisis/*.R` | Scripts que generan `comprobaciones.csv` a partir de `datos/` |

**Columnas de `comprobaciones.csv`:** `id`, `bloque`, `codigo`, `ubicacion`, `valor_reportado`, `valor_recalculado`, `intervalo_compatible`, `resultado` (`coincide` · `discrepa` · `no_evaluable`), `hallazgo` (ID en `hallazgos.csv` o vacío), `script`.

Si una misma discrepancia aparece en varios lugares, se registra **un solo hallazgo** con todas las ubicaciones; cada comprobación queda en `comprobaciones.csv`.

---

## Tolerancia al redondeo

Un valor publicado con *d* decimales representa el intervalo **[x − 0,5·10⁻ᵈ, x + 0,5·10⁻ᵈ]**.

- Al recalcular, se propagan los intervalos de las entradas (estadístico, gl, medias, DE) y se obtiene el intervalo compatible del resultado.
- Hay discrepancia solo si el valor publicado cae **fuera** del intervalo compatible.
- Se anotan otras explicaciones benignas antes de registrar un hallazgo: prueba unilateral frente a bilateral, corrección de continuidad o de Welch, correcciones por comparaciones múltiples declaradas, valores ajustados frente a brutos, y opciones por defecto de software habituales.

---

## Bloque 0 · Control de cegado

- [ ] **0.1** El PDF y el material suplementario no contienen avisos de retractación, corrección ni expresión de preocupación (marcas de agua, portadas, notas al pie, cabeceras). Si los contienen: **parar y avisar al usuario**.
- [ ] **0.2** `metadatos.yml` no contiene campos sobre el estado editorial.
- [ ] **0.3** Sección «Contaminación del cegado» de `evaluacion.md`: «Ninguna» o una línea indicando que el artículo resulta reconocible (sin detalles).
- [ ] **0.4** Versión del protocolo utilizada.

---

## Bloque 1 · Inventario del artículo

Antes de buscar errores, se describe el artículo en `evaluacion.md`. El inventario fija qué hay que rastrear en los bloques siguientes.

- [ ] **1.1** Pregunta de investigación e hipótesis declaradas.
- [ ] **1.2** Diseño (experimental, cuasiexperimental, transversal, longitudinal, simulación, revisión…), unidades de análisis y grupos.
- [ ] **1.3** Tamaño muestral declarado en cada sección (resumen, métodos, resultados, tablas).
- [ ] **1.4** Variables principales, instrumentos y escalas (rango, número de ítems, tipo de respuesta: entera o continua).
- [ ] **1.5** Análisis anunciados en métodos (lista numerada).
- [ ] **1.6** **Resultados clave:** las 3–5 afirmaciones del resumen y de las conclusiones, cada una con el valor numérico que la respalda y su ubicación. Son la referencia para juzgar la severidad.
- [ ] **1.7** Inventario de tablas y figuras: qué contiene cada una y qué datos se transcriben a `datos/`.
- [ ] **1.8** Material suplementario y datos disponibles.

---

## Bloque 2 · Tamaños muestrales (código `N`)

| Código | Comprobación |
|---|---|
| `N-01` | El N es el mismo, o las diferencias están justificadas, en resumen, métodos, resultados, tablas y figuras |
| `N-02` | El flujo de participantes cuadra: reclutados − excluidos − abandonos = analizados, en cada etapa y grupo |
| `N-03` | La suma de los N de los subgrupos es igual al N total (o la diferencia se explica por datos perdidos declarados) |
| `N-04` | Los gl de cada prueba son compatibles con el N y el diseño (p. ej., *t* independiente: gl = n₁ + n₂ − 2; *F* intersujetos: gl₂ = N − k; regresión: gl = N − p − 1; correlación: gl = N − 2) |
| `N-05` | El N de cada análisis es coherente con los datos perdidos declarados |
| `N-06` | Cálculo de potencia: el N declarado es coherente con los parámetros indicados |

Cuando los gl implican un N distinto del declarado, se calcula el N implícito y se registra en `comprobaciones.csv`.

---

## Bloque 3 · Aritmética y tablas (código `A`)

| Código | Comprobación |
|---|---|
| `A-01` | Los porcentajes corresponden a recuentos enteros con el denominador declarado (para cada porcentaje, ¿existe un entero *k* tal que *k*/N redondee al valor publicado?) |
| `A-02` | Los porcentajes de categorías exhaustivas suman 100 % (± redondeo) |
| `A-03` | Las sumas de filas y columnas cuadran con los totales |
| `A-04` | Los denominadores de los porcentajes son coherentes en todo el artículo |
| `A-05` | Las diferencias, razones y cambios porcentuales mencionados en el texto coinciden con los valores de las tablas |
| `A-06` | Las unidades y órdenes de magnitud son coherentes (p. ej., meses frente a años, proporción frente a porcentaje) |

---

## Bloque 4 · Estadística descriptiva (código `D`)

| Código | Comprobación |
|---|---|
| `D-01` | **GRIM:** las medias de datos enteros son posibles con el N de la celda. Granularidad = 1/(N·k), con k ítems. Solo aplica si N·k < 10ᵈ |
| `D-02` | **GRIMMER:** las DE de datos enteros son compatibles con la media y el N |
| `D-03` | **DEBIT:** la media y la DE de variables binarias son compatibles (DE ≈ √(p(1−p)·N/(N−1))) |
| `D-04` | Las medias están dentro del rango de la escala |
| `D-05` | La DE no supera el máximo posible para una escala acotada [a, b] con media m: √((m−a)(b−m)·N/(N−1)) |
| `D-06` | Las DE son positivas y verosímiles; los valores mínimo y máximo, si se publican, son compatibles con la media y la DE |
| `D-07` | Las correlaciones están en [−1, 1] y la matriz de correlaciones publicada es semidefinida positiva (autovalores ≥ 0, con tolerancia por redondeo) |
| `D-08` | Las fiabilidades (α, ω) están en un rango posible y son coherentes con el número de ítems y las correlaciones, si se publican |
| `D-09` | Los estadísticos descriptivos que aparecen en varios lugares (texto, tablas, figuras) coinciden |

Herramientas: paquete R `scrutiny` (`grim_map`, `grimmer_map`, `debit_map`).

---

## Bloque 5 · Estadística inferencial (código `I`)

| Código | Comprobación |
|---|---|
| `I-01` | **p desde el estadístico:** recalcular p a partir de *t*, *F*, χ², *z* o *r* y sus gl (estilo *statcheck*), con el intervalo de redondeo |
| `I-02` | **Decisión inconsistente:** el p recalculado cae al otro lado del α declarado. Siempre tiene severidad ≥ `importante` |
| `I-03` | Los IC son compatibles con la estimación y el error estándar (simétricos donde deben serlo; en escala logarítmica para OR, RR y HR) |
| `I-04` | Para OR, RR y HR: el EE derivado del IC reproduce el p publicado |
| `I-05` | Regresión: t = b/EE; el IC y el p son coherentes con b y EE; F global coherente con R²: F = (R²/k)/((1−R²)/(N−k−1)) |
| `I-06` | Los tamaños del efecto son coherentes con los estadísticos (d = t·√(1/n₁ + 1/n₂); η²ₚ = F·gl₁/(F·gl₁ + gl₂); r = √(t²/(t² + gl))) |
| `I-07` | χ² y pruebas exactas recalculadas a partir de las tablas de contingencia publicadas |
| `I-08` | Pruebas recalculables a partir de los descriptivos (*t* o ANOVA de un factor a partir de medias, DE y n) coinciden con el estadístico publicado |
| `I-09` | Las correcciones por comparaciones múltiples declaradas se han aplicado de forma coherente |
| `I-10` | Los p publicados son posibles (no p = 0,000 como valor exacto, no p > 1, no «p < 0,05» con un estadístico incompatible) |

Herramientas: paquete R `statcheck` como primer barrido sobre `texto/articulo.md`, **seguido siempre de una revisión manual** de las tablas, que statcheck no lee.

---

## Bloque 6 · Coherencia interna (código `C`)

| Código | Comprobación |
|---|---|
| `C-01` | El resumen coincide con los resultados (valores, dirección de los efectos, significación) |
| `C-02` | El texto de resultados coincide con las tablas y las figuras |
| `C-03` | La discusión y las conclusiones se apoyan en los resultados publicados (sin efectos no presentados ni cambios de dirección o de magnitud) |
| `C-04` | La dirección de los efectos es coherente en todo el artículo (signos, «mayor» o «menor», grupo de referencia) |
| `C-05` | Las etiquetas de grupos, condiciones y variables son coherentes (sin intercambios entre tablas) |
| `C-06` | Las referencias internas son correctas (la tabla o figura citada contiene lo que se dice) |

---

## Bloque 7 · Métodos frente a resultados (código `M`)

| Código | Comprobación |
|---|---|
| `M-01` | Cada análisis anunciado (lista 1.5) se presenta en los resultados; si no, se indica |
| `M-02` | Los análisis presentados que no se anunciaron se señalan como tales (no es un error por sí mismo; se registra con severidad `menor` o `indeterminada`) |
| `M-03` | Las variables, escalas e instrumentos de los resultados coinciden con los descritos en métodos |
| `M-04` | Los criterios de inclusión y exclusión se aplican de forma coherente con lo declarado |
| `M-05` | La prueba utilizada corresponde al diseño declarado (p. ej., pareada frente a independiente, medidas repetidas, datos anidados). Solo se registra si es objetivamente incompatible |
| `M-06` | Si el PDF incluye un registro previo o un protocolo, las hipótesis y los resultados principales coinciden con lo registrado |

---

## Bloque 8 · Figuras (código `F`)

Se trabaja sobre las imágenes de página de `texto/`. **Solo se describe lo observado**; no se emiten conclusiones sobre el origen de ninguna anomalía.

| Código | Comprobación |
|---|---|
| `F-01` | Los ejes están rotulados, con unidades y escalas coherentes con los datos |
| `F-02` | Los valores leídos en la figura son compatibles con las tablas o el texto (anotar la precisión de lectura) |
| `F-03` | Las barras de error están definidas (DE, EE, IC) y son coherentes con los descriptivos |
| `F-04` | El N indicado en la figura coincide con el de las tablas |
| `F-05` | Paneles o regiones aparentemente idénticos o muy similares entre figuras o dentro de una misma figura, cuando deberían representar condiciones distintas. Indicar paneles, regiones y transformación aparente (rotación, recorte, escala) |

---

## Bloque 9 · Material suplementario y datos (código `S`)

| Código | Comprobación |
|---|---|
| `S-01` | El material suplementario coincide con el artículo (N, valores, tablas repetidas) |
| `S-02` | Si hay datos brutos: reproducir los descriptivos y los resultados clave (lista 1.6) con un script en `analisis/` |
| `S-03` | Los datos brutos son compatibles con lo declarado (rangos, número de casos, valores perdidos, duplicados) |
| `S-04` | Si hay código: se ejecuta y reproduce los resultados publicados |

Si no hay material suplementario ni datos: «No aplica».

---

## Bloque 10 · Cierre de la evaluación

- [ ] **10.1** Todos los scripts de `analisis/` se ejecutan desde la raíz sin errores y regeneran `comprobaciones.csv`.
- [ ] **10.2** Cada fila con `resultado = discrepa` en `comprobaciones.csv` tiene un hallazgo asociado, o una explicación benigna anotada.
- [ ] **10.3** Cada hallazgo tiene ubicación, severidad, certeza y explicaciones alternativas.
- [ ] **10.4** Severidad revisada frente a los resultados clave (1.6): `critica` solo si afecta a una conclusión principal.
- [ ] **10.5** Tabla de cobertura en `evaluacion.md`: número de comprobaciones por bloque (`coincide` / `discrepa` / `no_evaluable`).
- [ ] **10.6** Síntesis de 1 a 3 párrafos: hallazgos principales y su efecto en las conclusiones, en lenguaje neutro.
- [ ] **10.7** El lenguaje cumple las reglas de `CLAUDE.md` (revisar en especial la síntesis).
- [ ] **10.8** Se entrega al usuario para revisión. El usuario crea la etiqueta `cierre-<ID>`.

---

## Historial de versiones

| Versión | Fecha | Cambios |
|---|---|---|
| 1.0 | 2026-12-06 | Versión inicial |
