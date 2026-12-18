# Hello

A Firefox extension with a toolbar button whose popup greets the user with the extension's name and version, read with `browser.runtime.getManifest()`. It is the smallest extension that uses the WebExtension API, and serves as the template for new extensions in mozilla-monorepo.

`src/` contains the manifest (Manifest V3), the popup and the icon; `yarn b:hello` writes the extension to `dist/`.

## Creating a new extension from the template

1. Copy `packages/hello` to `packages/<name>` and rename the package in its `package.json` to `@aljazmc/<name>`, giving it its own `description` and `repository.directory`.
2. Give it a distinct `name` and `browser_specific_settings.gecko.id` in `src/manifest.json`.
3. Add `b:<name>`, `ct:<name>`, `wl:<name>` and `wp:<name>` scripts to the root `package.json`, and the package to the `references` of the root `tsconfig.json`.
