deps=$(find . -name '*.[ch]')
redo-ifchange $deps

if ! command -v doxygen >/dev/null 2>&1; then
    echo 1>&2 "skipping documentation generation; please install doxygen"
    exit 0
fi
doxygen >doxygen.out
