# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
ARG RELEASE_VERSION=dev
# ---- Stage 1: build the frontend ---- #
# syntax pins the dockerfile build version to a specific version so there is consitency in rebuilds. The node alpine image is also pinned to a specific version to ensure build consistency.
FROM --platform=$BUILDPLATFORM node:24.21.0-alpine@sha256:ebfe2f90462722a7a4de65e91990e97fe0d401c70e0e762c5b53302f905ec1c1 AS frontendbuilder

# Set the working directory to /build
WORKDIR /build

ENV PNPM_CACHE_FOLDER=.cache/pnpm/
ENV PUPPETEER_SKIP_DOWNLOAD=true
ENV CYPRESS_INSTALL_BINARY=0

# Copy just the package.json and lockfile to cache just the dependencies, this way we don't have to re-install all dependencies if they haven't changed
# Then copy the rest of the frontend source code and build it. A change to the rest of the front end only breaks the build cache for the second copy onwards, not the slow dependency install step.
COPY app/frontend/pnpm-lock.yaml app/frontend/package.json app/frontend/pnpm-workspace.yaml ./
RUN npm install -g corepack && corepack enable && \
    pnpm install --frozen-lockfile
COPY app/frontend/ ./
ARG RELEASE_VERSION
RUN echo "{\"VERSION\": \"${RELEASE_VERSION/-g/-}\"}" > src/version.json && pnpm run build

# ---- Stage 2: build the API ---- #
# go-1.27.x is pinned to a specific version to ensure build consistency.
FROM --platform=$BUILDPLATFORM ghcr.io/techknowlogick/xgo:go-1.27.x@sha256:7d5cab968132bf21285686bde17e902e0af080a16d08b439deb7265b276ac6f9 AS apibuilder

RUN go install github.com/magefile/mage@v1.17.2 && \
    mv /go/bin/mage /usr/local/go/bin

WORKDIR /go/src/code.vikunja.io/api
COPY /app ./
COPY --from=frontendbuilder /build/dist ./frontend/dist

ARG TARGETOS TARGETARCH TARGETVARIANT RELEASE_VERSION
ENV RELEASE_VERSION=$RELEASE_VERSION

RUN export PATH=$PATH:$GOPATH/bin && \
	mage build:clean && \
    (cd build && mage release:xgo vikunja "${TARGETOS}/${TARGETARCH}/${TARGETVARIANT}")

RUN mkdir -p /tmp && chmod 1777 /tmp && \
    mkdir -p /files 

#  ┬─┐┬ ┐┌┐┐┌┐┐┬─┐┬─┐
#  │┬┘│ │││││││├─ │┬┘
#  ┘└┘┘─┘┘└┘┘└┘┴─┘┘└┘

# The actual image
FROM scratch

WORKDIR /app/vikunja
ENTRYPOINT [ "/app/vikunja/vikunja" ]
EXPOSE 3456

COPY --from=apibuilder --chown=1000:1000 --chmod=1777 /tmp /tmp
COPY --from=apibuilder --chown=1000:1000 --chmod=700 /files /app/vikunja/files

USER 1000

ENV VIKUNJA_SERVICE_ROOTPATH=/app/vikunja/

# Mitigates CVE-2026-98432 (kernel IPv4 TCP use-after-free) by disabling MPTCP
# on Vikunja's listen sockets. Remove once host kernels are patched.
ENV GODEBUG=multipathtcp=0

COPY --from=apibuilder /build/vikunja-* vikunja
COPY --from=apibuilder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/