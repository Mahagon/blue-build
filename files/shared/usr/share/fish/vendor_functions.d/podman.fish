# Wrap podman with systemd-run to escape NoNewPrivileges constraints
# inherited from applications like VS Code (see /etc/profile.d/podman-wrapper.sh).
function podman --description 'Run podman outside inherited NoNewPrivileges'
    systemd-run --user --wait --pipe --quiet -p NoNewPrivileges=no -- /usr/bin/podman $argv
end
