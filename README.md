# mozilla-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Firefox: 142+](https://img.shields.io/badge/Firefox-142%2B-ff7139?logo=firefoxbrowser&logoColor=white)](https://www.mozilla.org/firefox/)
[![Manifest: V3](https://img.shields.io/badge/manifest-V3-0a7bbb)](https://developer.mozilla.org/en-US/docs/Mozilla/Add-ons/WebExtensions/manifest.json)
[![web-ext: 10](https://img.shields.io/badge/web--ext-10-20123a?logo=mozilla&logoColor=white)](https://github.com/mozilla/web-ext)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#ci)

Firefox extensions, one Yarn 4 workspace an extension in `packages/`, written in TypeScript, bundled with esbuild and checked and packed with Mozilla's [web-ext](https://github.com/mozilla/web-ext).

| Package                 | Extension                                                                 |
| ----------------------- | ------------------------------------------------------------------------- |
| [hello](packages/hello) | A toolbar button whose popup says hello, the template for new extensions. |

## Running things

Node and Yarn run in Docker, in [`aljazmc/node-debian`](https://hub.docker.com/r/aljazmc/node-debian), the image of the CI, nothing is installed on the host:

```sh
./project.sh install        # install the packages
./project.sh check          # lint, check the formatting and the types
./project.sh fix            # write the fixes of the linter and the formatter
./project.sh build          # build, lint with web-ext and pack every extension:
                            # packages/<name>/web-ext-artifacts/<name>-<version>.zip
./project.sh watch hello    # rebuild packages/hello/dist/ on every change, until Ctrl-C
./project.sh yarn <args>    # any yarn command, e.g. ./project.sh yarn wl:hello
./project.sh clean [-n]     # remove the packages and the builds (-n only lists it)
./project.sh shell          # a shell in the container
```

`clean` removes only what git ignores and does not track, so never a committed file or a secret, works from whichever directory it is run, and prints nothing unless something fails.

`docker-compose.yml` runs them as the host user on the repository, and keeps the packages in `.yarn/cache`.

To try an extension, run `./project.sh watch <name>`, open `about:debugging#/runtime/this-firefox` in Firefox, choose _Load Temporary Add-on…_ and pick `packages/<name>/dist/manifest.json`; _Reload_ there picks up a rebuild. A new extension adds its `w:<name>` script to the root `package.json`, like `w:hello`.

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/node-debian`. It lints, checks the types, builds every extension, lints it with web-ext, packs it and copies the zip into the `mozilla-monorepo-ci` Docker volume, under `build/`.

`.github/workflows/` has the same for GitHub, commented out until the accounts on the websites are ready, but for the job `scripts` of `ci.yml`, which already runs ruff and ShellCheck, and the jobs `lint` of `publish.yml` and `updates.yml`, ShellCheck, the first by hand before publishing, the second every Monday with the ShellCheck of the runner: `ci.yml` lints, checks the types, builds and packs on every push and pull request, `updates.yml` checks every Monday for vulnerable and newer packages, and `publish.yml` submits an extension to addons.mozilla.org with `web-ext sign`, by hand. The head of each file says what to set up first.

## License

[MIT](LICENSE)
