# Rebuild Qualor's Node-targeted CLI and keep the official scanner image's analyzers.
ARG QUALOR_VERSION=0.20.1@sha256:1a48a86c8660f2f58021857d7b0633258067462d9bf9f96df006c3cbde8fcce9
ARG QUALOR_SOURCE_COMMIT=b79d46fa5a5ae408cb06a0571aad2d31c31d5a51

FROM node:26.15.1-bookworm@sha256:46b1474ea201f33d5e7e48161021d9951de265d886ec0e638ebfb430ac3e84be AS cli
ARG QUALOR_SOURCE_COMMIT
WORKDIR /src
RUN apt-get update \
  && apt-get install -y --no-install-recommends git \
  && rm -rf /var/lib/apt/lists/* \
  && npm install --global pnpm@10.30.3
RUN git init \
  && git remote add origin https://github.com/qualor-dev/qualor.git \
  && git fetch --depth=1 origin "$QUALOR_SOURCE_COMMIT" \
  && git checkout --detach FETCH_HEAD \
  && test "$(git rev-parse HEAD)" = "$QUALOR_SOURCE_COMMIT"
RUN pnpm install --frozen-lockfile --filter '@qualor/cli...' \
  && pnpm --filter @qualor/cli build:node

FROM qualor/scanner:${QUALOR_VERSION} AS scanner
USER root
COPY --from=cli /src/cli/dist-node /opt/qualor/node-cli
COPY --from=cli /usr/local/bin/node /opt/qualor/node26/bin/node
RUN apt-get update \
  && apt-get install -y --no-install-recommends libatomic1 \
  && rm -rf /var/lib/apt/lists/* \
  && mv /usr/local/bin/qualor /usr/local/bin/qualor-bun \
  && printf '#!/bin/sh\nexec /opt/qualor/node26/bin/node /opt/qualor/node-cli/qualor.mjs "$@"\n' > /usr/local/bin/qualor \
  && chmod 0755 /usr/local/bin/qualor
USER node
