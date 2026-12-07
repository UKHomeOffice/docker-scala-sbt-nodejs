# docker-scala-sbt-nodejs
  

Enables build of ScalaJS apps.

This has:
- sbt (1.12.15, `SBT_VERSION` and matching `SBT_SHA256` build args)
- OpenJDK 17
- Node.js 22.23.5 installed via NVM (`NODE_VERSION` build arg; pinned release) with npm
- yarn

### Usage

This image is to be used to build your scalaJS apps. Below in an example of how you would do this in drone.

Contents of .drone.yml:
```
  build:
    commands:
       - "/root/entrypoint.sh 'sbt clean update assembly'"
    image: quay.io/ukhomeofficedigital/docker-scala-sbt-nodejs:latest
    environment:
      - ARTIFACTORY_USERNAME=username
    secrets:
      - ARTIFACTORY_PASSWORD
    when:
      event:
        - push
        - pull_request

```
This build script expects ARTIFACTORY_PASSWORD to be set as a secret in Drone.
