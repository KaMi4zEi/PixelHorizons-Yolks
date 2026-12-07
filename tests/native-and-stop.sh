#!/bin/bash
set -euo pipefail
tag=$1
image="candidate:$tag"
[[ "$tag" == installer_git ]] && exit 0
tmp=$(mktemp -d)
cid=
cleanup() {
    if [[ -n "$cid" ]]; then docker rm -f "$cid" >/dev/null 2>&1 || true; fi
    rm -rf "$tmp"
}
trap cleanup EXIT
cat > "$tmp/addon.cc" <<'CPP'
#include <node_api.h>
napi_value Init(napi_env env, napi_value exports) {
    napi_value value;
    napi_create_int32(env, 42, &value);
    napi_set_named_property(env, exports, "answer", value);
    return exports;
}
NAPI_MODULE(NODE_GYP_MODULE_NAME, Init)
CPP
cat > "$tmp/binding.gyp" <<'JSON'
{"targets":[{"target_name":"addon","sources":["addon.cc"]}]}
JSON
cat > "$tmp/package.json" <<'JSON'
{"name":"yolks-native-test","version":"1.0.0","private":true,"scripts":{"install":"node-gyp rebuild"},"devDependencies":{"node-gyp":"^11.0.0"}}
JSON
printf 'console.log(require("./build/Release/addon.node").answer);\n' > "$tmp/index.js"
startup=$(python3 -c 'import json; print(json.load(open("eggs/nodejs/generic.json"))["startup"])')
output=$(docker run --rm --user "$(id -u):$(id -g)" -v "$tmp:/home/container" \
    -e "STARTUP=$startup" -e MAIN_FILE=index.js -e AUTO_UPDATE=0 \
    -e NODE_PACKAGES= -e UNNODE_PACKAGES= -e NODE_ARGS= \
    -e npm_config_nodedir=/usr/local -e npm_config_audit=false -e npm_config_fund=false "$image")
grep -qx 42 <<< "$output"

cat > "$tmp/stop.js" <<'JS'
process.on('SIGINT', () => { console.log('stopped'); process.exit(0); });
console.log('ready');
setInterval(() => {}, 1000);
JS
cid=$(docker run -d --user "$(id -u):$(id -g)" -v "$tmp:/home/container" \
    -e 'STARTUP=exec node /home/container/stop.js' "$image")
for i in $(seq 1 30); do
    if docker logs "$cid" 2>&1 | grep -qx ready; then break; fi
    sleep 1
done
docker logs "$cid" 2>&1 | grep -qx ready
docker stop -t 10 "$cid" >/dev/null
test "$(docker inspect -f '{{.State.ExitCode}}' "$cid")" = 0
docker logs "$cid" 2>&1 | grep -qx stopped
echo "Native addon and signal tests passed"
