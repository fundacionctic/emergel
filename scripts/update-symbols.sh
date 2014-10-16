#!/bin/bash
#

# properties
SERVER="192.168.4.170:8080"
USER="webadmin"
APACHE_WWW="/var/www/"

# rsync -avz ../map-styles $USER@$SERVER:$APACHE_WWW
# rsync -avz -e 'ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null' --progress ../map-styles webadmin@192.168.4.170:/var/www/
rsync -avz -e 'ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null' --progress ../map-styles $USER@$SERVER:$APACHE_WWW