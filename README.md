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

Node and Yarn run in Docker, nothing is installed on the host:

```sh
docker run --rm -it -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w aljazmc/node-debian:26.15.0-20261217 bash
yarn install
yarn l:all         # lint and check the formatting
yarn lw:all        # write the fixes
yarn ct:all        # check the types
yarn b:all         # build every extension into packages/<name>/dist/
yarn wl:all        # lint the builds with web-ext
yarn wp:all        # pack them into packages/<name>/web-ext-artifacts/<name>-<version>.zip
```

To try an extension, open `about:debugging#/runtime/this-firefox` in Firefox, choose _Load Temporary Add-on…_ and pick `packages/<name>/dist/manifest.json`.

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/node-debian`. It lints, checks the types, builds every extension, lints it with web-ext, packs it and copies the zip into the `mozilla-monorepo-ci` Docker volume, under `build/`.

## License

[MIT](LICENSE)
