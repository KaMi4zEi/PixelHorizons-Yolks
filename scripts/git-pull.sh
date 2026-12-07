#!/bin/bash
set -euo pipefail
export GIT_TERMINAL_PROMPT=0
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=credential.helper
export GIT_CONFIG_VALUE_0=
if [[ -n "${USERNAME:-}" || -n "${ACCESS_TOKEN:-}" ]]; then
    askpass=$(mktemp)
    trap 'rm -f "$askpass"' EXIT
    cat > "$askpass" <<'ASKPASS'
#!/bin/bash
case "$1" in
    *Username*) printf '%s\n' "${USERNAME:-}" ;;
    *) printf '%s\n' "${ACCESS_TOKEN:-}" ;;
esac
ASKPASS
    chmod 700 "$askpass"
    export GIT_ASKPASS="$askpass"
fi
git pull --ff-only
