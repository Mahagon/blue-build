#!/usr/bin/env bash
set -euxo pipefail

# renovate: datasource=github-releases depName=storytold/soundcraft
SOUNDCRAFT_VERSION="0.21.0"

echo "Installing SoundCraft ${SOUNDCRAFT_VERSION}..."
SOUNDCRAFT_RPM="soundcraft-${SOUNDCRAFT_VERSION}-linux-x86_64.rpm"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/storytold/soundcraft/releases/download/v${SOUNDCRAFT_VERSION}/${SOUNDCRAFT_RPM}" \
  -o "/tmp/${SOUNDCRAFT_RPM}"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/storytold/soundcraft/releases/download/v${SOUNDCRAFT_VERSION}/SHA256SUMS.txt" \
  -o /tmp/soundcraft-SHA256SUMS.txt
(cd /tmp && grep "  ${SOUNDCRAFT_RPM}\$" soundcraft-SHA256SUMS.txt | sha256sum --check)
mkdir -p /tmp/soundcraft
rpm2cpio "/tmp/${SOUNDCRAFT_RPM}" | cpio -idm -D /tmp/soundcraft
cp -r /tmp/soundcraft/usr/. /usr/
# Unpacking skips the RPM's post-install step, which registers the file types.
update-mime-database /usr/share/mime
# The CI test runner has no update-desktop-database, the image does.
if command -v update-desktop-database >/dev/null; then
  update-desktop-database -q /usr/share/applications
fi
rm -rf "/tmp/${SOUNDCRAFT_RPM}" /tmp/soundcraft-SHA256SUMS.txt /tmp/soundcraft
