#!/usr/bin/env bash
set -euxo pipefail

# renovate: datasource=github-releases depName=Acly/krita-ai-diffusion
KRITA_AI_DIFFUSION_VERSION="2.1.0"

echo "Installing Krita AI Diffusion ${KRITA_AI_DIFFUSION_VERSION}..."
PYKRITA_DIR="/usr/share/krita/pykrita"
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/Acly/krita-ai-diffusion/releases/download/v${KRITA_AI_DIFFUSION_VERSION}/krita_ai_diffusion-${KRITA_AI_DIFFUSION_VERSION}.zip" \
  -o /tmp/krita-ai-diffusion.zip
mkdir -p "${PYKRITA_DIR}"
unzip -q -o /tmp/krita-ai-diffusion.zip -d "${PYKRITA_DIR}"
# Upstream publishes no checksum file, so at least check that the archive
# holds the expected plugin and version.
grep -qxF 'X-KDE-Library=ai_diffusion' "${PYKRITA_DIR}/ai_diffusion.desktop"
grep -qxF "__version__ = \"${KRITA_AI_DIFFUSION_VERSION}\"" "${PYKRITA_DIR}/ai_diffusion/__init__.py"
rm -f /tmp/krita-ai-diffusion.zip
