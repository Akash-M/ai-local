FROM node:22-bookworm-slim

ENV NODE_OPTIONS=--use-openssl-ca \
    NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt

WORKDIR /workspace

RUN apt-get update \
    && apt-get install --yes --no-install-recommends ca-certificates git openssh-client \
    && rm -rf /var/lib/apt/lists/*

COPY certs/ /usr/local/share/ca-certificates/local/
RUN update-ca-certificates

RUN npm config set cafile /etc/ssl/certs/ca-certificates.crt \
    && npm install --global opencode-ai

EXPOSE 4090

CMD ["opencode", "web", "--hostname", "0.0.0.0", "--port", "4090", "--pure"]