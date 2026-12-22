# Releasing with release-please

Why: [ADR 0015](adr/0015-release-please.md). On every push to `main`,
release-please opens or updates one release PR with the version bump and the
changelog. Merging it creates the `v<version>` tag and the GitHub release, and
the tag starts the deploy workflow as before.

## Files in a repo

`.github/workflows/release-please.yml`, from the "gtfs.zone release-please"
[workflow template](../workflow-templates/release-please.yml):

```yaml
jobs:
  release-please:
    uses: gtfs-zone/.github/.github/workflows/release-please.yml@<sha> # main
    secrets:
      app-client-id: ${{ vars.RELEASE_APP_CLIENT_ID }}
      app-private-key: ${{ secrets.RELEASE_APP_PRIVATE_KEY }}
```

`.release-please-manifest.json`, seeded with the version of the last tag:

```json
{ ".": "0.15.0" }
```

`release-please-config.json`, here for a node repo:

```json
{
  "$schema": "https://raw.githubusercontent.com/googleapis/release-please/main/schemas/config.json",
  "release-type": "node",
  "include-component-in-tag": false,
  "bump-minor-pre-major": true,
  "packages": {
    ".": {}
  },
  "changelog-sections": [
    { "type": "feat", "section": "New Features", "hidden": false },
    { "type": "fix", "section": "Bug Fixes", "hidden": false },
    { "type": "perf", "section": "Performance Improvements", "hidden": false },
    { "type": "revert", "section": "Reverts", "hidden": true },
    { "type": "docs", "section": "Documentation", "hidden": false },
    { "type": "refactor", "section": "Code Refactoring", "hidden": false },
    { "type": "test", "section": "Automated Testing", "hidden": false },
    { "type": "build", "section": "Build System", "hidden": false },
    { "type": "ci", "section": "CI Improvements", "hidden": false },
    { "type": "chore", "section": "Chores", "hidden": false }
  ]
}
```

`include-component-in-tag` must be `false`: a node repo otherwise gets tags
like `gtfs-zone-homepage-v0.16.0`, which match no `v*` trigger.

| Repo | `release-type` | `extra-files` of package `"."` |
| --- | --- | --- |
| node | `node` | none |
| python | `python` | `uv.lock` |
| python and node | `python` | `uv.lock` and `package.json` |
| neither | `simple` | none |

Both extra files, with the project name as it appears in `uv.lock`. The
`.value` in the path is required: without it nothing matches and the lock
file silently keeps the old version.

```json
"packages": {
  ".": {
    "extra-files": [
      {
        "type": "toml",
        "path": "uv.lock",
        "jsonpath": "$.package[?(@.name.value=='gtfs-zone-crimes')].version"
      },
      { "type": "json", "path": "package.json", "jsonpath": "$.version" }
    ]
  }
}
```

## Moving a repo from `cz bump`

1. Add the three files above. The manifest version must have a `v<version>`
   tag, which marks where the first changelog starts.
2. Add `.mise.toml` if it is missing: the shared check workflows install their
   tools from it. Use Python 3.13, which all images run, and the node and pnpm
   versions of the sibling repos; `packageManager` in `package.json` must name
   the same pnpm.
3. Put a `# Changelog` heading at the top of `CHANGELOG.md`. Without it,
   release-please inserts the new entry below the latest one.
4. Delete `.github/workflows/release.yml`, and `.cz.toml` or the
   `[tool.commitizen]` table. The commitizen commit-msg hook stays; it needs
   no configuration. So does `cz` in knip's `ignoreBinaries` while
   `package.json` has a `commit` script.
5. Pin every org workflow to the commit the
   [templates](../workflow-templates) use, and set `sign-off: true` on
   `commit-check.yml`. An inline commit job becomes a call to it, which
   renames the check from `commits` to `commits / commits`. Required checks in
   [settings/rulesets.json](../settings/rulesets.json) must match the new
   names. Call `agents-check.yml` only if `AGENTS.md` has the shared block.
6. Replace `cz bump` in `CONTRIBUTING.md`, `AGENTS.md` and `README.md` with
   the release PR, and `pnpm commit` with `pnpm commit -- -s` (or
   `git commit -s`).
7. Add the "gtfs.zone CI security" template, and a `.github/zizmor.yml` that
   accepts org workflow refs, which are pinned to a `main` commit. List only
   the callers the repo has:

   ```yaml
   rules:
     ref-version-mismatch:
       ignore:
         - check.yml
         - ci-security.yml
         - deploy.yml
         - release-please.yml
         - screenshots.yml
         - vuln-scan.yml
   ```

   zizmor also asks for two changes in deploy workflows. A local reusable
   workflow is called as `$/.github/workflows/check.yml`, not `./`; actionlint
   does not know `$/` and reports it, which can be ignored. A tag build that
   deploys uses no package-manager cache (`package-manager-cache: false` in
   `setup-node`).

Steps 5 and 7 can fail on existing content: unsigned commits in open PRs, and
workflow or licensing findings. Fix those in the same PR.

The first release PR also brings the first GitHub release, and tags are
lightweight from then on, where `cz bump` made annotated ones. `git describe`
needs `--tags` to see them.

Every visible type in `changelog-sections` leads to a release PR, so a lone
`ci:` commit proposes a patch release. Leave the PR open until a release is
wanted; it collects what lands in the meantime. To force a version, put
`Release-As: 1.0.0` in the footer of a commit.

## Beta track

For a repo with a `/beta/` track ([ADR 0012](adr/0012-release-tracks.md)),
add to the config:

```json
"versioning": "prerelease",
"prerelease-type": "beta.0",
"prerelease": false
```

- With `"prerelease": false`, releases are stable: `0.5.6` to `0.6.0`.
- To start a beta, merge a PR that sets it to `true`. Release PRs then
  propose `0.6.0-beta.0`, `0.6.0-beta.1` and so on.
- To promote, merge a PR that sets it back to `false`. The next release PR
  proposes `0.6.0`. Its changelog entry only lists commits since the last
  beta, whose own entries stay below it.

While a beta is open, `main` cannot release a stable fix.

## Moving a repo to OpenRail

Two lines change in `.github/workflows/release-please.yml`, once the
OpenRail releaser app is installed on the repo:

```yaml
      app-client-id: ${{ secrets.RELEASER_CLIENT_ID }}
      app-private-key: ${{ secrets.RELEASER_PRIVATE_KEY }}
```

The config, manifest, tags and other workflow callers stay as they are.
