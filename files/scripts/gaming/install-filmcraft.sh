#!/usr/bin/env bash
set -euxo pipefail

# renovate: datasource=github-releases depName=storytold/filmcraft
FILMCRAFT_VERSION="0.21.1"

echo "Installing FilmCraft ${FILMCRAFT_VERSION}..."
FILMCRAFT_RPM="filmcraft-${FILMCRAFT_VERSION}-linux-x86_64.rpm"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/storytold/filmcraft/releases/download/v${FILMCRAFT_VERSION}/${FILMCRAFT_RPM}" \
  -o "/tmp/${FILMCRAFT_RPM}"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/storytold/filmcraft/releases/download/v${FILMCRAFT_VERSION}/SHA256SUMS.txt" \
  -o /tmp/filmcraft-SHA256SUMS.txt
(cd /tmp && grep "  ${FILMCRAFT_RPM}\$" filmcraft-SHA256SUMS.txt | sha256sum --check)
mkdir -p /tmp/filmcraft
rpm2cpio "/tmp/${FILMCRAFT_RPM}" | cpio -idm -D /tmp/filmcraft
cp -r /tmp/filmcraft/usr/. /usr/
# Unpacking skips the RPM's post-install step, which registers the file types.
update-mime-database /usr/share/mime
# The CI test runner has no update-desktop-database, the image does.
if command -v update-desktop-database >/dev/null; then
  update-desktop-database -q /usr/share/applications
fi
rm -rf "/tmp/${FILMCRAFT_RPM}" /tmp/filmcraft-SHA256SUMS.txt /tmp/filmcraft
