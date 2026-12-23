#!/usr/bin/env bash
set -euxo pipefail

# renovate: datasource=github-releases depName=derailed/k9s
K9S_VERSION="0.60.0"

echo "Installing k9s ${K9S_VERSION}..."
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/derailed/k9s/releases/download/v${K9S_VERSION}/k9s_Linux_amd64.tar.gz" \
  -o /tmp/k9s.tar.gz
curl -fsSL --retry 5 --retry-delay 5 "https://github.com/derailed/k9s/releases/download/v${K9S_VERSION}/checksums.sha256" \
  -o /tmp/k9s-checksums.txt
echo "$(grep " k9s_Linux_amd64.tar.gz$" /tmp/k9s-checksums.txt | awk '{print $1}')  /tmp/k9s.tar.gz" \
  | sha256sum --check
tar -xzf /tmp/k9s.tar.gz -C /tmp k9s
mv /tmp/k9s /usr/bin/k9s
chmod +x /usr/bin/k9s
rm -f /tmp/k9s.tar.gz /tmp/k9s-checksums.txt
