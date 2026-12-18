#!/bin/bash

## Node and Yarn of mozilla-monorepo, in Docker (aljazmc/node-debian, as in the CI):
##
##   ./project.sh install         install the packages
##   ./project.sh check [name]    lint, check the formatting and the types, and build, lint
##                                with web-ext and pack every extension, or one, as the CI
##                                and the release workflow do
##   ./project.sh fix             write the fixes of the linter and the formatter
##   ./project.sh build           build, lint with web-ext and pack every extension, as
##                                the CI does: packages/<name>/web-ext-artifacts/*.zip
##   ./project.sh watch <name>    rebuild packages/<name>/dist/ on every change
##   ./project.sh yarn <args>     any yarn command, e.g. ./project.sh yarn wl:hello
##   ./project.sh clean [-n]      remove the packages and the builds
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

## check [package]: lints the repository and checks its formatting and types, the
## tooling every extension shares, then builds every extension of
## .github/packages.sh, or the one given, lints it with web-ext and packs it, as
## the release workflow does
check() {
    local packages=() package
    if [ -n "${1:-}" ]; then
        .github/packages.sh path "$1" > /dev/null
        packages=("$1")
    else
        mapfile -t packages < <(.github/packages.sh list)
    fi
    yarn l:all
    yarn ct:all
    for package in "${packages[@]}"; do
        ## the root scripts b:, wl: and wp:<name>: a workspace finds esbuild and
        ## web-ext of the root only so
        yarn "b:$package"
        yarn "wl:$package"
        yarn "wp:$package"
        test -s "packages/$package/web-ext-artifacts/"*"-$(.github/packages.sh version "$package").zip"
        echo "$package: ok"
    done
}

clean() {

    ## Removes the packages, Yarn's files, the builds and the packed
    ## extensions, after stopping the containers: ./project.sh clean [-n], -n
    ## listing them only; without -n it prints nothing unless something fails.
    ## It works in the repository of this script whichever directory it runs
    ## from, and removes only files git ignores and does not track, so never a
    ## committed file, a secret or the editor's and Claude's files.
    local dry=""
    case "${1:-}" in
        "") ;;
        -n | --dry-run) dry=1 ;;
        *)
            echo "usage: ./project.sh clean [-n]" >&2
            exit 1
            ;;
    esac

    local root
    root=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
    cd "$root" || exit 1
    if [[ "$(git rev-parse --show-toplevel 2> /dev/null)" != "$root" ]]; then
        echo "clean: $root is not the root of a git repository, nothing removed" >&2
        exit 1
    fi

    # whole folders, each only if git ignores it and tracks nothing in it
    local folders=(node_modules .yarn/cache) folder
    for folder in packages/*/dist packages/*/types packages/*/web-ext-artifacts packages/*/node_modules; do
        if [[ -e "$folder" ]]; then
            folders+=("$folder")
        fi
    done

    # generated files anywhere else, by name
    local files=() file
    while IFS= read -r -d '' file; do
        case "${file##*/}" in
            *.tsbuildinfo | install-state.gz | yarn.lock)
                files+=("$file")
                ;;
        esac
    done < <(git ls-files -z --others --ignored --exclude-standard -- . "${folders[@]/#/:!:}")

    local remove=()
    for folder in "${folders[@]}"; do
        [[ -e "$folder" ]] || continue
        if ! git check-ignore -q "$folder/"; then
            echo "clean: keeping $folder, git does not ignore it" >&2
        elif [[ -n "$(git ls-files -- "$folder")" ]]; then
            echo "clean: keeping $folder, git tracks files in it" >&2
        else
            remove+=("$folder")
        fi
    done
    remove+=("${files[@]}")

    if [[ -n "$dry" ]]; then
        if docker info > /dev/null 2>&1; then
            echo "would stop and remove the containers and the network"
        fi
        for file in "${remove[@]}"; do
            echo "would remove $file"
        done
        return 0
    fi

    if docker info > /dev/null 2>&1; then
        docker compose --progress quiet down --volumes --remove-orphans
    fi
    for file in "${remove[@]}"; do
        rm -rf -- "$file"
    done

}

case "${1:-}" in
    install) yarn install ;;
    check) shift; check "$@" ;;
    fix) yarn lw:all ;;
    build) yarn b:all && yarn wl:all && yarn wp:all ;;
    watch)
        [ -n "${2:-}" ] || { echo "usage: ./project.sh watch <name>" >&2; exit 1; }
        ## a root script, w:<name>: a workspace finds esbuild of the root only so
        yarn "w:$2"
        ;;
    yarn) shift; yarn "$@" ;;
    shell) run bash ;;
    clean) shift; clean "$@" ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
