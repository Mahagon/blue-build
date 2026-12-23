function cleanup_k8s_aws_credentials --description 'Remove a zvoove cluster user from the kubeconfig'
    set -l environment predev
    set -q argv[1]; and set environment $argv[1]
    kubectl config unset users.zvoove-$environment-cluster; or true
end
