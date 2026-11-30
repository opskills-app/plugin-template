#!/bin/sh
# Runs both examples the way OpSkills does and checks their output.
set -eu
cd "$(dirname "$0")/.."
for plugin in shell/list-hosts.sh python/list-hosts.py; do
  out=$(env -i PATH=/usr/bin:/bin OPSKILLS_CONFIG_HOSTS='web-1=10.0.0.5 db-1=db-1.internal' OPSKILLS_CONFIG_TAGS='acme,lab' "$plugin")
  printf '%s' "$out" | python3 -c '
import json, sys
hosts = json.load(sys.stdin)["hosts"]
assert [h["name"] for h in hosts] == ["web-1", "db-1"], hosts
assert hosts[0]["hostname"] == "10.0.0.5" and hosts[0]["tags"] == ["acme", "lab"], hosts[0]
'
  if env -i PATH=/usr/bin:/bin "$plugin" 2>/dev/null; then
    echo "$plugin: should fail without settings" >&2
    exit 1
  fi
  echo "$plugin: ok"
done

# The step example, against a small web server on this machine.
t=$(mktemp -d)
printf 'status: ok\n' > "$t/healthz"
port=$((20000 + $$ % 20000))
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$t" > /dev/null 2>&1 &
server=$!
trap 'kill $server 2>/dev/null; rm -rf "$t"' EXIT
for _ in 1 2 3 4 5 6 7 8 9 10; do python3 -c "import socket; socket.create_connection(('127.0.0.1', $port), 1)" 2>/dev/null && break; sleep 0.2; done
step() { printf '{"format": 1}' | env -i PATH=/usr/bin:/bin OPSKILLS_HOST_NAME=web-1 "$@" step/check-url.sh check-url; }
out=$(step OPSKILLS_CONFIG_URL="http://127.0.0.1:$port/healthz" OPSKILLS_CONFIG_EXPECT=ok)
if ! printf '%s\n' "$out" | grep -q 'answered with "ok"' || ! printf '%s\n' "$out" | grep -q '^::output bytes=10$'; then
  echo "step/check-url.sh: unexpected output: $out" >&2
  exit 1
fi
if step OPSKILLS_CONFIG_URL="http://127.0.0.1:$port/healthz" OPSKILLS_CONFIG_EXPECT=down >/dev/null 2>&1; then echo "step/check-url.sh: should fail on other text" >&2; exit 1; fi
if step OPSKILLS_CONFIG_URL="http://127.0.0.1:$port/missing" >/dev/null 2>&1; then echo "step/check-url.sh: should fail on a missing page" >&2; exit 1; fi
if step >/dev/null 2>&1; then echo "step/check-url.sh: should fail without a URL" >&2; exit 1; fi
echo "step/check-url.sh: ok"

