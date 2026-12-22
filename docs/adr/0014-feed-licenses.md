---
status: accepted
date: 2026-12-22
---

# Publish feed data unless its license says no

## Context and Problem Statement

Several gtfs.zone projects republish data derived from feeds: timetables and
shapes on sites, recorded realtime in rt-archive, station bundles in stations.
On 2026-12-21, 2,470 of the 5,185 feeds whose schedule was up had a license URL
in the catalog, and many of those were custom terms. Which feeds may be
republished, and what must be shown with them?

## Considered Options

- Only feeds with a recognized open license
- Every feed, unless it is marked as not allowing redistribution
- Every feed, whatever its license says

## Decision Outcome

Chosen option: every feed, unless it is marked as not allowing redistribution.
This is what Transitland does: its server refuses downloads and exports only
for `redistribution_allowed: no`, and treats a missing or unknown value as
allowed.

- **One source.** feed-catalog collects license metadata and publishes it per
  feed in `feeds.json`. No other project keeps a license list.
- **What is collected.** License URL, SPDX id, attribution text and
  instructions, and the Transitland Atlas flags (`redistribution_allowed`,
  `create_derived_product`, `commercial_use_allowed`,
  `use_without_attribution`, `share_alike_optional`), as each source gives them.
- **What blocks.** `redistribution_allowed: no` on any of a feed's schedule
  entries blocks its schedule, and on any of its realtime entries its realtime.
  Neither blocks the other. A blocked feed stays listed with its link and the
  reason; its blocked content is not republished. The other flags are shown,
  never enforced.
- **Removal.** We keep no removal list. A publisher asks the catalogs that list
  the feed, and the next catalog run follows: a "no" in any one of them blocks
  what it covers, and a feed gone from all of them is gone here. Feed pages link
  to each catalog entry, so a publisher can see where to ask.
- **Credit.** Everything republished names the publisher, links the feed and
  its license, and shows the required attribution text. An unknown license is
  shown as unknown, never as open.
- **Responsibility.** Every dataset says that the feed's own terms apply, that
  users must check them, and that our license data may be wrong or incomplete.
- **OSM.** OpenStreetMap data is ODbL 1.0 and stays in files of its own.

### Consequences

- Good, because coverage is not cut by missing metadata.
- Good, because one catalog field stops a feed in every project.
- Bad, because some publishers with unrecorded restrictions will be
  republished until they or we notice. This accepts a legal risk.
- Bad, because a removal takes effect only once the source catalog acts.
- Bad, because users must check the terms themselves before reusing data.

## More Information

- [transitland-lib](https://github.com/interline-io/transitland-lib),
  `server/rest/feed_version_download.go`
- [Transitland terms](https://www.transit.land/terms)
