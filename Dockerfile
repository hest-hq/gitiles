# syntax=docker/dockerfile:1.7

# ---- build stage ---------------------------------------------------------
FROM gcr.io/bazel-public/bazel:7.0.1 AS build

ARG GITILES_VERSION=v1.6.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
		ca-certificates \
		git \
	&& rm -rf /var/lib/apt/lists/*

RUN git clone --recurse-submodules --depth 1 --branch "${GITILES_VERSION}" \
		https://gerrit.googlesource.com/gitiles /src

WORKDIR /src
RUN bazel build //java/com/google/gitiles/dev:dev_deploy.jar

# ---- runtime stage -------------------------------------------------------
FROM docker.io/library/eclipse-temurin:17-jre-alpine

LABEL org.opencontainers.image.title="gitiles" \
      org.opencontainers.image.description="Gitiles — simple Git repository browser" \
      org.opencontainers.image.source="https://github.com/hest-hq/gitiles" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.authors="Hest <info@hest.co>"

ENV GITILES_HOME=/opt/gitiles
WORKDIR ${GITILES_HOME}

COPY --from=build /src/bazel-bin/java/com/google/gitiles/dev/dev_deploy.jar ${GITILES_HOME}/gitiles-dev.jar
COPY --from=build /src/resources ${GITILES_HOME}/resources

COPY start.sh /usr/bin/start.sh

EXPOSE 8080
ENTRYPOINT ["/usr/bin/start.sh"]
