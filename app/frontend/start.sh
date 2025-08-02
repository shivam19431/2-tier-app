#!/bin/sh

# Substitute environment variables in templates
envsubst '${BACKEND_IP}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf
envsubst '${BACKEND_IP}' < /usr/share/nginx/html/script.js.template > /usr/share/nginx/html/script.js

# Start Nginx
nginx -g 'daemon off;'
