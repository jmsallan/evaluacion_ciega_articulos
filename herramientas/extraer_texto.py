#!/usr/bin/env python3
"""
Extrae el texto, las imágenes de página y un borrador de tablas de un artículo.

Uso (desde la raíz del repositorio):
    python -I herramientas/extraer_texto.py articulos/A001
    python -I herramientas/extraer_texto.py articulos/A001 --dpi 200 --sin-tablas
    python -I herramientas/extraer_texto.py articulos/A001 --forzar

Lee:
    articulos/<ID>/articulo.pdf

Escribe:
    articulos/<ID>/texto/articulo.md         texto por página, con marcas de página
    articulos/<ID>/texto/paginas/p001.png    una imagen por página
    articulos/<ID>/datos/borrador_tablas/    tablas detectadas automáticamente (CSV)
    articulos/<ID>/texto/extraccion.log      resumen de la extracción

Control de cegado:
    Antes de escribir nada, el script busca indicios de avisos editoriales
    (retractación, expresión de preocupación, etc.) en los metadatos, las
    anotaciones y el texto del PDF. Si encuentra alguno, se detiene SIN mostrar
    el texto encontrado, solo las páginas, para que una persona lo revise.
    Tras la revisión humana, se puede continuar con --forzar.

Las tablas de datos/borrador_tablas/ son un BORRADOR: deben verificarse contra
las imágenes de página antes de copiarlas a datos/.

Dependencias: pymupdf, pdfplumber (opcional, solo para tablas).
"""

import argparse
import csv
import re
import sys
from datetime import datetime
from pathlib import Path

try:
    import pymupdf as fitz
except ImportError:
    sys.exit("Falta PyMuPDF: pip install pymupdf")

# Patrones de avisos editoriales. Se buscan sin distinguir mayúsculas.
# Son deliberadamente amplios: es preferible un falso positivo revisado por una
# persona a que el texto de un aviso llegue a la evaluación.
PATRONES_AVISO = [
    r"\bretract(ed|ion|ions)?\b",
    r"\bexpression of concern\b",
    r"\beditorial (note|notice)\b",
    r"\bthis article has been withdrawn\b",
    r"\bwithdrawn article\b",
    r"\bnotice of (retraction|concern)\b",
    r"\bretractad[oa]s?\b",
    r"\bretractaci[oó]n\b",
    r"\bexpresi[oó]n de preocupaci[oó]n\b",
    r"\bretir(ado|ada) por (la )?(revista|editorial)\b",
]
REGEX_AVISO = re.compile("|".join(PATRONES_AVISO), re.IGNORECASE)


def buscar_avisos(doc):
    """Devuelve una lista de lugares (sin texto) donde aparecen indicios."""
    lugares = []

    meta = doc.metadata or {}
    for campo in ("title", "subject", "keywords"):
        if REGEX_AVISO.search(meta.get(campo) or ""):
            lugares.append(f"metadatos del PDF (campo '{campo}')")

    for i, pagina in enumerate(doc, start=1):
        if REGEX_AVISO.search(pagina.get_text("text")):
            lugares.append(f"texto de la página {i}")
        for anot in pagina.annots() or []:
            contenido = (anot.info or {}).get("content", "")
            if REGEX_AVISO.search(contenido):
                lugares.append(f"anotación en la página {i}")
    return lugares


def extraer_texto(doc, destino):
    with destino.open("w", encoding="utf-8") as f:
        f.write("<!-- Texto extraído automáticamente de articulo.pdf. "
                "Verificar valores contra las imágenes de página. -->\n\n")
        for i, pagina in enumerate(doc, start=1):
            f.write(f"\n\n## Página {i}\n\n<!-- pagina:{i} -->\n\n")
            # sort=True ordena los bloques por posición (ayuda con dos columnas)
            f.write(pagina.get_text("text", sort=True).strip())
            f.write("\n")


def renderizar_paginas(doc, carpeta, dpi):
    carpeta.mkdir(parents=True, exist_ok=True)
    for i, pagina in enumerate(doc, start=1):
        pagina.get_pixmap(dpi=dpi).save(carpeta / f"p{i:03d}.png")


def extraer_tablas(pdf, carpeta):
    try:
        import pdfplumber
    except ImportError:
        return "pdfplumber no instalado; tablas omitidas (pip install pdfplumber)"

    carpeta.mkdir(parents=True, exist_ok=True)
    n = 0
    with pdfplumber.open(pdf) as doc:
        for i, pagina in enumerate(doc.pages, start=1):
            for j, tabla in enumerate(pagina.extract_tables(), start=1):
                if not tabla or len(tabla) < 2:
                    continue
                nombre = carpeta / f"p{i:03d}_t{j}.csv"
                with nombre.open("w", newline="", encoding="utf-8") as f:
                    csv.writer(f).writerows(
                        [[(c or "").replace("\n", " ").strip() for c in fila]
                         for fila in tabla])
                n += 1
    return f"{n} tablas detectadas (borrador, verificar)"


def main():
    p = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("carpeta", help="carpeta del artículo, p. ej. articulos/A001")
    p.add_argument("--dpi", type=int, default=150,
                   help="resolución de las imágenes de página (por defecto 150)")
    p.add_argument("--sin-tablas", action="store_true",
                   help="no intentar extraer tablas")
    p.add_argument("--forzar", action="store_true",
                   help="continuar aunque se detecten indicios de aviso editorial "
                        "(solo tras revisión humana)")
    args = p.parse_args()

    carpeta = Path(args.carpeta)
    pdf = carpeta / "articulo.pdf"
    if not pdf.is_file():
        sys.exit(f"No se encuentra {pdf}")

    doc = fitz.open(pdf)

    # --- Control de cegado -------------------------------------------------
    lugares = buscar_avisos(doc)
    if lugares and not args.forzar:
        print("ALTO: posibles indicios de aviso editorial en:", file=sys.stderr)
        for lugar in lugares:
            print(f"  - {lugar}", file=sys.stderr)
        print("\nNo se ha escrito nada. Una PERSONA debe revisar el PDF.\n"
              "Si es un falso positivo (p. ej., la palabra aparece en el texto\n"
              "científico), vuelve a ejecutar con --forzar.\n"
              "Claude: no abras el PDF para comprobarlo; avisa al usuario.",
              file=sys.stderr)
        sys.exit(2)

    # --- Extracción ---------------------------------------------------------
    texto = carpeta / "texto"
    texto.mkdir(parents=True, exist_ok=True)

    extraer_texto(doc, texto / "articulo.md")
    renderizar_paginas(doc, texto / "paginas", args.dpi)
    resumen_tablas = ("omitidas (--sin-tablas)" if args.sin_tablas
                      else extraer_tablas(pdf, carpeta / "datos" / "borrador_tablas"))

    log = [
        f"fecha: {datetime.now().isoformat(timespec='seconds')}",
        f"pdf: {pdf}",
        f"paginas: {doc.page_count}",
        f"dpi: {args.dpi}",
        f"tablas: {resumen_tablas}",
        f"control_cegado: {'forzado tras revisión humana' if lugares else 'sin indicios'}",
    ]
    (texto / "extraccion.log").write_text("\n".join(log) + "\n", encoding="utf-8")
    print("\n".join(log))

    # Aviso de PDF escaneado (poco texto extraíble)
    caracteres = sum(len(pg.get_text("text")) for pg in doc)
    if caracteres < 200 * doc.page_count:
        print("\nAVISO: muy poco texto extraíble; el PDF puede ser escaneado y "
              "necesitar OCR.", file=sys.stderr)


if __name__ == "__main__":
    main()
