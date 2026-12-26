---
status: accepted
date: 2026-12-24
---

# Each dataset in its own bucket, indexed at gtfs.zone/data

## Context and Problem Statement

Several repos publish datasets: the feed catalog, timetables, route lines,
recorded realtime, feed crimes. Each has its own host, and some hosts show an
error at their root. Apps name datasets without linking to them. Where does a
dataset live, and how does someone find it?

## Decision Drivers

- One repo's job cannot damage another repo's data
- One place to find every dataset
- A new dataset takes little work to publish and list

## Considered Options

- One shared bucket on data.gtfs.zone
- A bucket per dataset, with the descriptors in a central bucket
- A bucket per dataset, each describing itself, indexed by the homepage

## Decision Outcome

Chosen option: a bucket per dataset, each describing itself, indexed by the
homepage, because it isolates the writers and still gives one entry point.

- **Buckets.** A bucket holds the output of one repo. Closely related datasets
  of that repo, and pages rendered from them, may share it. A write key is
  scoped to one bucket. Screenshots, backups and builds get buckets of their
  own.
- **Descriptor.** Each bucket has a `dataset.json` at the dataset's base URL,
  written last in a publish run, so it never names files that are not there
  yet. Version 1 is `{"version": 1, "datasets": [...]}`, with per dataset:
  - required: `id` (permanent), `modified` (UTC), `files` (the few entry
    files, each with `path`, `type`, `bytes` and, where cheap to compute,
    `sha256`) and `source` (the repo)
  - left out when unknown: `index` (URL of the full file index), `feed_url`
    (URL template with `{feedId}`), `license` and `attribution`

  Readers ignore fields they do not know. Titles and descriptions live in the
  homepage.
- **Index.** `https://gtfs.zone/data/` reads the descriptors and stores no
  data. Each dataset has a page at `https://gtfs.zone/data/<id>/`.
- **Hosts.** On a host that serves only data, `/` and folder paths redirect to
  the dataset's page, and a missing file is a 404. Public data allows
  cross-origin GET from any origin.
- **Links.** An app that names a dataset links to its page.

### Consequences

- Good, because data can change host without changing its public page.
- Good, because a new dataset needs only a bucket, a descriptor and one
  homepage entry.
- Bad, because there are more hosts, keys and probes to maintain.
- Bad, because globe.gtfs.zone's data and page jobs share a bucket and can
  still write each other's files.

## More Information

- [0011](0011-what-gtfs-zone-shows.md) covers which feeds are shown and the
  catalog's UI. This ADR covers where datasets live and how they are listed.
- [0013](0013-sites-frontend-apart-from-data.md) splits the timetable data from
  the pages rendered from it. Both stay in one bucket under the rule above.
- [0014](0014-feed-licenses.md) decides which feed data may be published and
  how it is credited. A descriptor's `license` does not replace a feed's own
  terms.

2026-12-26: [0017](0017-data-package-descriptors.md) replaces `dataset.json`
with a standard Data Package descriptor. The rest is unchanged.
