---
status: accepted
date: 2026-12-11
---

# Sites renders with TypeScript, released apart from its data

## Context and Problem Statement

timetable-sites builds each site in one Python step: it parses the GTFS
zip, makes the timetables and renders every page with Jinja. Timetable
logic is written twice: `timetable.py`, `strip.py` and `colors.py` port
gtfs-zone-web-common's TypeScript, and the maps are drawn from data only
the Python side makes. Each site carries its own `style.css` and `map.js`,
and the skip key holds the package version, so a CSS fix rebuilds all 16
shards (median 34 min each, up to 106). Every page is also a function of
the build date: timetables are windowed `horizon_days` from today, so each
daily run rewrites nearly every object in the bucket, about 6.9M R2 Class A
operations a month (about $27 past the free 1M), most of them the 22,716
route pages. How do sites' data and pages split so that each changes only
when its input does?

## Decision Drivers

- One implementation of stop order, strips, colors, day types and maps
- A frontend release never refetches or reparses GTFS
- The bucket changes only when a feed or the frontend changes
- Search engines get the text they need in the HTML, without JavaScript
- R2 writes inside the free tier

## Considered Options

- Keep the Python build; cache the pages that did not change
- Python data and TypeScript pages, each released on its own
- Render every page on request behind a cache (a Cloudflare Worker)

## Decision Outcome

Chosen option: Python data and TypeScript pages, each released on its own.

- **Data.** A Dagster asset per shard turns a schedule from the store
  (by sha256) into versioned site data JSON under `_data/<slug>/`, with a
  `DATA_SCHEMA` number. It holds the feed's whole service, never a window
  from today, and reruns only when the sha256, `DATA_SCHEMA` or the
  catalog's entry for the feed changes. The schema is a JSON Schema and
  TypeScript types committed in timetable-sites; the Python writer and the
  TypeScript reader both target it. Facts, catalog resolution (slugs,
  aliases, shards), the content report, `_lines/` and `routes_tiles` stay
  Python.
- **Pages.** TypeScript renders the pages with Astro (static output) and
  gtfs-zone-web-common, with islands for the map, timetables, search,
  live times and realtime. JS and CSS go to `_app/` by content hash,
  immutable. Tailwind and daisyUI are kept. A page asset per shard renders
  with Node, eager on the data and on each frontend release; its skip key
  per site is (data hash, frontend version), and it uploads only files
  whose bytes changed.
- **No Python ports.** `timetable.py`, `strip.py`, `colors.py` and the map
  code in `maps/` are deleted with the Jinja pages; their logic lives once,
  in web-common where it is generic, else in sites' TypeScript. Sites'
  gettext catalogs move to web-common's i18n format with their keys kept,
  which ends the two catalog formats [0003](0003-i18n.md) recorded.
- **One page per feed, no route pages.** A feed's page (one per language)
  is the one page search engines index for it: every route's name,
  endpoints, day types and stops are in its HTML, and a route's timetable
  is built in the browser when it is opened. Route page URLs go with no
  redirect. The root, country, sources and fares pages stay.
- **No date in stored objects.** Nothing written to the bucket depends on
  the build date. The browser takes the `horizon_days` window from today,
  builds the timetables and marks a route expired or upcoming. A sitemap
  `lastmod` moves only when a page's content does.

### Consequences

- Good, because a CSS or JS fix is a frontend release that renders pages
  without touching GTFS, and writes only the pages whose bytes changed.
- Good, because a day with no feed change writes nothing but shard state.
- Good, because the timetable, strip and color logic has one home and one
  set of tests.
- Bad, because the page build needs Node in the image next to Python, and
  a full rerender of every site has to be measured before cutover.
- Bad, because a timetable needs JavaScript to be read, where the route
  pages needed none; the feed page's HTML carries each route's summary
  instead.
- Bad, because the 22,716 route URLs drop out of search, and inbound links
  to them break.

## More Information

- Design: `docs/frontend-rewrite.md` in gtfs-zone-timetable-sites
- Amends [0003](0003-i18n.md) for timetable-sites
- Request-time rendering in a Cloudflare Worker stays the fallback if a
  full rerender is too slow
