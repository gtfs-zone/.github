---
status: accepted
date: 2026-12-09
---

# Stable and beta release tracks

## Context and Problem Statement

A versioned deploy ([0006](0006-versioned-deploys.md)) serves the newest
release at the root and older ones under `/v/<version>/`. A change can only
reach users by becoming the release everyone gets. How does a newer version
reach the users who want it early, without moving everyone else?

## Decision Drivers

- Stable users only get a version someone chose to promote
- Early users get a fixed version to report problems against
- Versions, tags and changelogs stay with the tools already in use
  (commitizen, semver)
- Data written by any served build can be exported from that build

## Considered Options

- Source of the newer track: prerelease tags, or every push to main
- Location: a path of the same origin (`/beta/`), or its own origin
  (`beta.edit.gtfs.zone`)

## Decision Outcome

Chosen option: prerelease tags, served at `/beta/` on the same origin.

- A prerelease is `cz bump --prerelease beta`, run through the release
  workflow's `prerelease` input: `v0.50.0-beta.0`, then `-beta.1`. A plain
  `cz bump` finalizes it to `v0.50.0` and merges its changelog entries
  (`version_scheme = "semver2"`, `changelog_merge_prerelease = true`).
- Every production deploy resolves both tracks from the tags, sorted by
  semver: stable is the newest release tag, served at the root; beta is the
  newest tag of any kind, served at `/beta/`. Beta is stable's version until
  a prerelease is tagged.
- Prereleases are kept builds under `/v/<version>/` like releases, with the
  same retention, and both tracks' versions are always kept.
- `/versions.json` lists both tracks, with `track: "stable" | "beta"`, then
  the other kept builds. The version menu labels the tracks and marks the
  build it is running by its URL path, so a version served at several paths
  is marked once.

### Consequences

- Good, because a release is a promotion: stable only moves on a plain bump.
- Good, because a feed moves between stable and beta without an export,
  as with the kept builds.
- Bad, because beta shares storage with stable: a beta that changes the
  storage format makes stable show its newer-data notice, which links to
  `/beta/`, until the format reaches stable.
- Bad, because every deploy builds two tags.

## More Information

Amends [0006](0006-versioned-deploys.md), whose root is now the stable track.

2026-12-22: [0015](0015-release-please.md) makes prereleases with
release-please instead of `cz bump`. The tags and tracks are unchanged.
