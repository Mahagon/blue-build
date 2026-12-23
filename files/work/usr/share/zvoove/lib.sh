#!/usr/bin/env bash
# Helpers for the zvoove platform-engineering tools. Sourced by the bash
# profile and by helmfile-run, k9saws and tfaws-run, so it only defines
# functions and must not change shell options.

ZVOOVE_ENVIRONMENTS=(predev dev staging prod)
# shellcheck disable=SC2034 # read by tfaws-run and tfaws
ZVOOVE_TF_FOLDER="infrastructure/terraform/platform-engineering"

zvoove_validate_environment() {
  local environment=$1 known
  for known in "${ZVOOVE_ENVIRONMENTS[@]}"; do
    [[ $environment == "$known" ]] && return 0
  done
  echo "Error: unknown environment '${environment}' (expected: ${ZVOOVE_ENVIRONMENTS[*]})" >&2
  return 1
}

# Source granted's assume so the AWS credentials land in the calling shell.
# assume reads unset variables, so nounset is relaxed while it runs.
zvoove_assume() {
  local had_nounset=0 status=0
  [[ $- == *u* ]] && had_nounset=1
  set +u
  # shellcheck disable=SC1091
  source /usr/bin/assume "$@" || status=$?
  ((had_nounset)) && set -u
  return "$status"
}

zvoove_aws_login() {
  local environment=$1
  zvoove_validate_environment "$environment" || return 1
  export AWS_PROFILE="$environment"
  zvoove_assume "$environment"
}

# Export the GitHub Actions variables of an environment, as CI sees them.
zvoove_export_gh_vars() {
  local environment=$1 name value
  while IFS='=' read -r name value; do
    if [[ ! $name =~ ^[A-Z_][A-Z0-9_]*$ ]]; then
      echo "Warning: skipping invalid variable name '${name}'" >&2
      continue
    fi
    export "${name}=${value}"
  done < <(gh variable list --repo "zvoove-org/platform-engineering" --env "$environment" --json name,value \
    | jq -r '.[] | "\(.name)=\(.value)"')
}

get_k8s_aws_credentials() {
  local environment=${1:-predev}
  zvoove_validate_environment "$environment" || return 1
  zvoove_assume "$environment" || return 1
  kubectl config use-context "zvoove-${environment}-cluster"
}

cleanup_k8s_aws_credentials() {
  local environment=${1:-predev}
  kubectl config unset "users.zvoove-${environment}-cluster" || true
}
