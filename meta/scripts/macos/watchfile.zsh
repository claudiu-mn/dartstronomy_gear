#!/bin/zsh

set -e

interval="$1"
target="$2"
command=$3

# oldContent=`date -u`
oldContent=`md5sum "$target"`
while true; do
  sleep "$1"
  newContent=`md5sum "$target"`
  if [ "$newContent" != "$oldContent" ]; then
    oldContent="$newContent"
    eval $command
  fi
done