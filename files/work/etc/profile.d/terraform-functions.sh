#!/usr/bin/env bash
# tfaws stays a shell function: it leaves the AWS credentials and
# TERRAFORM_OUTPUTS in the current shell. plan and apply run as tfaws-run.

tfaws() {
  local environment=${1:-predev} folder=${2:-$ZVOOVE_TF_FOLDER}
  zvoove_aws_login "$environment" || return 1
  terraform -chdir="$folder" init -backend-config="./backend/${environment}.hcl" -upgrade -reconfigure || return 1
  TERRAFORM_OUTPUTS=$(terraform -chdir="$folder" output -json) || return 1
  export TERRAFORM_OUTPUTS
}

alias tfawsplan='tfaws-run plan'
alias tfawsapply='tfaws-run apply'

if [[ -n "${BASH_VERSION:-}" ]]; then
  complete -F _zvoove_environments tfaws tfawsplan tfawsapply
fi
