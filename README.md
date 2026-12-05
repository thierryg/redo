# Discovering the redo Build System (English translation)

This is a US English technical translation of the French article
*« A la découverte du système de build redo »* by Thierry GAYET
(February 2014, 14 pages). It is published as a Markdown source plus a script
that turns the source into a PDF.

## Layout

| Path | Contents |
|---|---|
| `docs/redo.md` | Source of the document (Markdown, pandoc dialect) |
| `docs/redo.pdf` | Generated English PDF |
| `docs/fr/redo.fr.pdf` | Original French PDF |
| `docs/build-pdf.sh` | Markdown to PDF conversion script |
| `docs/style.css` | Print stylesheet used by the script |
| `examples/helloworld/` | Example files from the article (`main.c`, `.do` scripts, Makefile wrapper, ARM environment script) |
| `Makefile` | `make` builds the PDF, `make clean` removes intermediates |

## Building the PDF

```sh
make                  # or: docs/build-pdf.sh docs/redo.md docs/redo.pdf
```

Requirements: `pandoc` (>= 2.19), and either Google Chrome / Chromium or
WeasyPrint (`PDF_ENGINE=weasyprint make` to force it). DejaVu fonts are
recommended.

Lines of the form `<!-- include-code: LANG PATH -->` in `docs/redo.md` are
replaced at build time with the contents of the matching file under
`examples/`, so the listings in the PDF always match the example files.

## Trying the example

The example needs a redo implementation, such as
[apenwarr/redo](https://github.com/apenwarr/redo):

```sh
cd examples/helloworld
export CC=gcc
redo            # builds helloworld through all.do
./helloworld
redo clean
```
