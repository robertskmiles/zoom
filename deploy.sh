#!/bin/sh
# Deploy the committed georgia_flag.html to the GitHub Pages site
# (robertskmiles/pages -> https://robertskmiles.github.io/pages/misc/georgia_flag.html).
# Runs from the pre-push hook; safe to run by hand too.
set -e

FILE=georgia_flag.html
DEST=misc/georgia_flag.html
REPO=robertskmiles/pages

local_sha=$(git rev-parse "HEAD:$FILE")
remote_sha=$(gh api "repos/$REPO/contents/$DEST" --jq .sha)

if [ "$local_sha" = "$remote_sha" ]; then
  echo "deploy: $DEST already up to date"
  exit 0
fi

git cat-file blob "HEAD:$FILE" | base64 -w0 > /tmp/georgia_flag.b64
gh api -X PUT "repos/$REPO/contents/$DEST" \
  -f message="Update georgia_flag.html from zoom repo ($(git rev-parse --short HEAD))" \
  -F content="@/tmp/georgia_flag.b64" \
  -f sha="$remote_sha" > /dev/null
rm -f /tmp/georgia_flag.b64

echo "deploy: pushed $FILE to https://robertskmiles.github.io/pages/misc/georgia_flag.html"
echo "deploy: Pages rebuild usually takes under a minute"
