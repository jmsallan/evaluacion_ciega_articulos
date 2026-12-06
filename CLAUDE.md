# CLAUDE.md

## Propósito

Este repositorio documenta una evaluación crítica, **ciega** y **reproducible** de artículos publicados en revistas científicas. El objetivo es detectar inconsistencias internas y errores (numéricos, estadísticos, metodológicos y de presentación) a partir únicamente del contenido de cada artículo.

Algunos artículos pueden haber sido retractados. **La evaluación se hace sin conocer ni tener en cuenta ese hecho.** Todos los artículos se evalúan con el mismo protocolo y el mismo nivel de escrutinio.

---

## Regla principal: cegado frente al estado editorial

1. **No busques, consultes ni infieras** el estado editorial de ningún artículo: retractación, expresión de preocupación, corrección, comentarios en PubPeer, Retraction Watch, Crossmark, noticias, blogs o redes sociales.
2. **No uses WebSearch, WebFetch ni comandos de red** (`curl`, `wget`, etc.) durante la evaluación. La única fuente válida es el material de `articulos/<ID>/`. (Están bloqueados en `.claude/settings.json`; no intentes rodear el bloqueo).
3. **No uses conocimiento previo** sobre la recepción del artículo, sus autores, la revista o posibles polémicas. Si reconoces el artículo o crees saber que fue retractado o cuestionado:
   - no lo uses para orientar la búsqueda de errores ni lo menciones en los hallazgos;
   - anótalo solo en la sección **«Contaminación del cegado»** de `evaluacion.md`, en una línea y sin detallar lo que crees saber;
   - sigue el protocolo exactamente igual que con cualquier otro artículo.
4. Si el PDF o el texto extraído contiene un **aviso de retractación** (marca de agua «RETRACTED», nota editorial, portada añadida…), **deja de leer y avisa al usuario** antes de continuar.
5. **No leas `desenmascarado/`** mientras quede alguna evaluación abierta (sin etiqueta de cierre).
6. **Sin sesgo de confirmación:** no busques más intensamente en unos artículos que en otros. Si un bloque del protocolo no aplica, indícalo explícitamente en lugar de saltarlo.

---

## Estructura del repositorio

```
.
├── CLAUDE.md
├── README.md                    # Descripción pública del proyecto y método
├── LICENSE                      # Código: MIT · Evaluaciones: CC BY 4.0
├── .claude/settings.json        # Bloqueo de red y de desenmascarado/
├── protocolo/
│   ├── protocolo.md             # Lista de comprobación por bloques y códigos (fuente de verdad)
│   └── plantilla_evaluacion.md
├── herramientas/                # Scripts reutilizables (extracción, GRIM, statcheck…)
│   ├── extraer_texto.py
│   └── R/
├── articulos/
│   └── A001/
│       ├── articulo.pdf         # Original; NUNCA se modifica
│       ├── suplementario/       # Material suplementario original
│       ├── metadatos.yml        # Bibliografía y licencia; SIN estado editorial
│       ├── texto/               # Texto extraído (articulo.md) e imágenes de páginas
│       ├── datos/               # Valores transcritos de tablas/figuras (CSV)
│       ├── analisis/            # Scripts de recálculo de este artículo
│       ├── comprobaciones.csv   # Todo lo comprobado, coincida o no
│       ├── hallazgos.csv        # Solo discrepancias, un hallazgo por fila
│       └── evaluacion.md        # Informe narrativo
├── resultados/                  # Agregados entre artículos (tras el cierre)
└── desenmascarado/              # Solo se crea DESPUÉS de cerrar todas las evaluaciones
    └── estado_editorial.csv
```

- Los artículos se identifican con un **ID opaco** (`A001`, `A002`…). Los nombres de carpetas y los mensajes de commit no incluyen título, DOI, autores ni revista; esos datos van en `metadatos.yml`.
- `metadatos.yml` nunca contiene campos sobre retractación, correcciones o avisos editoriales.
- **Material no publicable:** `articulo.pdf` (y cualquier PDF bajo `articulos/`), el contenido de `suplementario/` y de `texto/`, y `datos/borrador_tablas/` están en `.gitignore` y existen solo en local. Nunca los añadas con `git add -f` ni copies fragmentos extensos del artículo a archivos versionados (`evaluacion.md`, CSV, scripts): cita solo los valores y frases breves necesarios para documentar cada comprobación. Las salidas gráficas de `analisis/` se guardan en PNG o SVG (un PDF quedaría ignorado).
- `metadatos.yml` incluye `sha256` del `articulo.pdf` evaluado, para que terceros verifiquen que obtienen la misma versión.

---

## Flujo de trabajo por artículo

1. **Preparación (usuario):** coloca `articulo.pdf`, el material suplementario y `metadatos.yml` (con el `sha256` del PDF: `shasum -a 256 articulos/<ID>/articulo.pdf`). El PDF y el suplementario no se suben al repositorio.
2. **Extracción:** ejecuta `herramientas/extraer_texto.py` → `texto/articulo.md` e imágenes de página. Transcribe las tablas a `datos/*.csv`. **Comprueba cada valor transcrito contra la imagen de la página**; la extracción automática de tablas falla a menudo (columnas desplazadas, signos menos perdidos, decimales).
3. **Evaluación:** recorre `protocolo/protocolo.md` bloque a bloque y en orden.
4. **Recálculo:** todo hallazgo numérico debe tener un script en `analisis/` que lea de `datos/` y reproduzca el cálculo desde la raíz del repositorio.
5. **Registro:** cada valor recalculado va a `comprobaciones.csv` (coincida o no); cada discrepancia va a `hallazgos.csv` y se explica en `evaluacion.md`.
6. **Cierre (usuario):** revisión, commit y etiqueta `cierre-A001`. Tras la etiqueta no se modifica la evaluación; cualquier cambio posterior va en una sección **«Adenda»** fechada al final de `evaluacion.md`.
7. **Desenmascarado (usuario, al final):** solo cuando todas las evaluaciones estén cerradas se crea `desenmascarado/estado_editorial.csv` y se comparan resultados en `resultados/`.

---

## Qué revisar (resumen; el detalle está en `protocolo/protocolo.md`)

- **Coherencia de tamaños muestrales:** N en resumen, métodos, diagrama de flujo, tablas, figuras y gl.
- **Aritmética:** porcentajes frente a recuentos, sumas de filas y columnas, totales, subgrupos que no cuadran.
- **Estadística reportada:**
  - recálculo de p a partir del estadístico y los gl (estilo *statcheck*);
  - gl compatibles con N y con el diseño;
  - GRIM / GRIMMER / DEBIT para medias, DE y proporciones de datos enteros;
  - IC compatibles con la estimación y el error estándar;
  - tamaños del efecto coherentes con los estadísticos de contraste;
  - coeficientes, errores estándar, t y p coherentes en tablas de regresión.
- **Texto, tablas, figuras y resumen:** el mismo resultado con valores distintos en distintos lugares.
- **Métodos frente a resultados:** análisis anunciados y no presentados, variables o criterios de exclusión que cambian, pruebas no adecuadas al diseño.
- **Figuras:** ejes, escalas, barras de error no definidas, valores incompatibles con las tablas, paneles aparentemente repetidos. Solo se describe lo observado, sin conclusiones sobre su origen.
- **Fuera de alcance por defecto:** verificar referencias externas (requiere red). Solo se hace si el usuario lo pide de forma explícita y después del cierre.

**Tolerancia al redondeo:** antes de registrar una discrepancia numérica, comprueba si se explica por el redondeo de los valores publicados (usa intervalos de redondeo, no valores puntuales). Si se explica, no es un hallazgo.

---

## Formato de `hallazgos.csv`

| columna | contenido |
|---|---|
| `id` | `A001-H01`, `A001-H02`… |
| `ubicacion` | página, tabla, figura o sección exacta (p. ej., `p.7, Tabla 2, fila 3`) |
| `tipo` | código del protocolo (p. ej., `I-02`, `N-04`) |
| `descripcion` | hecho observado, en una frase neutra |
| `valor_reportado` | tal como aparece en el artículo |
| `valor_recalculado` | resultado del script, o vacío |
| `script` | ruta en `analisis/`, o vacío |
| `severidad` | `critica` · `importante` · `menor` · `indeterminada` |
| `certeza` | `verificado` · `probable` · `posible` |
| `explicaciones_alternativas` | errata, redondeo, opciones del software, etc. |

- **Severidad:** `critica` = afecta a la conclusión principal; `importante` = afecta a un resultado secundario o a la interpretación; `menor` = errata o presentación sin efecto en las conclusiones.
- **Certeza:** `verificado` = reproducido con un script; `probable` = muy difícil de explicar con la información disponible; `posible` = requiere datos no publicados para confirmarse.

---

## Lenguaje (repositorio público)

- Describe **hechos verificables**, nunca intenciones. No uses «fraude», «manipulación», «fabricación», «falsificación» ni «mala conducta».
- Usa «inconsistencia», «discrepancia», «no se puede reproducir», «no es compatible con».
- Cita siempre la ubicación exacta y ofrece explicaciones alternativas plausibles.
- Separa claramente lo observado (hallazgo) de lo inferido (interpretación).

---

## Convenciones técnicas

- **R** para los análisis (paquetes `statcheck`, `scrutiny`); entorno fijado con `renv`. Informes agregados en **Quarto**.
- **Python** solo para la extracción de PDF (`pymupdf`, `pdfplumber`).
- Rutas relativas a la raíz del repositorio; nada de rutas absolutas.
- **Nunca modifiques** `articulo.pdf` ni nada de `suplementario/`.
- No inventes valores: si un dato es ilegible o no se reporta, dilo.
- Declara todo supuesto (p. ej., «se asume prueba bilateral») en el script y en `evaluacion.md`.
- Commits en español con el prefijo del ID: `A003: recálculo de la Tabla 2`.
- No modifiques evaluaciones con etiqueta `cierre-*` salvo en la sección «Adenda».
