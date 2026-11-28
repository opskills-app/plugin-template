#!/bin/sh
# An OpSkills inventory plugin in POSIX shell. It prints {"hosts": [...]} and exits 0,
# or prints a reason on standard error and exits non-zero (OpSkills then keeps the last
# good hosts). A real plugin would ask an API here, with OPSKILLS_CONFIG_TOKEN.
set -eu

if [ -z "${OPSKILLS_CONFIG_HOSTS:-}" ]; then
  echo "Set Hosts to name=address pairs." >&2
  exit 1
fi

# JSON string escaping for the characters a name or address could hold.
json() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"; }

tags=""
for t in $(printf '%s' "${OPSKILLS_CONFIG_TAGS:-}" | tr ',' ' '); do
  tags="$tags${tags:+, }$(json "$t")"
done

printf '{"hosts": ['
first=1
for pair in $OPSKILLS_CONFIG_HOSTS; do
  name=${pair%%=*}
  address=${pair#*=}
  if [ -z "$name" ] || [ "$name" = "$pair" ]; then
    echo "\"$pair\" isn't name=address." >&2
    exit 1
  fi
  [ "$first" = 1 ] || printf ', '
  first=0
  printf '{"name": %s, "hostname": %s, "tags": [%s], "attributes": {"source": "acme"}}' "$(json "$name")" "$(json "$address")" "$tags"
done
printf ']}\n'
