# Evaluación del artículo A001

| Campo | Valor |
|---|---|
| ID | A001 |
| Versión del protocolo | 1.0 |
| Fecha de inicio | 2026-12-06 |
| Fecha de cierre | 2026-12-06 (etiqueta `cierre-A001`) |
| Evaluadores | Claude (Opus 5.5), pendiente de revisión por el usuario |
| Material evaluado | `articulo.pdf` (72 páginas: portada, 45 de cuerpo con figuras y Tabla 1, y 26 de apéndice) · suplementario: no · datos brutos: no · código: no |

> Esta evaluación se basa exclusivamente en el contenido del artículo y de su material suplementario. Describe inconsistencias verificables y no hace afirmaciones sobre intenciones ni sobre conducta de los autores.

**Convenciones.** Las páginas se citan por el folio impreso en el documento (1-45 en el cuerpo y A.1-A.26 en el apéndice), no por la posición en el PDF (folio impreso + 1). Las citas textuales se limitan a lo imprescindible para localizar cada afirmación.

**Supuestos declarados** (también en la cabecera de cada script):

- Los valores publicados se tratan como intervalos de redondeo [x − 0,5·10⁻ᵈ, x + 0,5·10⁻ᵈ].
- La significación de los coeficientes se juzga con z = b/EE, contraste bilateral, distribución normal y α = 0,05. Los EE están agrupados por departamento y el número de grupos no se publica; si fuera pequeño, la distribución t daría p algo mayores.
- En los estudios de eventos, los coeficientes se miden respecto a t = −1 (normalizado a 0). Un coeficiente negativo en t = −2 indica que la variable aumentó entre t = −2 y t = −1, es decir, antes del cambio de líder.
- Los valores de las figuras se leen sobre las imágenes de página (150 ppp, y ampliadas a 300-450 ppp cuando hace falta), con la precisión anotada en `datos/lecturas_figuras.csv`. Una conclusión basada en una figura solo se acepta si se mantiene con ese margen de lectura, y su certeza es como máximo `probable`.

---

## Síntesis

El resultado principal, que la similitud entre la investigación de los profesores y la de su nuevo líder aumenta tras el cambio de líder (Tabla 1, col. 1; Figura 2), es internamente coherente: la figura y la tabla coinciden y el efecto en t = 4 es claramente distinto de cero. La ausencia de tendencia previa en esa columna no puede verificarse por completo, porque el coeficiente de t = −2 se publica con tres decimales (−0.001) y el redondeo no permite decidir su significación. En dos de las cinco especificaciones de robustez, en cambio, el coeficiente previo es negativo y significativo, mientras que el texto afirma que no hay aumento antes del cambio (A001-H05). En uno de los grupos de la Figura 4B ocurre lo mismo (A001-H06).

Las inconsistencias más relevantes se concentran en el análisis de la calidad de la investigación (sección 6 y Tabla A.4), que respalda dos afirmaciones del resumen. En la Tabla A.4: (a) 8 de los 24 coeficientes previos al cambio son significativos, aunque el texto afirma que no hay efecto previo en ningún caso (A001-H01); (b) los efectos sobre los artículos menos similares, descritos como «ceros precisos», son significativos en 4 de 8 columnas (A001-H02); (c) las columnas que deberían mostrar una variable de resultado distinta repiten exactamente los 16 valores del panel B (A001-H03); y (d) los paneles A y B aparecen intercambiados respecto a la Figura 8 (A001-H04). Ninguna de estas cuatro discrepancias invierte el signo del efecto principal de los cambios de líder de alta a baja productividad, pero impiden determinar qué estimaciones respaldan cada afirmación y debilitan las comprobaciones de validez que el texto presenta.

También hay discrepancias entre el texto y las figuras en la comparación con Singapur (A001-H07), en la interpretación del análisis de los secretarios del partido (A001-H08) y en la afirmación de que la reforma de tenure amplifica los efectos de forma significativa (A001-H09). La validación del procedimiento de identificación de profesores (Tabla A.B1) muestra recuentos que evolucionan en sentido contrario a los reales (A001-H10). El resto son inconsistencias menores de definiciones, recuentos, pies de figura y referencias internas. No se ha encontrado ninguna discrepancia que afecte al resultado principal (R1) en su especificación de referencia.

**Resumen de hallazgos**

| Severidad | Verificado | Probable | Posible |
|---|---|---|---|
| Crítica | 0 | 0 | 0 |
| Importante | 4 | 4 | 1 |
| Menor | 10 | 2 | 2 |
| Indeterminada | 2 | 0 | 0 |

---

## 0 · Control de cegado

- [x] 0.1 Sin avisos editoriales en el PDF (`extraer_texto.py`: «sin indicios»). No hay material suplementario. Durante la lectura completa del texto y de las imágenes de página no se ha visto ninguna marca, portada ni nota editorial.
- [x] 0.2 `metadatos.yml` sin campos de estado editorial. Consta como `tipo: "working paper"`; no es un campo de estado editorial, pero indica que el documento no se publicó en una revista (anotado en «Contaminación del cegado»).
- [x] 0.4 Versión del protocolo anotada (1.0).

### Contaminación del cegado

- El artículo resulta reconocible para el evaluador.
- `metadatos.yml` identifica el documento como working paper; el usuario lo indicó así al preparar los metadatos.

---

## 1 · Inventario

### 1.1 Pregunta e hipótesis

Si el nombramiento de un nuevo líder de departamento en las universidades chinas reorienta la investigación de los profesores hacia la del líder, si este efecto se debe a la presión de la carrera académica, ligada al poder político y burocrático, más que a señales sobre líneas prometedoras, y si tiene costes en la calidad de la investigación, medida por las citas.

### 1.2 Diseño

Observacional, con un diseño de estudio de eventos sobre datos de panel. La unidad de análisis es el par profesor-líder y el año, con efectos fijos de par y de año (ecuación 3, ventana l = −3…4 y l = −1 omitido). La variable de resultado es la similitud textual máxima (TF-IDF, Doc2Vec) entre los artículos del profesor en el año t y la cartera del líder. Incluye análisis de heterogeneidad, placebos (líderes de otras disciplinas o de otras universidades, investigadores premiados), una comparación con Singapur y un análisis de citas con efectos fijos de profesor y de año, según el tipo de cambio de líder por productividad.

### 1.3 Tamaño muestral declarado

| Sección | N | Ubicación |
|---|---|---|
| Resumen | 109 universidades | p. de título |
| Métodos | 109 universidades; ~7,8 departamentos por universidad; 11 disciplinas; 42.395 profesores; 5.290.503 publicaciones; 14.105 investigadores con 97.031 artículos en inglés | p.7, p.9, p.10 |
| Métodos (Singapur) | 58 transiciones / 58 líderes; 17 departamentos; 1.470 profesores; 121.365 artículos | p.11, p.A.8 |
| Resultados | 5.770 pares profesor-líder en la Universidad de Pekín (911 afectados por la reforma); 38 casos de persecución académica | p.22, p.24 |
| Tablas | Tabla 1: 292.968 observaciones (col. 4: 278.381); Tabla A.2: 207.852 y 61.947; Tabla A.1: 736.756 artículos (725.455 de profesores, 115.235 de líderes); Tabla A.4: N no publicado; Apéndice A: 787 escuelas | p.45, p.A.23-A.26, p.A.2 |

### 1.4 Variables e instrumentos

| Variable | Instrumento | Ítems | Rango | Tipo (entera/continua) |
|---|---|---|---|---|
| Similitud profesor-líder | Máximo de la similitud TF-IDF (o Doc2Vec) entre pares de resúmenes | — | [0, 1] (similitud del coseno; el texto la escribe como producto escalar) | continua |
| Citas | CNKI y Wanfang (se toma el máximo de las dos) | — | ≥ 0 | entera (por artículo); media por profesor y año: continua |
| Productividad del líder | Número de publicaciones antes del cargo | — | ≥ 0 | entera / media |
| Disenso ideológico | Clasificación de disciplinas (Wang y Kung, 2021), normalizada | — | rango 1-10 en la Figura 6 | ordinal |

### 1.5 Análisis anunciados en métodos

1. Estudio de eventos de referencia (ecuación 3) con similitud TF-IDF, ventana −3…4 (sec. 3.2).
2. Comprobación de tendencias previas (sec. 3.2).
3. Placebos con líderes de otras universidades u otras disciplinas (sec. 3.2).
4. Efecto de los cambios de líder sobre la productividad, medida como publicaciones por año (sec. 3.2).
5. Medidas alternativas de similitud, Doc2Vec (sec. 3.1, 3.2).
6. Citas como medida de calidad (sec. 2.3, anunciado en la introducción).
7. Réplica en Singapur (sec. 2.4).

### 1.6 Resultados clave

| # | Afirmación | Valor que la respalda | Ubicación |
|---|---|---|---|
| R1 | Tras el cambio de líder, y no antes, la similitud aumenta (≈7 %; 81 % de la similitud entre pares aleatorios) | Tabla 1, col. 1: t = 4: 0.0104 (0.0021); t = −2: −0.001 (0.0007) | resumen; p.15; p.45; Figura 2 |
| R2 | El efecto no se explica por señales: sin efecto de los líderes de otras universidades ni de los investigadores premiados | Figura 4A | resumen; p.17-18 |
| R3 | Más influencia de los secretarios del partido y en disciplinas que sufrieron persecución | Figura 5A (≈3 veces); Figura 6 (pendiente 0,003; p = 0,097) | resumen; p.21-23 |
| R4 | Los líderes por debajo de la mediana de productividad producen más aumento de similitud | Figura 4C | resumen; p.19 |
| R5 | Los cambios de líder de alta a baja productividad reducen las citas (−19,7 %), y el descenso se debe a los artículos más similares al nuevo líder | Tabla A.4, col. 3; Figura 8 | resumen; p.26-27 |

### 1.7 Tablas y figuras

| Elemento | Contenido | Transcrito a `datos/` |
|---|---|---|
| Tabla 1 (p.45) | Coeficientes de t = −2 y t = 4 en 6 especificaciones | sí (`tabla1.csv`) |
| Tabla A.B1 (p.A.5) | Validación del recuento de profesores (2011-2019) | sí (`tablaAB1.csv`) |
| Tabla C.2 (p.A.7) | Tres similitudes de control de la traducción | sí (`cifras_texto.csv`) |
| Tabla A.1 (p.A.23) | Estadísticos de citas por artículo | sí (`tablaA1.csv`) |
| Tabla A.2 (p.A.24) | Similitud con el líder contratante | sí (`tablaA2.csv`) |
| Tabla A.3 (p.A.25) | Ejemplos de similitud con semántica política y científica | sí (`tablaA3.csv`) |
| Tabla A.4 (p.A.26) | Efecto de los cambios de líder sobre las citas (3 paneles × 8 columnas) | sí (`tablaA4.csv`) |
| Figura 1 (p.35) | Esquema de construcción de los datos | no (sin valores) |
| Figura 2 (p.36) | Estudio de eventos de referencia | lecturas (`lecturas_figuras.csv`) |
| Figura 3 (p.37) | Placebo con líderes de otras disciplinas | no (inspección visual) |
| Figura 4 (p.38) | A: otras universidades y estrellas; B: por clasificación del departamento; C: por productividad del líder | lecturas de B |
| Figura 5 (p.40) | A: secretarios del partido; B: antes y después de la persecución | lecturas |
| Figura 6 (p.41) | Efecto por disciplina frente a disenso ideológico | lecturas (9 puntos) |
| Figura 7 (p.42) | Singapur | lecturas |
| Figura 8 (p.43) | Citas por tipo de cambio de líder | lecturas (8 valores) |
| Figura 9 (p.44) | Citas según el orden del cambio de líder | no (inspección visual) |
| Figuras A.1-A.11, A.C1, A.D1-A.D2 | Apéndice | lecturas de A.8; A.7 por inspección; resto por inspección visual |

Todos los valores transcritos de las tablas se han comprobado contra la imagen de la página. Además, un script verificó que cada valor aparece en el texto extraído de su página.

### 1.8 Material suplementario y datos

No hay material suplementario, datos brutos ni código. El «Online Appendix» forma parte del PDF (p.A.1-A.26).

---

## 2 · Tamaños muestrales (N)

- **N-01.** Recuentos de unidades: 7,8 departamentos por universidad × 109 ≈ 850, frente a 787 escuelas en el Apéndice A; además, 42.395 profesores / 62,2 por departamento ≈ 682 unidades (**A001-H23**, posible). Singapur: 58 transiciones (p.11) frente a 58 líderes en 17 departamentos (p.A.8). Las cifras son compatibles solo si se observó el inicio del mandato de los 58 líderes (no evaluable). El porcentaje de investigadores con publicaciones en inglés se analiza en el Bloque 3 (**A001-H21**).
- **N-02.** No aplica como diagrama de flujo de participantes. Los filtros de identificación de profesores se analizan en el Bloque 7 (**A001-H20**) y su validación en el Bloque 6 (**A001-H10**).
- **N-03.** No se publican los N de los subgrupos (clasificación, productividad, disciplina, antes y después de la persecución); no evaluable.
- **N-04.** No aplica: no se publican grados de libertad. Los EE están agrupados por departamento y no se publica el número de grupos.
- **N-05.** Datos perdidos: el 95,6 % de los artículos tienen citas. La Tabla A.4 presenta las dos versiones (perdidas excluidas o = 0); ver **A001-H03**. La Tabla A.4 no publica los N.
- **N-06.** No aplica: no hay cálculo de potencia.

## 3 · Aritmética y tablas (A)

- **A-01.** 14.105 investigadores = 31 % (p.9). Con los 42.395 profesores declarados resulta un 33,3 % (**A001-H21**).
- **A-03.** Diferencias de la Tabla A.3: 4 de 4 coinciden. Tabla A.1: las medias y los totales de los tres grupos (con solapamiento de 103.934 artículos) admiten una descomposición coherente; coincide.
- **A-04.** Recuentos de unidades (**A001-H23**).
- **A-05.** El p de la Figura 6 en el texto (0,0966) coincide con el de la figura (0,097). Los porcentajes del texto (7 %, 81 %, 7,6 %, 19,7 %) no pueden recalcularse porque no se publican las medias de referencia (no evaluable). Como referencia, con la media de citas de los profesores (13,7; Tabla A.1), los coeficientes de la Tabla A.4 equivaldrían al 40 % (5.488) y al −78 % (−10.754). Esto no coincide con el 7,6 % y el 19,7 % del texto, pero la media de referencia del análisis puede ser otra, por lo que no se registra como hallazgo.
- **A-06.** Nota 8: 50.279 artículos por universidad en 2018 es incompatible con el total declarado (**A001-H22**).
- **A-02.** No aplica: no hay distribuciones porcentuales de categorías exhaustivas.

## 4 · Estadística descriptiva (D)

- **D-01, D-02, D-03.** No aplica: no se publican medias de escalas enteras con N pequeño ni proporciones de variables binarias con su DE (los N son de cientos de miles).
- **D-04.** Las medias de mandato (5,8 años), profesores por departamento (62,2) y artículos por año (1,5) están dentro de los rangos declarados; coinciden.
- **D-05, D-06.** No aplica: no se publican DE. Los percentiles de la Tabla A.1 son coherentes con las medias (distribución asimétrica a la derecha).
- **D-07.** La única correlación publicada (0,75, Apéndice C.1) está en [−1, 1]. No hay matriz de correlaciones.
- **D-08.** No aplica: no hay escalas con fiabilidad.
- **D-09.** Las medias de citas del texto (p.10) coinciden con la Tabla A.1 (3 de 3).

## 5 · Estadística inferencial (I)

- **Barrido con statcheck.** No se ha ejecutado: el paquete `statcheck` no está instalado en el entorno y no puede instalarse sin red. El artículo no presenta resultados en formato APA (t, F o χ² con gl); solo coeficientes con EE y un p, así que el barrido no habría encontrado resultados. La revisión manual de las tablas se ha hecho completa.
- **I-01, I-05.** No se publican estadísticos t ni p junto a los coeficientes, solo b y EE, de modo que no hay un p publicado con el que comparar. Con z = b/EE se ha recalculado la significación de los 59 coeficientes que el texto interpreta (Tablas 1, A.2 y A.4) y se ha comparado con lo que el texto afirma. Los resultados se registran como coherencia interna (C-02) en el Bloque 6.
- **I-03.** Figura 2 frente a la Tabla 1, col. 1: el EE implícito en los IC de la figura (≈0,00214 en t = 4 y ≈0,00079 en t = −2) es compatible con la tabla (0.0021 y 0.0007); coincide.
- **I-02, I-04, I-06, I-07, I-08, I-09.** No aplica: no hay p publicados junto a estadísticos, OR, RR ni HR, tamaños del efecto estandarizados, tablas de contingencia, contrastes recalculables a partir de descriptivos ni correcciones por comparaciones múltiples declaradas.
- **I-10.** El único p publicado (0,0966) es posible.
- **Figura 6.** La recta reestimada por MCO sin ponderar con los 9 puntos leídos tiene pendiente 0,0032 y p = 0,097, igual que el recuadro de la figura; coincide.

## 6 · Coherencia interna (C)

Comprobaciones de significación frente al texto (`analisis/01_coeficientes.R`):

- **Tabla 1.** Los efectos posteriores (t = 4) son significativos en las 6 columnas, como dice el texto. En el periodo previo, las cols. 3 y 6 son significativas a pesar de que el texto afirma que no hay aumento antes del cambio; las cols. 1, 2 y 4 no pueden decidirse por el redondeo (**A001-H05**).
- **Tabla A.2.** Las cols. 1 y 3 son significativas, como afirma el texto. La col. 2 (año de contratación) es negativa y no significativa y el texto no la menciona (**A001-H11**).
- **Tabla A.4.** Periodo previo: 8 de 24 coeficientes significativos frente a «ningún efecto previo» (**A001-H01**). Panel C, t = 4: 4 de 8 coeficientes significativos frente a «precise zeros» (**A001-H02**). Cambios entre líderes de igual calidad (panel B, t = 4): 4 de 4 no significativos, como dice el texto. Cambios entre líderes de distinta calidad (paneles A y B, t = 4): 8 de 8 significativos, como dice el texto.
- **Figura 4B.** Tendencia previa significativa en el grupo 10-40 % (**A001-H06**).
- **Figura 5A.** La razón entre secretarios y directores es ≈3,7 en t = 4 y ≈4,2 de media, frente a «about three times»; se acepta como aproximación. La restricción de la muestra contradice la interpretación (**A001-H08**).
- **Figura 5B.** Tras la persecución, las estimaciones puntuales son mayores, como dice el texto. Sus IC incluyen el 0 en los 5 periodos posteriores, y las estimaciones de antes de la persecución son negativas, a diferencia del efecto de referencia. El texto no presenta el resultado como significativo y no se registra como hallazgo. Sin el tamaño ni la composición de cada submuestra no puede valorarse por qué la estimación de antes de la persecución difiere en signo de la de referencia.
- **Figura 7.** Singapur (**A001-H07**).
- **Figura A.8 frente a la introducción.** (**A001-H09**).
- **Tabla A.B1 frente a «performs well».** (**A001-H10**).
- **Apéndice C.2.** El criterio 1 no se cumple de forma literal (**A001-H25**); el criterio 2 se cumple.
- **C-01.** El resumen coincide con los resultados en la dirección de los efectos. La afirmación de que el descenso de citas «se debe» a los artículos más similares está matizada por A001-H02 y A001-H04. La afirmación sobre las disciplinas perseguidas se apoya en p = 0,097.
- **C-02, C-05.** Definiciones y rótulos: ventana de la col. 4 (**A001-H12**), año t en la cartera (**A001-H24**), número de disciplinas (**A001-H13**), series de la Figura 4A (**A001-H14**), grupos de clasificación (**A001-H15**), definición de productividad del líder (**A001-H16**), panel B de la Tabla A.4 repetido (**A001-H03**).
- **C-03.** La conclusión habla de «menos productivos» (**A001-H18**); interpretación del análisis de secretarios del partido (**A001-H08**).
- **C-04.** No se han encontrado inversiones de signo entre el texto, las tablas y las figuras, salvo en lo descrito en A001-H07.
- **C-06.** Referencias y pies de figura (**A001-H17**). También el intercambio de paneles entre la Tabla A.4 y la Figura 8 (**A001-H04**, Bloque 8).

## 7 · Métodos frente a resultados (M)

### Análisis anunciados frente a presentados

| # (1.5) | Análisis anunciado | ¿Presentado? | Ubicación |
|---|---|---|---|
| 1 | Estudio de eventos de referencia | sí | Figura 2; Tabla 1, col. 1 |
| 2 | Tendencias previas | sí | Figura 2; Tabla 1 (ver A001-H05) |
| 3 | Placebos | sí | Figuras 3 y 4A |
| 4 | Productividad tras el cambio | sí | Figura A.2 |
| 5 | Similitud Doc2Vec | sí | Tabla 1, cols. 2-3; Figura A.3 |
| 6 | Citas | sí | Figuras 8 y 9; Tabla A.4 |
| 7 | Singapur | sí | Figura 7 |

- **M-01.** Todos los análisis anunciados se presentan. Varios se presentan solo en figuras, sin tabla con coeficientes ni N (Figuras 3, 4, 5, 7, 9, A.2-A.11).
- **M-02.** Análisis presentados que no se anunciaron en métodos: contratación (sec. 4.3; Tabla A.2), reforma de tenure, persecuciones, semántica política frente a científica y efectos acumulados (secciones 5-6). Están motivados en la introducción. No es un error; se deja constancia.
- **M-03.** Criterio de número mínimo de artículos (**A001-H20**); ventana de publicaciones del líder (**A001-H12**, **A001-H24**).
- **M-04.** No evaluable sin datos: los criterios de inclusión (departamentos activos de 1990 a 2019, más de 3 años de publicaciones) no pueden contrastarse con los N, que no se publican por análisis.
- **M-05.** Las especificaciones corresponden al diseño declarado. Las variaciones de efectos fijos están declaradas (Tabla 1, col. 6; sec. 6). No se registra ninguna incompatibilidad objetiva.
- **M-06.** No aplica: no hay registro previo.

## 8 · Figuras (F)

- **F-01.** Los ejes están rotulados en todas las figuras. Hay periodo t = −4 en figuras cuya ecuación empieza en l = −3 (**A001-H19**). La etiqueta del eje vertical de la Figura 6 está cortada («…at Period»). Los pies de las Figuras A.8 y 9 no corresponden a sus ejes (**A001-H17**).
- **F-02.** La Figura 2 coincide con la Tabla 1, col. 1. La Figura 8 coincide con la Tabla A.4 solo si se intercambian los paneles A y B (**A001-H04**). La Figura A.7 coincide con la Figura 6 en las 9 disciplinas comunes (inspección visual). La Figura 6 se ha reproducido (pendiente y p).
- **F-03.** Las barras de error se definen como IC del 95 % en todas las figuras de estimaciones.
- **F-04.** No aplica: las figuras no indican N, salvo la Figura 6 (tamaño de los puntos), que no puede contrastarse con ninguna tabla.
- **F-05.** No se observan paneles ni regiones idénticos o muy similares que deban representar condiciones distintas. En la Figura 3 y en el panel A de la Figura 4, la serie de referencia reproduce la Figura 2, como declaran los pies.

## 9 · Material suplementario y datos (S)

No aplica: no hay material suplementario, datos brutos ni código.

---

## Hallazgos

### A001-H01 · C-02 · importante · verificado

- **Ubicación:** p.A.26, Tabla A.4, filas «2 years before»; p.43, Figura 8; frente a p.27.
- **Observado:** el texto dice que en ningún caso hay efecto antes del cambio de líder. Sin embargo, 8 de los 24 coeficientes de t = −2 tienen |z| entre 1,99 y 2,92 (p bilateral entre 0,0035 y 0,047). Por ejemplo, panel A, col. 3: −4.838 (1.657), y panel B, col. 3: −3.319 (1.523). En la Figura 8 se ven las mismas tendencias previas: high to low, t = −2, IC ≈ [−8,1; −1,6].
- **Recálculo:** `analisis/01_coeficientes.R` → z por coeficiente con intervalos de redondeo.
- **Explicaciones alternativas consideradas:** con 24 contrastes se esperan ~1,2 rechazos por azar y se observan 8. Si el número de grupos para los EE agrupados fuera pequeño, los p serían algo mayores. El texto puede apoyarse en una lectura informal de la figura.
- **Efecto en los resultados clave:** R5 (validez del diseño de citas).

### A001-H02 · C-02 · importante · verificado

- **Ubicación:** p.A.26, Tabla A.4, panel C, t = 4; frente a p.26-27, p.29 y resumen.
- **Observado:** el texto describe como «precise zeros» los efectos sobre los artículos menos similares al líder, pero 4 de 8 coeficientes son significativos: col. 2 −1.493 (0.538), col. 3 −2.776 (0.942), col. 4 0.787 (0.34) y col. 7 −6.674 (1.593).
- **Recálculo:** `analisis/01_coeficientes.R` → z = −2,78; −2,95; 2,28 a 2,35; −4,19.
- **Explicaciones alternativas consideradas:** los efectos del panel C son de menor magnitud que los del panel A, lo que es compatible con que el efecto se concentre en los artículos más similares, pero no con que sea nulo en los demás. Ver A001-H04.
- **Efecto en los resultados clave:** R5 (afirmación del resumen sobre los artículos más similares).

### A001-H03 · C-05 · importante · probable

- **Ubicación:** p.A.26, Tabla A.4, panel B, cols. 5-8 frente a 1-4.
- **Observado:** los 16 valores, coeficientes y EE, son idénticos entre las dos versiones de la variable de resultado. En los paneles A y C las dos versiones difieren en todos los coeficientes.
- **Recálculo:** `analisis/02_tablaA4_figura8.R` → 16 de 16 idénticos; paneles A y C: 0 de 8.
- **Explicaciones alternativas consideradas:** error al componer la tabla, o una construcción de la media que no dependa de las citas perdidas, lo que contradice la nota de la tabla.
- **Efecto en los resultados clave:** R5. La robustez a las citas perdidas que el texto atribuye a las cols. 5-8 (p.26) no puede verificarse para la media de citas.

### A001-H04 · F-02 · importante · probable

- **Ubicación:** p.A.26, Tabla A.4, paneles A y B, frente a p.43, Figura 8, filas 1 y 2.
- **Observado:** la fila de la figura rotulada «Average Number of Citations» reproduce los valores del panel A de la tabla («max similarity»), y la rotulada «max similarity» reproduce los del panel B («Average»). Por ejemplo, high to low, t = −2: figura ≈ −4,9 frente a −4.838 (panel A) y −3.319 (panel B).
- **Recálculo:** `analisis/02_tablaA4_figura8.R` → 7 de 8 lecturas solo son compatibles con el panel del rótulo contrario; la octava está en el límite de la precisión de lectura.
- **Explicaciones alternativas consideradas:** error de rotulado en la tabla o en la figura; no puede saberse cuál de las dos es correcta.
- **Efecto en los resultados clave:** R5. Si los rótulos de la tabla son los erróneos, la descomposición «media de citas» frente a «artículos más similares» del texto se apoya en las estimaciones cambiadas.

### A001-H05 · C-02 · importante · verificado

- **Ubicación:** p.45, Tabla 1, fila «2 years before», frente a p.15-16 y resumen.
- **Observado:** el coeficiente de t = −2 es negativo y significativo en la col. 3, −0.0013 (0.0005), y en la col. 6, −0.0084 (0.0023): la similitud aumenta entre t = −2 y t = −1, antes del cambio. En las cols. 1, 2 y 4 el redondeo no permite decidir; la col. 1 se publica con tres decimales.
- **Recálculo:** `analisis/01_coeficientes.R` → col. 3: z en [−3,00; −2,27]; col. 6: z en [−3,76; −3,55].
- **Explicaciones alternativas consideradas:** contraste normal frente a t con pocos grupos; la magnitud previa es pequeña respecto a la posterior (col. 6: 0,0084 frente a 0,0491).
- **Efecto en los resultados clave:** R1 (afirmación «and not before» del resumen) en las especificaciones de robustez; no en la de referencia, que no es decidible por el redondeo.

### A001-H06 · C-02 · importante · probable

- **Ubicación:** p.38, Figura 4, panel B (grupo 10-40 %, t = −3), frente a p.19.
- **Observado:** IC ≈ [−0,0092; −0,0009], por debajo de cero, frente a «no statistically significant pre-trends for any of the three groups».
- **Recálculo:** `analisis/04_figuras.R` (lectura a 450 ppp, ±0,0003).
- **Explicaciones alternativas consideradas:** extremo cercano a cero; rechazos por azar con muchos contrastes.
- **Efecto en los resultados clave:** resultado secundario (heterogeneidad por clasificación del departamento).

### A001-H07 · C-02 · importante · probable

- **Ubicación:** p.42, Figura 7, frente a p.25.
- **Observado:** el texto afirma que las estimaciones de Singapur son negativas y de magnitud sustancialmente menor que en China. En la figura, t = 0 (≈0,0035) y t = 4 (≈0,009) son positivas, y |t = 3| ≈ 0,033 es mayor que el efecto en China (0,0104).
- **Recálculo:** `analisis/04_figuras.R`.
- **Explicaciones alternativas consideradas:** IC muy amplios (≈ ±0,07), compatibles tanto con 0 como con el efecto de China; el texto puede describir la mayoría de los periodos.
- **Efecto en los resultados clave:** resultado secundario (comparación internacional, mencionada en la introducción).

### A001-H08 · C-03 · importante · verificado

- **Ubicación:** p.40, pie de la Figura 5, frente a p.21.
- **Observado:** la muestra de secretarios del partido se restringe a los que superan la mediana de productividad de los directores, pero el resultado se interpreta como coherente con que los líderes con menos méritos académicos influyen más.
- **Recálculo:** no procede (comparación textual; `analisis/05_coherencia_textual.R`).
- **Explicaciones alternativas consideradas:** «credenciales académicas» puede no equivaler a productividad.
- **Efecto en los resultados clave:** R3 (interpretación).

### A001-H09 · C-01 · importante · posible

- **Ubicación:** p.3 y p.22, frente a p.A.19, Figura A.8.
- **Observado:** la introducción afirma que los efectos se amplifican «significativamente» tras la reforma de tenure. No se publica el contraste de la diferencia, y los IC del grupo afectado incluyen el 0 en los 5 periodos posteriores.
- **Recálculo:** `analisis/04_figuras.R`.
- **Explicaciones alternativas consideradas:** el contraste de la interacción podría ser significativo aunque los IC se solapen; se necesitaría ese contraste.
- **Efecto en los resultados clave:** resultado secundario.

### A001-H10 · C-02 · indeterminada · verificado

- **Ubicación:** p.A.5, Tabla A.B1, frente a p.9.
- **Observado:** la razón entre profesores identificados y reales va de 0,52 a 2,17, y las dos series tienen una correlación de −0,98 en 2011-2019, frente a «performs well».
- **Recálculo:** `analisis/03_aritmetica.R`.
- **Explicaciones alternativas consideradas:** el filtro excluye por construcción a los profesores recientes; validación con una sola facultad.
- **Efecto en los resultados clave:** indeterminado. Afecta a la definición de la muestra de todos los análisis, pero no se sabe en qué medida.

### A001-H11 · C-02 · indeterminada · verificado

- **Ubicación:** p.A.24, Tabla A.2, col. 2, frente a p.20.
- **Observado:** en el año de contratación, la similitud con el líder contratante no es mayor que con otros líderes: −0.00226 (0.00197), z = −1,15. El texto no menciona esta columna.
- **Recálculo:** `analisis/01_coeficientes.R`.
- **Explicaciones alternativas consideradas:** las cols. 1 y 3 mezclan la selección en la contratación con la convergencia posterior; la col. 2 tiene menos observaciones.
- **Efecto en los resultados clave:** resultado secundario (contratación).

### A001-H12 a A001-H25 · menores

| ID | Código | Certeza | Observado (resumen) | Script |
|---|---|---|---|---|
| H12 | C-02 | verificado | Col. 4 de la Tabla 1: «past 5 years» en el texto (p.16) frente a [−3, −1] y «past 3 years» en la tabla | `05_coherencia_textual.R` |
| H13 | C-05 | verificado | 11 disciplinas (texto) frente a 10 (Figura A.7) y 9 (Figura 6) | `05_coherencia_textual.R` |
| H14 | C-05 | verificado | Figura 4A: título, pie y texto describen series y marcadores que no coinciden con la leyenda | `05_coherencia_textual.R` |
| H15 | C-05 | verificado | Grupos 10/40/70 % frente a «below the 50th percentile»; dos criterios de clasificación | `05_coherencia_textual.R` |
| H16 | C-05 | verificado | Productividad del líder: mediana frente a media; toda la producción previa frente a 3 años; grupo de referencia distinto | `05_coherencia_textual.R` |
| H17 | C-06 | verificado | «Appendix Figure 9»; pies de las Figuras A.8 y 9 que no corresponden a sus ejes | `05_coherencia_textual.R` |
| H18 | C-03 | verificado | La conclusión dice «less productive»; el resultado es sobre citas y la Figura A.2 no muestra cambio de productividad | `05_coherencia_textual.R` |
| H19 | F-01 | verificado | Estimaciones en t = −4 en figuras cuya ecuación empieza en l = −3 | `05_coherencia_textual.R` |
| H20 | M-03 | verificado | «more than 5 papers» (p.9) frente a «5 or more papers» (p.A.5) | `05_coherencia_textual.R` |
| H21 | A-01 | probable | 14.105 = 31 %; con 42.395 profesores es el 33,3 % | `03_aritmetica.R` |
| H22 | A-06 | probable | 50.279 artículos por universidad en 2018 × 109 > total de 1990-2019 | `03_aritmetica.R` |
| H23 | A-04 | posible | 7,8 × 109 ≈ 850 departamentos frente a 787 escuelas; 42.395 / 62,2 ≈ 682 | `03_aritmetica.R` |
| H24 | C-02 | posible | Cartera del líder «hasta t inclusive» (p.13) frente a ventana [−∞, −1] (Tabla 1) | `05_coherencia_textual.R` |
| H25 | C-02 | verificado | Criterio «1 = Sim(P1eng, P1zh)» frente a 0,98896 | `03_aritmetica.R` |

El detalle (valores, explicaciones alternativas y efecto) está en `hallazgos.csv`. Ninguno de estos hallazgos afecta a los resultados clave R1-R5 más allá de la claridad de su presentación. A001-H13 afecta a qué disciplinas sustentan la Figura 6 (R3).

---

## 10 · Cierre

### Cobertura

<!-- Se genera con: Rscript herramientas/R/tabla_cobertura.R articulos/A001
     (sustituye lo que hay entre las marcas; no editar a mano). -->

<!-- cobertura:inicio -->
<!-- Generado por herramientas/R/tabla_cobertura.R a partir de comprobaciones.csv (140 filas). No editar a mano. -->

| Bloque | Comprobaciones | Coincide | Discrepa | No evaluable |
|---|---|---|---|---|
| 2 · N | 1 | 0 | 0 | 1 |
| 3 · A | 14 | 6 | 4 | 4 |
| 4 · D | 6 | 6 | 0 | 0 |
| 5 · I | 0 | 0 | 0 | 0 |
| 6 · C | 106 | 48 | 54 | 4 |
| 7 · M | 1 | 0 | 1 | 0 |
| 8 · F | 12 | 3 | 8 | 1 |
| 9 · S | 0 | 0 | 0 | 0 |
| **Total** | **140** | **63** | **67** | **10** |

**Por código**

| Código | Comprobaciones | Coincide | Discrepa | No evaluable |
|---|---|---|---|---|
| `A-01` | 1 | 0 | 1 | 0 |
| `A-03` | 5 | 5 | 0 | 0 |
| `A-04` | 2 | 0 | 2 | 0 |
| `A-05` | 5 | 1 | 0 | 4 |
| `A-06` | 1 | 0 | 1 | 0 |
| `C-01` | 1 | 0 | 0 | 1 |
| `C-02` | 71 | 46 | 22 | 3 |
| `C-03` | 2 | 0 | 2 | 0 |
| `C-05` | 29 | 2 | 27 | 0 |
| `C-06` | 3 | 0 | 3 | 0 |
| `D-04` | 3 | 3 | 0 | 0 |
| `D-09` | 3 | 3 | 0 | 0 |
| `F-01` | 1 | 0 | 1 | 0 |
| `F-02` | 11 | 3 | 7 | 1 |
| `M-03` | 1 | 0 | 1 | 0 |
| `N-01` | 1 | 0 | 0 | 1 |

<!-- cobertura:fin -->

### Lista de cierre

- [x] 10.1 Los scripts se ejecutan desde la raíz y regeneran `comprobaciones.csv` (`Rscript articulos/A001/analisis/00_ejecutar_todo.R`)
- [x] 10.2 Cada `discrepa` tiene un hallazgo o una explicación benigna
- [x] 10.3 Cada hallazgo tiene ubicación, severidad, certeza y alternativas
- [x] 10.4 Severidad revisada frente a los resultados clave
- [x] 10.5 Tabla de cobertura completa
- [x] 10.6 Síntesis redactada
- [x] 10.7 Lenguaje revisado (`CLAUDE.md`)
- [x] 10.8 Entregada para revisión

---

## Adenda

<!-- Solo tras la etiqueta de cierre. Cada entrada con fecha y motivo. -->
