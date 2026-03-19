#!/bin/zsh

set -e

scriptPath="$(readlink -f "$0")"

dir="$(dirname "$scriptPath")"

yamlFile="$1"
gDartFile="$2"

# Get 'yq' from https://github.com/mikefarah/yq
name=`yq '.name' "$yamlFile"`
homepage=`yq '.homepage' "$yamlFile"`
if [[ $homepage == "null" ]]; then
    homepage=""
fi

dateTime=`date +"%Y-%m-%d %H:%M:%S %z"`

mkdir -p $(dirname "$gDartFile") && touch "$gDartFile"

header="""// Generated file. Do not modify/delete!

"""

content="""const pubspecLite = (
  name: '$name',
  homepage: '$homepage',
);"""

echo "$header$content" > $gDartFile

echo "[$dateTime] Generated \033[94m$gDartFile\033[0m:"
echo "\033[92m$content\033[0m"