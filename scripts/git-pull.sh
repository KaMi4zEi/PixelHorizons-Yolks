#!/bin/bash
set -euo pipefail
export GIT_TERMINAL_PROMPT=0
export GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_COUNT=4
export GIT_CONFIG_KEY_0=credential.helper
export GIT_CONFIG_VALUE_0=
export GIT_CONFIG_KEY_1=core.hooksPath
export GIT_CONFIG_VALUE_1=/dev/null
export GIT_CONFIG_KEY_2=http.sslVerify
export GIT_CONFIG_VALUE_2=true
export GIT_CONFIG_KEY_3=http.followRedirects
export GIT_CONFIG_VALUE_3=false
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
url="${GIT_ADDRESS:-}"
if [[ -z "$url" ]]; then
    echo "Auto update requires a configured Git repository URL." >&2
    exit 1
fi
origin=$(git remote get-url --all origin)
if [[ "${origin%.git}" != "${url%.git}" ]]; then
    echo "Existing repository does not match configured URL." >&2
    exit 1
fi
current_branch=$(git branch --show-current)
if [[ -z "$current_branch" || ( -n "${BRANCH:-}" && "$current_branch" != "$BRANCH" ) ]]; then
    echo "Existing branch does not match configured branch, or HEAD is detached." >&2
    exit 1
fi
git pull --ff-only --no-recurse-submodules origin "$current_branch"
