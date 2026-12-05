#!/bin/bash
exec >&2
redo-ifchange all

INSTALL_DIR=${INSTALL_DIR:-output/generic}
mkdir -p $INSTALL_DIR

files_to_copy="
   helloworld
"
cp -au $files_to_copy "$INSTALL_DIR"
