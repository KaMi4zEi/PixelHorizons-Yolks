ARG NODE_VERSION=24
FROM node:${NODE_VERSION}-trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends bash build-essential ca-certificates git iproute2 python3 tini tzdata && rm -rf /var/lib/apt/lists/*
COPY scripts/update-npm.cjs /tmp/update-npm.cjs
RUN node /tmp/update-npm.cjs && rm /tmp/update-npm.cjs
ENV USER=container HOME=/home/container
WORKDIR /home/container
STOPSIGNAL SIGINT
COPY --chmod=755 images/nodejs/entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/usr/bin/tini","-g","--"]
CMD ["/entrypoint.sh"]
