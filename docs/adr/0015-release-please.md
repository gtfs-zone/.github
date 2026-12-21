---
status: accepted
date: 2026-12-22
---

# Releases through release-please

## Context and Problem Statement

[0005](0005-pr-flow.md) has `cz bump` push the bump commit and tag straight to
`main`, past the ruleset. OpenRail projects, where gtfs-zone-editor already
lives and other repos may follow, release with release-please. How do the
gtfs-zone repos release so that a later move changes little?

## Decision Drivers

- A repo can move to OpenRail by swapping credentials, not its release setup
- A release goes through a PR and its required checks like any other change
- Repos stay in the gtfs-zone org for now, with its own app
- Tags stay `v<version>`, which the deploy workflows trigger on

## Considered Options

- Keep `cz bump` until a repo moves
- release-please, a copy of the workflow per repo
- release-please, as a reusable workflow in this repo

## Decision Outcome

Chosen option: release-please as a reusable workflow
([0008](0008-reusable-workflows.md)), because a caller then differs from an
OpenRail one only in two credential lines.

- `release-please.yml` runs on each push to `main` with a token of the
  `gtfs-zone-release` app, which needs write access to contents and pull
  requests. A PR or tag made with `GITHUB_TOKEN` would start no checks and no
  deploy.
- [release-please.md](../release-please.md) holds the files each kind of repo
  needs and the steps to move from `cz bump`.
- commitizen stays, for checking commit messages only.
- `commit-check.yml` can require a `Signed-off-by` line (`sign-off: true`).
  Bots are exempt, release PRs included: a bot cannot certify the DCO, and
  release-please's `signoff` option would put an org-specific identity in
  every config.
- `ci-security.yml` runs zizmor and REUSE.
- The beta track of [0012](0012-release-tracks.md) becomes a setting in the
  config, switched by a PR, in place of the workflow's `prerelease` input.
- `release.yml` and the app's ruleset bypass stay until no repo calls
  `release.yml`. Then both go: release-please only pushes its own branch and
  tags, which the `main` ruleset does not cover.

### Consequences

- Good, because the next version and changelog are visible before a release.
- Good, because nothing needs to bypass the ruleset once every repo has moved.
- Bad, because a release takes a merge in addition to the change itself, and
  almost any commit type opens a release PR.
- Bad, because the changelog of a promoted beta no longer merges the entries
  of its prereleases.

## More Information

Replaces the release bullet of [0005](0005-pr-flow.md) and the `cz bump` steps
of [0012](0012-release-tracks.md).
