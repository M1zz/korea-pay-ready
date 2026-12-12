# 0004. Stores on the Card OK map come from Apple Maps

Date: 2026-12-13
Status: Accepted. Replaces the bundled merchant list.

## Context
The map shipped with three bundled "Sample Store" entries. Placeholder stores are not something
a visitor can use, and App Review treats them as an incomplete app. We have no merchant dataset
of our own yet, and inventing one would break the rule against made-up facts.

## Decision
- The map shows Apple Maps' own points of interest (places where people pay). Tapping one opens
  its payment sheet. There is no bundled or seeded merchant list.
- A store's id is `PlaceID`: `poi:<lat>,<lng>` with five decimals, built from the coordinate of
  the Apple Maps place (`MKMapItemRequest(feature:)`), which is the same for every visitor.
  With no connection the tapped point's coordinate is used instead.
- Because the id holds the coordinate, a `PaymentReport` alone is enough to draw a status marker;
  the CloudKit schema from 0003 is unchanged.
- Reports carry no store name. `PlaceDirectory` keeps the names this iPhone has seen and, for a
  store first seen through someone else's report, asks Apple Maps for the place at that exact
  coordinate. Each visitor therefore sees names in their own language.
- `Merchant` is now `id, name?, latitude, longitude, source`.

## Consequences
- Every store on the map is real; a new install with no reports still has a working map.
- Reports made offline on a store nobody has opened online may get a slightly different id
  and not merge with later reports. Accepted for now.
- If Apple moves a place's coordinate, its old reports stay at the old point and age out in 30 days.
- Reports with ids from before this decision (`sample-…`) are ignored.
- iOS 18's `MKMapItem.Identifier` would be a sturdier key; revisit when iOS 17 support is dropped.
