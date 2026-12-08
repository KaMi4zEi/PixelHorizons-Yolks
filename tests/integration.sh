#!/bin/bash
set -euo pipefail

tag=$1
image="candidate:$tag"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [[ "$tag" == installer_git ]]; then
    git init --initial-branch=main "$tmp/source"
    git -C "$tmp/source" config user.name "Yolks CI"
    git -C "$tmp/source" config user.email "ci@example.invalid"
    printf 'first\n' > "$tmp/source/index.js"
    git -C "$tmp/source" add index.js
    git -C "$tmp/source" commit -m initial
    git -C "$tmp/source" checkout -b alternate
    printf 'alternate\n' > "$tmp/source/index.js"
    git -C "$tmp/source" commit -am alternate
    git -C "$tmp/source" checkout main

    mkdir -p "$tmp"/{manual,empty,clone,branch,occupied,failed,root-clone}
    printf 'preserve\n' > "$tmp/occupied/keep.txt"
    installer() {
        local target=$1
        shift
        docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
            -v "$tmp/$target:/mnt/server" \
            -v "$tmp/source:/fixture:ro" \
            -v "$PWD/scripts/install.sh:/install.sh:ro" \
            "$@" "$image" bash /install.sh
    }

    installer manual -e USER_UPLOAD=1 -e GIT_ADDRESS=/nonexistent
    installer empty -e USER_UPLOAD=0
    test -z "$(ls -A "$tmp/manual")"
    test -z "$(ls -A "$tmp/empty")"
    installer clone -e GIT_ADDRESS=/fixture
    grep -qx first "$tmp/clone/index.js"
    installer branch -e GIT_ADDRESS=/fixture -e BRANCH=alternate
    grep -qx alternate "$tmp/branch/index.js"
    printf 'second\n' > "$tmp/source/index.js"
    git -C "$tmp/source" commit -am update
    installer clone -e GIT_ADDRESS=/fixture
    grep -qx second "$tmp/clone/index.js"
    printf 'preserve\n' > "$tmp/clone/keep.txt"
    if installer clone -e GIT_ADDRESS=/different; then
        echo "Expected mismatched origin to fail" >&2
        exit 1
    fi
    if installer clone -e GIT_ADDRESS=/fixture -e BRANCH=alternate; then
        echo "Expected mismatched branch to fail" >&2
        exit 1
    fi
    grep -qx preserve "$tmp/clone/keep.txt"
    # Simulate root installation on new and existing user-owned volumes.
    if [[ "$(id -u)" != 0 ]]; then
        output=$(docker run --rm --user 0:0 -e GIT_ADDRESS=/fixture -e BRANCH=main \
            -v "$tmp/root-clone:/mnt/server" -v "$tmp/source:/fixture:ro" \
            -v "$PWD/scripts/install.sh:/install.sh:ro" "$image" bash /install.sh)
        grep -Fqx "Git installation effective UID $(id -u), GID $(id -g)." <<< "$output"
        grep -qx second "$tmp/root-clone/index.js"
        test -z "$(find "$tmp/root-clone" \
            \( ! -uid "$(id -u)" -o ! -gid "$(id -g)" \) -print -quit)"
        if docker run --rm --user 0:0 -e GIT_ADDRESS=/fixture \
            -v "$tmp/source:/fixture:ro" -v "$PWD/scripts/install.sh:/install.sh:ro" \
            "$image" bash -c 'mkdir -p /mnt/server; bash /install.sh'; then
            echo "Expected root-owned volume to be rejected" >&2
            exit 1
        fi
        docker run --rm --user 0:0 -e GIT_ADDRESS=/fixture -e BRANCH=main \
            -v "$tmp/clone:/mnt/server" -v "$tmp/source:/fixture:ro" \
            -v "$PWD/scripts/install.sh:/install.sh:ro" "$image" bash /install.sh
        grep -qx preserve "$tmp/clone/keep.txt"
        test "$(stat -c '%u' "$tmp/clone/.git/FETCH_HEAD")" = "$(id -u)"
    fi
    if installer occupied -e GIT_ADDRESS=/fixture; then
        echo "Expected non-empty directory to be rejected" >&2
        exit 1
    fi
    grep -qx preserve "$tmp/occupied/keep.txt"
    if installer failed -e GIT_ADDRESS=/nonexistent; then
        echo "Expected invalid repository to fail" >&2
        exit 1
    fi
    echo "Installer integration tests passed"
    exit 0
fi

mkdir -p "$tmp/project/dependency"
cat > "$tmp/project/dependency/package.json" <<'JSON'
{"name":"yolks-local-test","version":"1.0.0","main":"index.js"}
JSON
printf 'module.exports = "local-dependency-ok";\n' > "$tmp/project/dependency/index.js"
cat > "$tmp/project/package.json" <<'JSON'
{"name":"yolks-smoke-test","version":"1.0.0","private":true,"dependencies":{"yolks-local-test":"file:./dependency"}}
JSON
cat > "$tmp/project/index.js" <<'JS'
if (process.env.ACCESS_TOKEN !== undefined) throw Error("Git token leaked into app environment");
console.log(require("yolks-local-test"));
JS
startup=$(python3 -c 'import json; print(json.load(open("eggs/nodejs/generic.json"))["startup"])')
run_project() {
    docker run --rm --user "$(id -u):$(id -g)" \
        -e HOME=/home/container -e "STARTUP=$startup" \
        -e ACCESS_TOKEN=test-placeholder -e AUTO_UPDATE=0 -e MAIN_FILE="${MAIN_FILE:-index.js}" \
        -e NODE_PACKAGES="${NODE_PACKAGES:-}" -e UNNODE_PACKAGES="${UNNODE_PACKAGES:-}" -e NODE_ARGS= \
        -e npm_config_audit=false -e npm_config_fund=false \
        -v "$tmp/project:/home/container" "$image"
}
output=$(run_project)
grep -qx local-dependency-ok <<< "$output"
test "$(grep -Fxc "Starting Node.js application..." <<< "$output")" = 1
if grep -F "Starting Node.js application..." <<< "$startup"; then
    echo "Startup marker must not appear literally in the echoed command" >&2
    exit 1
fi
test -e "$tmp/project/node_modules/yolks-local-test"
test -f "$tmp/project/package-lock.json"
output=$(run_project)
grep -qx local-dependency-ok <<< "$output"
# Exercise package changes through the real startup command.
output=$(NODE_PACKAGES=dayjs@1.11.23 run_project)
test -d "$tmp/project/node_modules/dayjs"
output=$(UNNODE_PACKAGES=dayjs run_project)
test ! -d "$tmp/project/node_modules/dayjs"
grep -qx local-dependency-ok <<< "$output"
if MAIN_FILE=index.invalid run_project > "$tmp/invalid.log" 2>&1; then
    echo "Expected unsupported extension to fail" >&2
    exit 1
fi
if grep -Fxq "Starting Node.js application..." "$tmp/invalid.log"; then
    echo "Invalid entrypoint must not emit the launch marker" >&2
    exit 1
fi
# Exercise global fallback before installing any local TypeScript tools.
printf 'const result: string = "global-typescript-ok"; console.log(result);\n' > "$tmp/project/index.ts"
output=$(MAIN_FILE=index.ts run_project)
grep -qx global-typescript-ok <<< "$output"
printf 'const result: string = "global-typescript-cjs-ok"; console.log(result);\n' > "$tmp/project/index.cts"
output=$(MAIN_FILE=index.cts run_project)
grep -qx global-typescript-cjs-ok <<< "$output"
# Exercise local TypeScript dependencies in both module modes.
cat > "$tmp/project/package.json" <<'JSON'
{"name":"yolks-typescript-test","version":"1.0.0","private":true,"type":"module","devDependencies":{"typescript":"5.9.3","ts-node":"10.9.2","@types/node":"^22.0.0"}}
JSON
cat > "$tmp/project/tsconfig.json" <<'JSON'
{"compilerOptions":{"module":"NodeNext","moduleResolution":"NodeNext","target":"ES2022","strict":true}}
JSON
printf 'const result: string = "typescript-esm-ok"; console.log(result);\n' > "$tmp/project/index.mts"
output=$(MAIN_FILE=index.mts run_project)
grep -qx typescript-esm-ok <<< "$output"
printf 'const result: string = "typescript-cjs-ok"; console.log(result);\n' > "$tmp/project/index.cts"
output=$(MAIN_FILE=index.cts run_project)
grep -qx typescript-cjs-ok <<< "$output"
echo "Runtime integration tests passed"
