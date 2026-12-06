ARG JULIA_VERSION=1.10.14
ARG JULIA_GPG=64B779A570972FFF7BFC2B54EAD471E1A1F2C10A
ARG JULIA_SHA256_AMD64=6fd79bad660a4e34205da931bdd3afc6d86613a8189b76acecb26e6f06a67386
ARG JULIA_SHA256_ARM64=7bdd277c5c4a6069a35f303b0944e374908ccc9ff4cfb5df1478a047120264a8

FROM nethost/debian:13-slim@sha256:a9a90a1cd627c1878ba8d98638d545fd28533d1fe3301d1acd4277e7171d91ff AS upstream
ARG JULIA_VERSION
ARG JULIA_GPG
ARG JULIA_SHA256_AMD64
ARG JULIA_SHA256_ARM64

ENV JULIA_PATH=/usr/local/julia \
    PATH="/usr/local/julia/bin:${PATH}"

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
        amd64) \
            url="https://julialang-s3.julialang.org/bin/linux/x64/1.10/julia-${JULIA_VERSION}-linux-x86_64.tar.gz"; \
            sha256="$JULIA_SHA256_AMD64"; \
            ;; \
        arm64) \
            url="https://julialang-s3.julialang.org/bin/linux/aarch64/1.10/julia-${JULIA_VERSION}-linux-aarch64.tar.gz"; \
            sha256="$JULIA_SHA256_ARM64"; \
            ;; \
        *) \
            echo >&2 "error: current architecture ($arch) does not have a corresponding Julia binary release"; \
            exit 1; \
            ;; \
    esac; \
    curl -fL -o julia.tar.gz.asc "$url.asc"; \
    curl -fL -o julia.tar.gz "$url"; \
    echo "$sha256 *julia.tar.gz" | sha256sum --strict --check -; \
    export GNUPGHOME="$(mktemp -d)"; \
    gpg --batch --keyserver hkps://keyserver.ubuntu.com --recv-keys "$JULIA_GPG"; \
    gpg --batch --verify julia.tar.gz.asc julia.tar.gz; \
    gpgconf --kill all; \
    rm -rf "$GNUPGHOME" julia.tar.gz.asc; \
    mkdir "$JULIA_PATH"; \
    tar -xzf julia.tar.gz -C "$JULIA_PATH" --strip-components 1; \
    rm julia.tar.gz; \
    test "$(julia --version)" = "julia version $JULIA_VERSION"

FROM nethost/debian:13-base@sha256:acaaabe145cc668d2224fc18a477b9fad4998e752d9870f5cf08c428ebeaf480 AS base
COPY --from=upstream /usr/local/julia /usr/local/julia
COPY --from=upstream /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt

ENV JULIA_PATH=/usr/local/julia \
    HOME=/root \
    PATH="/usr/local/julia/bin:${PATH}"

WORKDIR /home/julia/app
USER root
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/julia/bin/julia"]

FROM nethost/debian:13-slim@sha256:a9a90a1cd627c1878ba8d98638d545fd28533d1fe3301d1acd4277e7171d91ff AS slim
COPY --from=upstream /usr/local/julia /usr/local/julia
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

ENV JULIA_PATH=/usr/local/julia \
    HOME=/root \
    PATH="/usr/local/julia/bin:${PATH}"

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /home/julia/app
USER root
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/docker-entrypoint.sh"]
CMD ["/usr/local/julia/bin/julia"]
