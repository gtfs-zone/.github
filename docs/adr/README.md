# Architecture Decision Records

Decisions that span more than one gtfs.zone repo, in
[MADR](https://adr.github.io/madr/) format. A decision that touches only one
repo lives in that repo's `docs/adr/`. How and why: [0000](0000-record-decisions.md).

To add one, copy [template.md](template.md) to the next number, open a PR
with the change it describes, and add it below.

| ADR | Title | Status |
| --- | --- | --- |
| [0000](0000-record-decisions.md) | Record architecture decisions as MADR files | accepted |
| [0001](0001-one-fetch-per-feed-per-day.md) | One fetch per feed per day, in feed-catalog | accepted |
| [0002](0002-sites-replaces-list.md) | sites.gtfs.zone replaces list.gtfs.zone | superseded by 0011 |
| [0003](0003-i18n.md) | Internationalization without an i18n framework in the browser apps | accepted |
| [0004](0004-feed-state-and-naming.md) | One feed state and one naming rule, set by feed-catalog | accepted |
| [0005](0005-pr-flow.md) | Every change to main goes through a pull request | accepted |
| [0006](0006-versioned-deploys.md) | Versioned deploys and per-PR previews on Cloudflare Workers | accepted |
| [0007](0007-testing-policy.md) | Vitest for logic, Playwright and Argos for UI | accepted |
| [0008](0008-reusable-workflows.md) | Reusable workflows in the org repo | accepted |
| [0009](0009-renovate.md) | Dependency updates through one shared Renovate preset | accepted |
| [0010](0010-mani-and-mise.md) | mani for tasks across repos, mise for each repo's toolchain | accepted |
| [0011](0011-what-gtfs-zone-shows.md) | Every feed from every source, shown on sites.gtfs.zone | accepted |
| [0012](0012-release-tracks.md) | Stable and beta release tracks | accepted |
| [0013](0013-sites-frontend-apart-from-data.md) | Sites renders with TypeScript, released apart from its data | accepted |
| [0014](0014-feed-licenses.md) | Publish feed data unless its license says no | accepted |
| [0015](0015-release-please.md) | Releases through release-please | accepted |
| [0016](0016-dataset-buckets.md) | Each dataset in its own bucket, indexed at gtfs.zone/data | accepted |
| [0017](0017-data-package-descriptors.md) | Datasets are described as standard Data Packages | accepted |
