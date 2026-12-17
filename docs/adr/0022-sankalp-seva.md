# ADR-0022: Sankalp Seva

Date: 2026-12-17 · Status: accepted

## Context
The client wants a "Sankalp Seva" booking: the pilgrim picks a sankalp (health, marriage, santan, …),
and a pandit takes the sankalp and chants a mantra a set number of times. The pandit (vendor) manages
which mantra, jaap count and pandit name belong to each category.

## Decision
- The service itself is an experience of kind `sankalp` (vendor type pandit/experience), so slots,
  pricing, checkout, cancellation and payouts reuse the experience order flow.
- Categories are a fixed catalogue in `inventory/sankalp-catalogue.ts` (12 keys, en/hi names);
  `GET /v1/sankalp/categories` returns them with live mantra counts.
- Mantras live in `sankalp_mantras` (owned by inventory): per vendor + category, name, text, meaning,
  jaap count, pandit name, active flag. Vendors manage them via `/v1/vendors/:vid/sankalp-mantras`.
- A sankalp booking must carry `sankalpCategory`; the vendor's active mantra for that category is
  snapshotted into `orders.details.experience.sankalp`, so later edits do not change past orders.

## Consequences
No new order type or money flow. Prices still come from the experience listing ("after temple
confirmation" copy is presentation only).
