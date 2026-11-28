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
