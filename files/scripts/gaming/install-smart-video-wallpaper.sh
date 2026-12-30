#!/usr/bin/env bash
set -euxo pipefail

# renovate: datasource=github-releases depName=luisbocanegra/plasma-smart-video-wallpaper-reborn
SMART_VIDEO_WALLPAPER_VERSION="2.18.0"

echo "Installing Smart Video Wallpaper Reborn ${SMART_VIDEO_WALLPAPER_VERSION}..."
WALLPAPER_DIR="/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn/releases/download/v${SMART_VIDEO_WALLPAPER_VERSION}/plasma-smart-video-wallpaper-reborn-v${SMART_VIDEO_WALLPAPER_VERSION}.tar.gz" \
  -o /tmp/smart-video-wallpaper.tar.gz
mkdir -p "${WALLPAPER_DIR}"
tar -xzf /tmp/smart-video-wallpaper.tar.gz -C "${WALLPAPER_DIR}" --no-same-owner
# Upstream publishes no checksum file, so at least check that the archive
# holds the expected plugin and version.
grep -qF '"Id": "luisbocanegra.smart.video.wallpaper.reborn"' "${WALLPAPER_DIR}/metadata.json"
grep -qF "\"Version\": \"${SMART_VIDEO_WALLPAPER_VERSION}\"" "${WALLPAPER_DIR}/metadata.json"
rm -f /tmp/smart-video-wallpaper.tar.gz
