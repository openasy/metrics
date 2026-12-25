# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM ghcr.io/openasy/base-build:0.1.0 AS build
ARG TARGETARCH
COPY . .
# VictoriaMetrics for the platform being built, checked against the checksum pinned in the script (ADR 0027, 0063).
RUN --mount=type=cache,target=/root/.npm node scripts/victoriametrics.ts linux "$TARGETARCH" /app/vendor \
  && openasy-build vendor/victoria-metrics

# Node runs the TypeScript sources directly; only production dependencies are copied. VictoriaMetrics is one static
# binary, so the image needs nothing else (ADR 0063).
FROM ghcr.io/openasy/base:0.1.0
COPY --from=build /out /
# SQLite and VictoriaMetrics' storage live in /data, the scrape config and the secret files of jobs in /tmp (tmpfs in
# compose), so the root filesystem can be read-only (ADR 0022).
ENV METRICS_DATA=/data
VOLUME /data
EXPOSE 8080
