#!/usr/bin/env python3
"""An OpSkills inventory plugin in Python: prints {"hosts": [...]} and exits 0, or prints
a reason on standard error and exits non-zero."""
import json, os, sys


def main() -> int:
    pairs = os.environ.get("OPSKILLS_CONFIG_HOSTS", "").split()
    if not pairs:
        print("Set Hosts to name=address pairs.", file=sys.stderr)
        return 1
    tags = [t.strip() for t in os.environ.get("OPSKILLS_CONFIG_TAGS", "").split(",") if t.strip()]
    hosts = []
    for pair in pairs:
        name, sep, address = pair.partition("=")
        if not name or not sep:
            print(f"{pair!r} isn't name=address.", file=sys.stderr)
            return 1
        hosts.append({"name": name, "hostname": address, "tags": tags, "attributes": {"source": "acme"}})
    json.dump({"hosts": hosts}, sys.stdout)
    print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
