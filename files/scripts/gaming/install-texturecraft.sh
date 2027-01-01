#!/usr/bin/env bash
set -euxo pipefail

# renovate: datasource=github-releases depName=storytold/texturecraft
TEXTURECRAFT_VERSION="0.7.4"

echo "Installing TextureCraft ${TEXTURECRAFT_VERSION}..."
TEXTURECRAFT_RPM="texturecraft-${TEXTURECRAFT_VERSION}-linux-x86_64.rpm"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/storytold/texturecraft/releases/download/v${TEXTURECRAFT_VERSION}/${TEXTURECRAFT_RPM}" \
  -o "/tmp/${TEXTURECRAFT_RPM}"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/storytold/texturecraft/releases/download/v${TEXTURECRAFT_VERSION}/SHA256SUMS.txt" \
  -o /tmp/texturecraft-SHA256SUMS.txt
(cd /tmp && grep "  ${TEXTURECRAFT_RPM}\$" texturecraft-SHA256SUMS.txt | sha256sum --check)
mkdir -p /tmp/texturecraft
rpm2cpio "/tmp/${TEXTURECRAFT_RPM}" | cpio -idm -D /tmp/texturecraft
cp -r /tmp/texturecraft/usr/. /usr/
# Unpacking skips the RPM's post-install step, which registers the file types.
update-mime-database /usr/share/mime
# The CI test runner has no update-desktop-database, the image does.
if command -v update-desktop-database >/dev/null; then
  update-desktop-database -q /usr/share/applications
fi
rm -rf "/tmp/${TEXTURECRAFT_RPM}" /tmp/texturecraft-SHA256SUMS.txt /tmp/texturecraft
