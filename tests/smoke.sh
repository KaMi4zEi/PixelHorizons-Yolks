#!/bin/bash
set -euo pipefail
tag=$1
version=$2
image="candidate:$tag"
if [[ "$tag" == installer_git ]]; then
    docker run --rm "$image" git --version
    docker run --rm "$image" bash -n /dev/stdin < /dev/null
    exit 0
fi
docker run --rm --entrypoint bash "$image" -ec 'node -v; npm -v; git --version; python3 --version; gcc --version; make --version; test -x /usr/local/bin/pixelhorizons-git-pull; test ! -x /usr/local/bin/ts-node'
actual=$(docker run --rm --entrypoint node "$image" -p 'process.versions.node.split(".")[0]')
test "$actual" = "$version"
docker run --rm --user 1000:1000 -e STARTUP='node -e "console.log(123)"' "$image"
