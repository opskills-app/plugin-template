#!/bin/sh
# A step plugin: checks that a URL answers. OpSkills runs it on the OpSkills server when
# a run reaches the step, once for each host, with:
#   - each setting in OPSKILLS_CONFIG_<KEY>, references like {{ host.name }} filled in;
#   - the host in OPSKILLS_HOST_NAME and OPSKILLS_HOST_ID, the run in OPSKILLS_RUN_ID;
#   - a JSON document about the run, the step and its hosts on standard input.
# What it prints is the step's output. Exit 0 and the step succeeds; anything else fails
# it. A line "::output name=value" hands a value to the steps after it.
set -eu

case "${1:-}" in
  check-url) ;;
  *) echo "usage: check-url.sh check-url (OpSkills runs this plugin)" >&2; exit 2 ;;
esac

# The document isn't needed here, but a program that leaves its input unread is fine too.
cat > /dev/null

url="${OPSKILLS_CONFIG_URL:?The URL setting is missing.}"
expect="${OPSKILLS_CONFIG_EXPECT:-}"
token="${OPSKILLS_CONFIG_TOKEN:-}"
echo "Fetching $url for ${OPSKILLS_HOST_NAME:-this run}."

# curl where there is one, BusyBox wget otherwise (the OpSkills image has that).
if command -v curl > /dev/null 2>&1; then
  if [ -n "$token" ]; then
    body=$(curl -fsS --max-time 20 -H "Authorization: Bearer $token" "$url") || { echo "$url didn't answer." >&2; exit 1; }
  else
    body=$(curl -fsS --max-time 20 "$url") || { echo "$url didn't answer." >&2; exit 1; }
  fi
else
  if [ -n "$token" ]; then
    body=$(wget -q -T 20 -O - --header "Authorization: Bearer $token" "$url") || { echo "$url didn't answer." >&2; exit 1; }
  else
    body=$(wget -q -T 20 -O - "$url") || { echo "$url didn't answer." >&2; exit 1; }
  fi
fi

if [ -n "$expect" ]; then
  case "$body" in
    *"$expect"*) ;;
    *) echo "$url answered, but without \"$expect\"." >&2; exit 1 ;;
  esac
fi
echo "$url answered${expect:+ with \"$expect\"}."
echo "::output bytes=$(printf '%s' "$body" | wc -c | tr -d ' ')"
