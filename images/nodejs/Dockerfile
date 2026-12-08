ARG NODE_VERSION=24
FROM node:${NODE_VERSION}-trixie-slim
RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends bash build-essential ca-certificates git iproute2 python3 tini tzdata && rm -rf /var/lib/apt/lists/*
COPY scripts/update-npm.cjs /tmp/update-npm.cjs
RUN node /tmp/update-npm.cjs && rm /tmp/update-npm.cjs
RUN npm install --global --no-audit --no-fund typescript@5.9.3 ts-node@10.9.2 "@types/node@$(node -p 'process.versions.node.split(".")[0]')"
ENV USER=container HOME=/home/container
WORKDIR /home/container
STOPSIGNAL SIGINT
COPY --chmod=755 images/nodejs/entrypoint.sh /entrypoint.sh
COPY --chmod=755 scripts/git-pull.sh /usr/local/bin/pixelhorizons-git-pull
ENTRYPOINT ["/usr/bin/tini","-g","--"]
CMD ["/entrypoint.sh"]
