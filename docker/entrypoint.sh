#!/bin/sh
set -eu

require_secret() {
    name=$1
    value=$2
    case "$value" in
        change-this-*|replace-with-*|*[![:graph:]]*)
            printf '%s must be a generated secret without whitespace.\n' "$name" >&2
            exit 1
            ;;
    esac
    if [ "${#value}" -lt 32 ]; then
        printf '%s must contain at least 32 characters.\n' "$name" >&2
        exit 1
    fi
}

if [ "${1:-serve}" = serve ]; then
    admin_token=${OOMOL_CONNECT_ADMIN_TOKEN:-}
    runtime_token=${OOMOL_CONNECT_RUNTIME_TOKEN:-}
    encryption_key=${OOMOL_CONNECT_ENCRYPTION_KEY:-}
    require_secret OOMOL_CONNECT_ADMIN_TOKEN "$admin_token"
    require_secret OOMOL_CONNECT_RUNTIME_TOKEN "$runtime_token"
    require_secret OOMOL_CONNECT_ENCRYPTION_KEY "$encryption_key"

    if [ "$admin_token" = "$runtime_token" ] || [ "$admin_token" = "$encryption_key" ] || [ "$runtime_token" = "$encryption_key" ]; then
        printf 'Use separate secrets for admin, runtime and encryption.\n' >&2
        exit 1
    fi

    case "${OOMOL_CONNECT_ORIGIN:-}" in
        https://?*|http://localhost:*|http://127.0.0.1:*) ;;
        *)
            printf 'Set OOMOL_CONNECT_ORIGIN to the public HTTPS origin or a local loopback URL.\n' >&2
            exit 1
            ;;
    esac
fi

exec /usr/local/bin/open-connector-upstream "$@"
