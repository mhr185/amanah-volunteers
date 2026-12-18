ARG RELEASE_VERSION=DEV 
FROM golang:1.27.5-bookworm@sha256:d4287285014a0f2664e06158c254c19ac707abbdc2120e66cf6a5b6b6d29ed8f
COPY /app /app
WORKDIR /app/frontend
COPY --from=node:24-bookworm-slim@sha256:115c0283a4266dd3efe6c0cd3841738842d8fd66fb8b4fd2eebbaee2ff7d27b8 /usr/local/ /usr/local/
RUN npm install -g corepack && corepack enable && \
    pnpm install && \
    pnpm run build

WORKDIR /app
ARG RELEASE_VERSION
ENV RELEASE_VERSION=$RELEASE_VERSION   
RUN go install github.com/magefile/mage@v1.17.2 && \
   RELEASE_VERSION=${RELEASE_VERSION} mage build

RUN mkdir -p files && \
    chown 1000 files 
      
ENTRYPOINT [ "/app/vikunja" ]
EXPOSE 3456
USER 1000