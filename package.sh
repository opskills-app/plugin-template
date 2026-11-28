#!/bin/sh
# Package a plugin folder as <name>-<version>.tar.gz, the file to upload in OpSkills
# (Settings > Plugins > Upload). The manifest and executable go at the top level.
set -eu
dir="${1:?usage: ./package.sh <plugin folder>}"
name=$(sed -n 's/^name = "\(.*\)"/\1/p' "$dir/opskills-plugin.toml" | head -1)
version=$(sed -n 's/^version = "\(.*\)"/\1/p' "$dir/opskills-plugin.toml" | head -1)
# COPYFILE_DISABLE keeps macOS's tar from adding ._ metadata files (OpSkills skips them
# anyway, from 0.19.1).
COPYFILE_DISABLE=1 tar -C "$dir" -czf "$name-$version.tar.gz" .
echo "$name-$version.tar.gz"
