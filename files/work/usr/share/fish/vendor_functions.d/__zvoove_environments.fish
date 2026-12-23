# The environment list lives in /usr/share/zvoove/lib.sh, shared with bash.
function __zvoove_environments --description 'List the zvoove environments'
    bash -c 'source /usr/share/zvoove/lib.sh && printf "%s\n" "${ZVOOVE_ENVIRONMENTS[@]}"'
end
