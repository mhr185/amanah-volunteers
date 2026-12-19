ARG RELEASE_VERSION=DEV 
FROM node:24-bookworm-slim@sha256:115c0283a4266dd3efe6c0cd3841738842d8fd66fb8b4fd2eebbaee2ff7d27b8 AS frontendbuilder
WORKDIR /build
COPY /app/frontend/pnpm-lock.yaml /app/frontend/pnpm-workspace.yaml /app/frontend/package.json ./
RUN npm install -g corepack && corepack enable && \
    pnpm install 
COPY /app/frontend /build/frontend
WORKDIR /build/frontend
RUN pnpm run build

FROM scratch AS frontendcache
COPY --from=frontendbuilder /build/frontend/dist dist

FROM golang:1.27.5-bookworm@sha256:d4287285014a0f2664e06158c254c19ac707abbdc2120e66cf6a5b6b6d29ed8f AS apibuilder
WORKDIR /app  
RUN go install github.com/magefile/mage@v1.17.2
COPY /app/go.mod /app/go.sum ./
RUN go mod download
COPY /app ./
COPY --from=frontendcache /dist /app/frontend/dist
ARG RELEASE_VERSION
ENV RELEASE_VERSION=$RELEASE_VERSION 
RUN mage build
RUN mkdir -p files 
    
FROM debian:bookworm-slim@sha256:e67eeead736ff7bbe258ef088bff683635c561b1fcfefad0806c1df4ab49ce0e AS runner
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates tzdata && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /app/vikunja
COPY --from=apibuilder --chown=1000:1000 --chmod=700 app/files /app/vikunja/files
COPY --from=apibuilder app/vikunja vikunja
ENTRYPOINT [ "/app/vikunja/vikunja" ]
EXPOSE 3456
USER 1000