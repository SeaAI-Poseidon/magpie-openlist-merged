ARG MAGPIE_IMAGE=ghcr.io/yetone/magpie:stable
ARG OPENLIST_IMAGE=docker.io/openlistteam/openlist:latest
FROM ${MAGPIE_IMAGE} AS magpie-src
FROM ${OPENLIST_IMAGE} AS openlist-src
FROM public.ecr.aws/docker/library/node:24-bookworm-slim AS node-src
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends nginx supervisor gettext-base ca-certificates curl procps python3 && rm -rf /var/lib/apt/lists/* && rm -f /etc/nginx/sites-enabled/default
COPY --from=magpie-src /usr/local/bin/magpie /usr/local/bin/magpie
COPY --from=openlist-src /opt/openlist/openlist /usr/local/bin/openlist
COPY --from=node-src /usr/local/bin/node /usr/local/bin/node
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY supervisord.conf /etc/supervisor/supervisord.conf
COPY entrypoint.sh /entrypoint.sh
COPY patch-openlist.mjs /app/patch-openlist.mjs
COPY seed-providers.py /app/seed-providers.py
RUN chmod +x /entrypoint.sh /usr/local/bin/magpie /usr/local/bin/openlist && mkdir -p /home/container/data /tmp/nginx && chmod 777 /tmp/nginx /home/container /home/container/data
ENV APP_PORT=8000 HOME=/home/container DATA_DIR=/home/container/data MAGPIE_ADDR=127.0.0.1:13425 DO_NOT_TRACK=1 MAGPIE_NO_ACCOUNTS=1
EXPOSE 8000
RUN echo "app:x:1000:1000::/home/container:/bin/sh" >> /etc/passwd && echo "app:x:1000:" >> /etc/group
USER 1000:1000
ENTRYPOINT ["/entrypoint.sh"]
