#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
slides_output=$(mktemp -d)
trap 'rm -rf "$slides_output"' EXIT

"${HUGO:-hugo}" --source course/6443/slides --destination "$slides_output" \
  --gc --minify --noBuildLock
JEKYLL_ENV=production bundle exec jekyll build

# Jekyll owns the course landing page.
while IFS= read -r -d '' slide; do
  relative_path=${slide#"$slides_output/"}
  if [[ "$relative_path" != index.html && -e "_site/edu/6443/$relative_path" ]]; then
    printf 'Course build would overwrite a Jekyll file: %s\n' "$relative_path" >&2
    exit 1
  fi
done < <(find "$slides_output" -type f -print0)

rsync -a --exclude='/index.html' "$slides_output/" _site/edu/6443/
