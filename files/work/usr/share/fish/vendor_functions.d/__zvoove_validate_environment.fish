function __zvoove_validate_environment --argument-names environment
    set -l known (__zvoove_environments)
    contains -- "$environment" $known; and return 0
    echo "Error: unknown environment '$environment' (expected: $known)" >&2
    return 1
end
