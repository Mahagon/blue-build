#!/usr/bin/env bash
# get_k8s_aws_credentials and cleanup_k8s_aws_credentials for interactive
# bash; they live in the shared library so the scripts in /usr/bin use the
# same code.

# shellcheck source=SCRIPTDIR/../../usr/share/zvoove/lib.sh
source /usr/share/zvoove/lib.sh

if [[ -n "${BASH_VERSION:-}" ]]; then
  _zvoove_environments() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    mapfile -t COMPREPLY < <(compgen -W "${ZVOOVE_ENVIRONMENTS[*]}" -- "$cur")
  }
  complete -F _zvoove_environments get_k8s_aws_credentials cleanup_k8s_aws_credentials k9saws
fi
