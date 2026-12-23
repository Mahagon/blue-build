#!/usr/bin/env bash
# Print every shell script in the repo, NUL-separated: *.sh files plus
# extension-less tools (e.g. usr/bin, usr/libexec) with a bash or sh shebang.
set -euo pipefail

find files .github -type f -not -path '*/brave-extensions/*' -print0 \
  | while IFS= read -r -d '' file; do
    if [[ $file == *.sh ]] || head -n 1 "$file" | grep -qE '^#!.*[/ ](ba)?sh$'; then
      printf '%s\0' "$file"
    fi
  done
