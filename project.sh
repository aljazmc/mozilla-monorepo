#!/bin/bash

## Node and Yarn of mozilla-monorepo, in Docker (aljazmc/node-debian, as in the CI):
##
##   ./project.sh install         install the packages
##   ./project.sh check           lint, check the formatting and the types, as the CI does
##   ./project.sh fix             write the fixes of the linter and the formatter
##   ./project.sh build           build, lint with web-ext and pack every extension, as
##                                the CI does: packages/<name>/web-ext-artifacts/*.zip
##   ./project.sh watch <name>    rebuild packages/<name>/dist/ on every change
##   ./project.sh yarn <args>     any yarn command, e.g. ./project.sh yarn wl:hello
##   ./project.sh shell           a shell in the container

set -euo pipefail

cd "$(dirname "$0")"

export HOST_UID HOST_GID
HOST_UID=$(id -u)
HOST_GID=$(id -g)

run() {
    docker compose --progress quiet run --rm node "$@"
}

yarn() {
    run yarn "$@"
}

case "${1:-}" in
    install) yarn install ;;
    check) yarn l:all && yarn ct:all ;;
    fix) yarn lw:all ;;
    build) yarn b:all && yarn wl:all && yarn wp:all ;;
    watch)
        [ -n "${2:-}" ] || { echo "usage: ./project.sh watch <name>" >&2; exit 1; }
        ## a root script, w:<name>: a workspace finds esbuild of the root only so
        yarn "w:$2"
        ;;
    yarn) shift; yarn "$@" ;;
    shell) run bash ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
