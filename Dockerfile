# Stage 1: wrap the page fragment in a full HTML document
FROM alpine:3.20 AS build
WORKDIR /src
COPY rt-scheduler.html .
RUN { \
      printf '<!doctype html>\n<html lang="en">\n<head>\n'; \
      printf '<meta charset="utf-8">\n'; \
      printf '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n'; \
      printf '<style>body{margin:0}img{max-width:100%%}[hidden]{display:none!important}</style>\n'; \
      printf '</head>\n<body>\n'; \
      cat rt-scheduler.html; \
      printf '\n</body>\n</html>\n'; \
    } > index.html

# Stage 2: serve it with nginx
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/index.html /usr/share/nginx/html/index.html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://localhost/ >/dev/null || exit 1
