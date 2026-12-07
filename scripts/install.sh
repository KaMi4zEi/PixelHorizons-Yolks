#!/bin/bash
set -euo pipefail
cd /mnt/server
if [[ "${USER_UPLOAD:-0}" == 1 || "${USER_UPLOAD:-0}" == true || -z "${GIT_ADDRESS:-}" ]]; then
    echo "Manual deployment: no Git operation."
    exit 0
fi
url="$GIT_ADDRESS"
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
if [[ -d .git ]]; then
    origin=$(git remote get-url origin)
    if [[ "${origin%.git}" != "${url%.git}" ]]; then
        echo "Existing repository does not match configured URL." >&2
        exit 1
    fi
    if [[ -n "${BRANCH:-}" && "$(git branch --show-current)" != "$BRANCH" ]]; then
        echo "Existing branch does not match configured branch." >&2
        exit 1
    fi
    git pull --ff-only
elif [[ -z "$(ls -A)" ]]; then
    args=()
    if [[ -n "${BRANCH:-}" ]]; then args+=(--single-branch --branch "$BRANCH"); fi
    git clone "${args[@]}" -- "$url" .
else
    echo "Non-empty directory without Git repository; files preserved." >&2
    exit 1
fi
echo "Installation complete. npm dependencies are installed at startup."
