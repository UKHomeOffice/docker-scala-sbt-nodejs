#!/bin/bash
set -euo pipefail

node_version=$(node --version)
if [ "$node_version" != "v22.23.5" ]; then
    printf 'Expected Node.js v22.23.5, got %s\n' "$node_version" >&2
    exit 1
fi
printf '%s\n' "$node_version"
npm --version
yarn --version
java -version 2>&1 | grep 'version "17\.'
javac -version 2>&1 | grep '^javac 17\.'
test -x "$JAVA_HOME/bin/javac"

mkdir -p /tmp/sbt-smoke/project
cd /tmp/sbt-smoke
printf 'sbt.version=%s\n' "$(sbt --script-version)" > project/build.properties

# Test real sbt startup without requiring private Artifactory credentials.
printf '[repositories]\n  local\n  maven-central: https://repo.maven.apache.org/maven2/\n' > repositories
sbt --batch -Dsbt.override.build.repos=true -Dsbt.repository.config="$PWD/repositories" 'show sbtVersion'
