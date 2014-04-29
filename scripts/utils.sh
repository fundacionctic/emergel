#!/bin/bash

# this script uses rdfcat
# see https://jena.apache.org/documentation/javadoc/jena/jena/rdfcat.html

# Esta función tiene problemas con los espacios en blanco
function abspath() { 
	pushd . > /dev/null; if [ -d "$1" ]; then cd "$1"; dirs -l +0; else cd "`dirname \"$1\"`"; cur_dir=`dirs -l +0`; if [ "$cur_dir" == "/" ]; then echo "$cur_dir`basename \"$1\"`"; else echo "$cur_dir/`basename \"$1\"`"; fi; fi; popd > /dev/null; 
}

function exit_error () {
    echo "ATENCION: Script finalizado con error"
    exit 1
}

OUTPUT_FILE="salida.rdf"
OUTPUT_FILE_ISSUED="issued.rdf"

ERROR_FLAG=false