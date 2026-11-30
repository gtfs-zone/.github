---
status: accepted
date: 2026-11-27
---

# Every feed from every source, shown on sites.gtfs.zone

## Context and Problem Statement

[0002](0002-sites-replaces-list.md) moved the catalog's pages to
sites.gtfs.zone and kept list.gtfs.zone as redirects. The catalog still
dropped or joined entries on weak evidence: rows that were down, outdated
or looked alike could disappear from what gtfs.zone shows. What does the
catalog publish, how far does it join entries, and what is left of
list.gtfs.zone?

## Decision Drivers

- A feed that a source lists must be findable, whatever its state
- A wrong join hides a feed; a missed join only shows it twice
- One public front end for the catalog

## Considered Options

- Keep 0002 as is: filter and join in the catalog, redirect list.gtfs.zone
- Publish every entry, join only on evidence, drop list.gtfs.zone entirely

## Decision Outcome

Chosen option: publish every entry, join only on evidence, drop
list.gtfs.zone.

- **Every feed from every source.** The catalog, its artifacts and the
  mirror carry every GTFS and GTFS Realtime entry of every source, fetchable
  or not, with every field the source gives. Fetching is a direct GET only;
  special URL kinds are listed, not handled. Entries that are down,
  unfetchable, outdated or duplicated are reported, not filtered. Each
  source's entry count is accounted for: published, or excluded with a
  reason.
- **Joins are rare.** Entries are joined into one feed only on evidence that
  they are the same feed. Agency matching (names, fingerprints) happens
  downstream of the feed list: overlaps are published, never joined, and
  never hide a feed from search.
- **The mirror stays unopinionated.** `gtfs-zone-feed-list` main is a
  byte-for-byte copy of the artifacts plus a README of counts. No curation,
  ranking or merging there.
- **sites.gtfs.zone is the UI for the catalog.** The landing page is a map
  and a list of feeds, filtered by one search. One row per feed; every
  catalog feed is a row, with or without a site. No state or realtime
  filters; rows keep their state badge and role chips.
- **Places are tags.** Every feed is tagged by country, region and
  locality. Matching places come first in search results; picking one adds
  it as a chip, and several chips narrow together (AND).
- **The map is a globe of the actual routes**, made small enough to load.
  This replaces 0002's choropleth. No clustered feed points; feeds without
  a place are counted, never hidden.
- **Where an agency is listed.** A feed page names, per agency, every other
  feed that lists it and the catalogs each of those comes from.
- **list.gtfs.zone is gone**, with every reference to it: no app, no
  redirect, no links. Changelogs keep their history.

From 0002, these still hold: feed-catalog writes no HTML or sitemap and
sites owns every page; `gtfs-zone-feed-list` main is the data mirror; and
web-common keeps `feed-catalog`, `feed-badges` and `feed-search`.

### Consequences

- Good, because no feed a source lists is hidden by a filter or a join.
- Good, because overlaps between catalogs are visible instead of merged
  away.
- Good, because there is one front end and no redirect to maintain.
- Bad, because search and the map must stay usable with every entry,
  including dead and duplicate ones.
- Bad, because old list.gtfs.zone links stop working.

## More Information

Supersedes [0002](0002-sites-replaces-list.md). Feed state and naming stay
as in [0004](0004-feed-state-and-naming.md).
