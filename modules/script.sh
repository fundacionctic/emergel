#!/bin/bash
#find . -iregex '.*\(rdf\)'

# this script uses rdfcat
# see https://jena.apache.org/documentation/javadoc/jena/jena/rdfcat.html

realpath() {
  OURPWD=$PWD
  cd "$(dirname "$1")"
  LINK=$(readlink "$(basename "$1")")
  while [ "$LINK" ]; do
    cd "$(dirname "$LINK")"
    LINK=$(readlink "$(basename "$1")")
  done
  REALPATH="$PWD/$(basename "$1")"
  cd "$OURPWD"
  echo "$REALPATH"
}

# Esta función tiene problemas con los espacios en blanco
function abspath() { 
	pushd . > /dev/null; if [ -d "$1" ]; then cd "$1"; dirs -l +0; else cd "`dirname \"$1\"`"; cur_dir=`dirs -l +0`; if [ "$cur_dir" == "/" ]; then echo "$cur_dir`basename \"$1\"`"; else echo "$cur_dir/`basename \"$1\"`"; fi; fi; popd > /dev/null; 
}

############## BEGIN TABELS GENERATION ###################### 
# read all file name into an array
fileArray_tabels=($(find . -type f  ! -path "*/-PENDIENTES/*" ! -path "*/-TOBECHECKED/*" -name "*.tabels"))

# get length of an array
tLen_tabels=${#fileArray_tabels[@]}


# use for loop read all filenames
for (( i=0; i<${tLen_tabels}; i++ ));
do
  File_path_tabels=$(abspath "${fileArray_tabels[$i]}")
  File_path_rdf=$(abspath "${File_path_tabels/.tabels/.rdf}")
  
  if [ -f $File_path_rdf ]; then
	  rm -f ${File_path_rdf}
  fi
  
  File_path_tabular_data=$(abspath "${File_path_tabels/.tabels/.xls}")
  
  if [ ! -f $File_path_tabular_data ]; then
	  File_path_tabular_data=$(abspath "${File_path_tabels/.tabels/.csv}")
  fi

  if [ ! -f $File_path_tabular_data ]; then
	  File_path_tabular_data=$(abspath "${File_path_tabels/.tabels/.ods}")
  fi
  
  if [ -f $File_path_tabular_data ]; then
	  java -Xmx1024m -Dlog4j.configuration=file:"$PWD"/log4j.properties -jar tabels-core-assembly-0.6-SNAPSHOT.jar -t ${File_path_tabels} -o ${File_path_rdf} ${File_path_tabular_data}
  else
	  echo "Problem obtaining the source tabular data of the tabels program ${File_path_tabels}"
  fi
done


############## END TABELS GENERATION ###################### 



############## BEGIN RDF MERGE AND ZIP (RDFCAT) ###################### 

OUTPUT_FILE="salida.rdf"
List_of_files_xml=""
List_of_files_ttl=""
File_path=""

#borrar el fichero de salida anterior
rm -f ${OUTPUT_FILE}
rm -f ${OUTPUT_FILE}.gz

# save and change IFS 
OLDIFS=$IFS
IFS=$'\n'
 
# read all file name into an array
fileArray_xml=($(find . -type f  ! -path "*/-PENDIENTES/*" ! -path "*/-TOBECHECKED/*" -name "*.rdf"))

# read all file name into an array
fileArray_ttl=($(find . -type f  ! -path "*/-PENDIENTES/*" ! -path "*/-TOBECHECKED/*" -name "*.ttl"))
 
# restore it 
IFS=$OLDIFS
 
# get length of an array
tLen_xml=${#fileArray_xml[@]}
tLen_ttl=${#fileArray_ttl[@]}

XML_SEPARATOR="-x"
# use for loop read all filenames
for (( i=0; i<${tLen_xml}; i++ ));
do
  File_path=$(abspath "${fileArray_xml[$i]}")
  List_of_files_xml+="${XML_SEPARATOR} ${File_path} "
done

TTL_SEPARATOR="-n"

# use for loop read all filenames
for (( i=0; i<${tLen_ttl}; i++ ));
do
  File_path=$(abspath "${fileArray_ttl[$i]}")
  List_of_files_ttl+="${TTL_SEPARATOR} ${File_path} "
done

#JENA_HOME=/Users/dayures/Documents/projects/jena/apache-jena/

export LOGGING="-Dlog4j.configuration=file:"$PWD"/system-err.properties"
#export LOGGING="-Dlog4j.configuration=file:/Users/dayures/Downloads/apache-jena-2.11.1/system-err.properties"
#/Users/dayures/Downloads/apache-jena-2.11.1/bin/rdfcat -out RDF/XML -n ${List_of_files_ttl} -in RDF/XML ${List_of_files_xml} > ${OUTPUT_FILE}

$PWD/../apache-jena-2.11.1/bin/rdfcat -out RDF/XML ${List_of_files_ttl} ${List_of_files_xml} > ${OUTPUT_FILE}
gzip ${OUTPUT_FILE}

############## END RDF MERGE AND ZIP (RDFCAT) ###################### 


############## BEGIN UPLOAD EMERGEL ###################### 

# post file to server
# curl -i -v -X PUT -H "Content-Type: application/rdf+xml;charset=UTF-8"  -d @darius-hazards.rdf "http://localhost:8080/openrdf-sesame/repositories/emergel/statements?context=%3Chttp%3A%2F%2Fpurl.org%2Femergel%3E"

# properties
SERVER="http://192.168.4.170:8080"
# SERVER="http://localhost:8080"
REPOSITORY="emergel"
CONTEXT="%3Chttp%3A%2F%2Fpurl.org%2Femergel%3E"

# delete context <http://purl.org/emergel>
curl -i -v -X DELETE "$SERVER/openrdf-sesame/repositories/$REPOSITORY/statements?context=$CONTEXT"

# post file to server
curl -i -v -X POST -H "Content-Type: application/rdf+xml;charset=UTF-8"  --data-binary @$PWD/${OUTPUT_FILE}.gz "$SERVER/openrdf-sesame/repositories/$REPOSITORY/statements?context=$CONTEXT"
curl -i -v -X POST -H "Content-Type: application/rdf+xml;charset=UTF-8"  -d @$PWD/../core/emergel.owl "$SERVER/openrdf-sesame/repositories/$REPOSITORY/statements?context=$CONTEXT"

############## END UPLOAD EMERGEL ###################### 