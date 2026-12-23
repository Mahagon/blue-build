function get_k8s_aws_credentials --description 'Assume the AWS role of a zvoove environment and switch kubectl to its cluster'
    set -l environment predev
    set -q argv[1]; and set environment $argv[1]
    __zvoove_validate_environment $environment; or return 1
    assume $environment; or return 1
    kubectl config use-context zvoove-$environment-cluster
end
