#!/bin/sh
# Local preview in Docker (no Ruby needed on the host). Gems install into ./vendor (gitignored).
# Usage: ./preview.sh            -> http://localhost:4000, today's posts only (like the live site)
#        ./preview.sh --future   -> also show scheduled posts
cd "$(dirname "$0")"
exec docker run --rm -it -p 4000:4000 -v "$PWD":/site -w /site ruby:3.3 sh -c \
  "bundle config set --local path vendor/bundle && bundle install --quiet && bundle exec jekyll serve --host 0.0.0.0 $(test -f _config.local.yml && echo --config _config.yml,_config.local.yml) $*"
