#!/bin/bash

# post file to derver
curl -i -v -X PUT -H "Content-Type: application/rdf+xml;charset=UTF-8"  --data-binary @$PWD/salida.rdf.gz "http://192.168.4.170:8080/openrdf-sesame/repositories/foo/statements?context=%3Chttp%3A%2F%2Fpurl.org%2Femergel%3E"
curl -i -v -X PUT -H "Content-Type: application/rdf+xml;charset=UTF-8"  -d @$PWD/../core/emergel.owl "http://192.168.4.170:8080/openrdf-sesame/repositories/foo/statements?context=%3Chttp%3A%2F%2Fpurl.org%2Femergel%3E"
