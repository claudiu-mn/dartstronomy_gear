#!/bin/zsh

set -e

scriptPath="$(readlink -f "$0")"
dir="$(dirname "$scriptPath")"

yamlFile="pubspec.yaml"
gDartFile="lib/src/meta/generated/pubspec_lite.g.dart"

command="'$dir/overwrite_pubspec_lite.zsh' '$yamlFile' '$gDartFile'"

eval $command

echo "Watching $yamlFile…"

"$dir/../watchfile.zsh" 1 "$yamlFile" "$command"