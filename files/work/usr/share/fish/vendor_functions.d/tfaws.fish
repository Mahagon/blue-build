# A function, not a script: it leaves the AWS credentials and
# TERRAFORM_OUTPUTS in the current shell. plan and apply run as tfaws-run.
function tfaws --description 'Assume a zvoove environment, run terraform init and export its outputs'
    set -l environment predev
    set -q argv[1]; and set environment $argv[1]
    set -l folder (bash -c 'source /usr/share/zvoove/lib.sh && echo "$ZVOOVE_TF_FOLDER"')
    set -q argv[2]; and set folder $argv[2]

    __zvoove_validate_environment $environment; or return 1
    set -gx AWS_PROFILE $environment
    assume $environment; or return 1
    terraform -chdir=$folder init -backend-config=./backend/$environment.hcl -upgrade -reconfigure; or return 1
    set -l outputs (terraform -chdir=$folder output -json | string collect)
    or return 1
    set -gx TERRAFORM_OUTPUTS $outputs
end
