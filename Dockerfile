FROM debian:bookworm-slim

ARG NODE_VERSION=22.23.5
ARG NVM_VERSION=v0.41.0
ARG SBT_VERSION=1.12.15
ARG SBT_SHA256=d8c215f47b879002a030f930410d83e9d138015362411f62e294c145b9f8a931

ENV DEBIAN_FRONTEND=noninteractive \
    NVM_DIR=/usr/local/nvm \
    JAVA_HOME=/usr/lib/jvm/java-17

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
       openjdk-17-jdk-headless ca-certificates curl tar gzip git openssh-client protobuf-compiler locales build-essential python3 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Arch-independent JAVA_HOME; Java is pinned to 17
RUN ln -s "$(dirname "$(dirname "$(readlink -f "$(which java)")")")" "$JAVA_HOME" \
    && java -version 2>&1 | grep -q 'version "17\.' \
    && test -x "$JAVA_HOME/bin/javac"

# Install Node via NVM and expose it on PATH so non-interactive shells (Drone) can use it without sourcing nvm
RUN mkdir -p "$NVM_DIR" \
    && curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | PROFILE=/dev/null bash \
    && . "$NVM_DIR/nvm.sh" \
    && nvm install "$NODE_VERSION" \
    && nvm alias default "$NODE_VERSION" \
    && nvm use default \
    && ln -sf "$(dirname "$(nvm which default)")" /usr/local/node \
    && /usr/local/node/corepack enable \
    && /usr/local/node/corepack prepare yarn@1.22.22 --activate \
    && nvm cache clear

ENV PATH="/usr/local/node:/usr/local/sbt/bin:${PATH}"

RUN node --version && npm --version && yarn --version

RUN mkdir -p /usr/local/sbt \
    && curl -fsSL "https://github.com/sbt/sbt/releases/download/v${SBT_VERSION}/sbt-${SBT_VERSION}.tgz" -o /tmp/sbt.tgz \
    && printf '%s  /tmp/sbt.tgz\n' "$SBT_SHA256" | sha256sum --check --strict \
    && tar -xzf /tmp/sbt.tgz -C /usr/local --strip-components=1 \
    && rm /tmp/sbt.tgz

COPY entrypoint.sh /root/entrypoint.sh
RUN chmod u+x /root/entrypoint.sh

RUN mkdir -p /root/.sbt
COPY repositories /root/.sbt/repositories

RUN touch /etc/locale.gen \
    && sed -i 's/# en_GB.UTF-8 UTF-8/en_GB.UTF-8 UTF-8/g' /etc/locale.gen \
    && echo 'LANG=en_GB.UTF-8' > /etc/default/locale \
    && locale-gen

ENV LANGUAGE=en_GB:en
ENV GDM_LANG=en_GB.utf8
ENV LANG=en_GB.UTF-8
ENV LC_ALL=en_GB.UTF-8

ENV SBT_CREDENTIALS="/root/.ivy2/.credentials"
ENV SBT_OPTS="-Dsbt.override.build.repos=true"

ENTRYPOINT ["/root/entrypoint.sh"]
