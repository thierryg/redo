# Makefile - build the English PDF of the redo article.
#
#   make          docs/redo.pdf
#   make clean    remove build intermediates

DOC_MD  := docs/redo.md
DOC_PDF := docs/redo.pdf
EXAMPLES := $(wildcard examples/helloworld/*)

.PHONY: all pdf clean

all: pdf

pdf: $(DOC_PDF)

$(DOC_PDF): $(DOC_MD) docs/style.css docs/build-pdf.sh $(EXAMPLES)
	docs/build-pdf.sh $(DOC_MD) $@

clean:
	rm -rf docs/build
