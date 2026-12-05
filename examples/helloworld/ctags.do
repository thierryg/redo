deps=$(find . -name '*.[ch]')
redo-ifchange $deps

if ! command -v ctags >/dev/null 2>&1; then
    echo 1>&2 "skipping code indexing; please install ctags"
    exit 0
fi
ctags -f- --exclude="output" --exclude="html" -R
