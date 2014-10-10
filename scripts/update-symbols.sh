#!/bin/bash
#

# properties
SERVER="http://192.168.4.170:8080"
USER="webadmin"
APACHE_WWW="/var/www/"

rsync -avz ../map-styles $USER@$SERVER:$APACHE_WWW