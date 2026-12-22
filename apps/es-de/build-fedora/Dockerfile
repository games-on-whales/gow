ARG BASE_APP_IMAGE=ghcr.io/games-on-whales/base-app:fedora

# hadolint ignore=DL3006
FROM ${BASE_APP_IMAGE}

# see: https://github.com/AppImage/AppImageKit/wiki/FUSE#docker
ENV APPIMAGE_EXTRACT_AND_RUN=1

#GitHub REST query versioning
ARG GITHUB_REST_VERSION=2022-11-28

# Downloading ES-DE AppImage.
# ES-DE moved from the GitLab read-only mirror to git.es-de.org. The GitLab
# releases API returns 403 for anonymous users, so query the Gitea API there.
# Capture, validate, then download; otherwise a transient API blip lets
# `wget -O esde.AppImage` run with no URL and produce a broken file.
RUN <<_INSTALL_ESDE
#!/bin/bash
set -e
echo "**** Downloading ESDE AppImage ****"
mkdir -p /tmp
cd /tmp
release_json=$(curl -fsSL --retry 5 --retry-all-errors --retry-delay 2 --retry-max-time 60 \
    https://git.es-de.org/api/v1/repos/application/es-de-frontend/releases)
download_url=$(echo "$release_json" | jq -r '[.[]|select(.draft|not)|select(.prerelease|not)][0].assets[]|select(.name=="ES-DE_x64.AppImage").browser_download_url' | head -n 1)
if [ -z "$download_url" ] || [ "$download_url" = "null" ]; then
    echo "es-de: no ES-DE_x64.AppImage asset in latest release" >&2
    exit 1
fi
wget --tries=5 --waitretry=2 --timeout=30 -O /Applications/esde.AppImage "$download_url"
chmod -v -R 777 /Applications/esde.AppImage
chmod -v -R a+x /Applications/esde.AppImage
_INSTALL_ESDE

RUN \
    echo "**** Preparing /media for EmulationStation ****" && \
        mkdir -pm777 /media

RUN \
    echo "**** Preparing /bioses for symlinking ****" && \
        mkdir -pm755 /bioses

RUN \
    echo "**** Preparing /ROMs for symlinking ****" && \
        mkdir -pm755 /ROMs

COPY configs/ /cfg/
COPY --chmod=777 scripts/startup.sh /etc/cont-init.d/setup-de.sh
COPY --chmod=777 scripts/startup-es.sh /opt/gow/startup-app.sh

ARG IMAGE_SOURCE
LABEL org.opencontainers.image.source=$IMAGE_SOURCE
