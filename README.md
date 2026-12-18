# mozilla-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Firefox: 142+](https://img.shields.io/badge/Firefox-142%2B-ff7139?logo=firefoxbrowser&logoColor=white)](https://www.mozilla.org/firefox/)
[![Manifest: V3](https://img.shields.io/badge/manifest-V3-0a7bbb)](https://developer.mozilla.org/en-US/docs/Mozilla/Add-ons/WebExtensions/manifest.json)
[![web-ext: 10](https://img.shields.io/badge/web--ext-10-20123a?logo=mozilla&logoColor=white)](https://github.com/mozilla/web-ext)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#continuous-integration)

A monorepo of Firefox extensions. Each extension is a Yarn 4 workspace in `packages/`, written in TypeScript, bundled with esbuild, and checked and packed with Mozilla's [web-ext](https://github.com/mozilla/web-ext).

| Package                 | Extension                                                                 |
| ----------------------- | ------------------------------------------------------------------------- |
| [hello](packages/hello) | A toolbar button whose popup says hello; the template for new extensions. |

## Usage

Node and Yarn run in Docker, in [`aljazmc/node-debian`](https://hub.docker.com/r/aljazmc/node-debian), the same image the CI uses, so nothing needs to be installed on the host:

```sh
./project.sh install        # install the dependencies
./project.sh check          # lint and check the formatting and the types
./project.sh fix            # apply the linter's and the formatter's fixes
./project.sh build          # build, lint with web-ext and pack every extension into
                            # packages/<name>/web-ext-artifacts/<name>-<version>.zip
./project.sh watch hello    # rebuild packages/hello/dist/ on every change, until Ctrl-C
./project.sh yarn <args>    # run any Yarn command, e.g. ./project.sh yarn wl:hello
./project.sh clean [-n]     # remove the dependencies and the builds (-n only lists them)
./project.sh shell          # open a shell in the container
```

`docker-compose.yml` runs every command as the host user on the repository, so the files it writes belong to that user, and keeps the dependencies in `.yarn/cache`. The image is pinned by tag and digest.

To try an extension, run `./project.sh watch <name>`, open `about:debugging#/runtime/this-firefox` in Firefox, choose _Load Temporary Add-on…_ and select `packages/<name>/dist/manifest.json`. _Reload_ on the same page picks up each rebuild. A new extension needs its own `w:<name>` script in the root `package.json`, following `w:hello`.

`clean` removes only files that git ignores and does not track, so it never touches a committed file or a secret. It works from any directory and prints nothing unless something fails.

## Continuous integration

The CI runs locally only, with [act](https://github.com/nektos/act):

```sh
gh act --trust-project-actrc
```

act reads `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/node-debian`. Without `--trust-project-actrc`, act ignores the container options in `.actrc`, which mount the output volume. The workflow lints, checks the types, builds every extension, lints and packs it with web-ext, and copies the zip files to the `mozilla-monorepo-ci` Docker volume, under `build/`.

## GitHub workflows

`.github/workflows/` contains the equivalent workflows for GitHub, running on `ubuntu-latest`. They stay commented out until the accounts on the target sites are ready, except for these jobs:

- `scripts` in `ci.yml`, which runs Ruff and ShellCheck on every push and pull request;
- `lint` in `publish.yml`, which runs ShellCheck when the workflow is started manually;
- `lint` in `updates.yml`, which runs ShellCheck every Monday.

Once enabled, `ci.yml` lints, checks the types, builds and packs on every push and pull request; `updates.yml` checks every Monday for vulnerable and outdated dependencies; and `publish.yml` submits an extension to addons.mozilla.org with `web-ext sign` when started manually. The header of each file lists what has to be set up first.

## License

Released under the [MIT License](LICENSE).
