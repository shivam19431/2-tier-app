FROM nginx:alpine

RUN apk add --no-cache gettext

# Copy templates
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY script.js.template /usr/share/nginx/html/script.js.template
COPY . /usr/share/nginx/html/

# Add startup script
COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 80

CMD ["/start.sh"]
