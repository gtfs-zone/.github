---
status: accepted
date: 2026-12-26
---

# Datasets are described as standard Data Packages

## Context and Problem Statement

[0016](0016-dataset-buckets.md) has each dataset describe itself in a
`dataset.json`, a format made up for it. The realtime archive's daily packages
already describe themselves in an existing standard. Should the datasets have a
format of their own?

## Decision Drivers

- No format of ours where a standard exists
- The same kind of description at every level: a dataset, and a day of it
- Existing tools can read and check it

## Considered Options

- Keep `dataset.json`
- [Data Package](https://datapackage.org/standard/data-package/), version 2

## Decision Outcome

Chosen option: Data Package, because it is an existing standard that the
archive's daily packages already use.

- **Descriptor.** Each dataset has a `datapackage.json`, one package per
  dataset, still written last in a publish run. A bucket with two datasets has
  two. `created` is when the data was last published, in UTC. Optional fields
  are left out when unknown.
- **Extra fields.** What the standard has no field for goes under `gtfs_zone`,
  the key the daily packages already use:
  - `generators`, required: the code that made the data, the publishing repo
    first, with versions read from what is installed
  - `index`, `feed_url` and `documentation`, left out when unknown

  A field the standard has is never repeated there.
- **List.** `https://gtfs.zone/data/datapackage.json` lists every dataset, as a
  [Data Catalog](https://datapackage.org/recipes/data-catalog/).
- **No compatibility layer.** `dataset.json`, its schema and
  `https://gtfs.zone/data/index.json` are removed.

### Consequences

- Good, because the standard documents the format, and its profile checks it.
- Good, because the data says which version of the code made it.
- Bad, because a few fields are not standard, and other tools ignore them.
- Bad, because a package describes one dataset, so timetables and route lines
  need a descriptor each.

## More Information

Amends [0016](0016-dataset-buckets.md): only its descriptor changes. Buckets,
hosts and links stay as decided there. The fields are explained at
<https://gtfs.zone/data/format/>.
