# Sooner — Business Analysis & Product Plan (v0.4)

**Date:** 2026-08-31
**Status:** v0.4 — all decisions resolved; ready for requirements spec
**Author:** Business Analyst
**Stack:** Flutter (app) · Supabase (backend) · Next.js (admin)
**Working name:** Sooner: Countdown & Widgets

## Where the content lives

This document was split on 2026-10-27. Its content moved verbatim into the files below:
general sections into [`business-analysis/`](business-analysis/), feature-specific sections into
the matching [`features/`](features/README.md) folder. **Section numbers are unchanged**, so
every `§` reference to `business-analysis.md` in code and other docs resolves through this table.

| § | Section | File |
|---|---|---|
| §1 | **Executive Summary** | [`business-analysis/executive-summary.md`](business-analysis/executive-summary.md) |
| §2 | **Reference Product Analysis (the app being cloned)** | [`business-analysis/reference-product.md`](business-analysis/reference-product.md) |
| §2.1 | Identified original | [`business-analysis/reference-product.md`](business-analysis/reference-product.md) |
| §2.2 | Feature inventory (from `ideas/description.md` + screenshots) | [`business-analysis/reference-product.md`](business-analysis/reference-product.md) |
| §2.3 | UI patterns observed in screenshots | [`business-analysis/reference-product.md`](business-analysis/reference-product.md) |
| §2.4 | Known weaknesses (our opportunities) | [`business-analysis/reference-product.md`](business-analysis/reference-product.md) |
| §3 | **Competitive Landscape** | [`business-analysis/competitive-landscape.md`](business-analysis/competitive-landscape.md) |
| §4 | **Target Users & Jobs to Be Done** | [`business-analysis/target-users.md`](business-analysis/target-users.md) |
| §5 | **Product Scope** | [`business-analysis/product-scope.md`](business-analysis/product-scope.md) |
| §5.1 | MVP (v1.0) — parity + four differentiators | [`business-analysis/product-scope.md`](business-analysis/product-scope.md) |
| §5.2 | v1.1+ (post-launch) | [`business-analysis/product-scope.md`](business-analysis/product-scope.md) |
| §5.3 | Explicitly out of scope for v1 | [`business-analysis/product-scope.md`](business-analysis/product-scope.md) |
| §5.4 | Technical approach (locked) | [`business-analysis/product-scope.md`](business-analysis/product-scope.md) |
| §6 | **Monetization Design** | [`business-analysis/monetization.md`](business-analysis/monetization.md) |
| §6.1 | Tier structure (agreed) | [`business-analysis/monetization.md`](business-analysis/monetization.md) |
| §6.2 | Pricing (agreed, US) | [`business-analysis/monetization.md`](business-analysis/monetization.md) |
| §6.3 | Ad strategy (free tier) | [`business-analysis/monetization.md`](business-analysis/monetization.md) |
| §6.4 | Revenue model (illustrative, year 1) | [`business-analysis/monetization.md`](business-analysis/monetization.md) |
| §7 | **Non-Functional Requirements** | [`business-analysis/nfr-risks-metrics.md`](business-analysis/nfr-risks-metrics.md) |
| §8 | **Key Risks** | [`business-analysis/nfr-risks-metrics.md`](business-analysis/nfr-risks-metrics.md) |
| §9 | **Success Metrics** | [`business-analysis/nfr-risks-metrics.md`](business-analysis/nfr-risks-metrics.md) |
| §10 | **Delivery Plan** | [`business-analysis/delivery-plan.md`](business-analysis/delivery-plan.md) |
| §11 | **Decisions — Resolved** | [`business-analysis/decisions.md`](business-analysis/decisions.md) |
| §12 | **Brand Name Assessment — "Left — Event Tracker"** | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §12.1 | Availability — the name is taken, in our exact category | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §12.2 | ASO — the word is unrankable | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §12.3 | Ambiguity | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §12.4 | It does not survive localisation — and we now launch in six languages | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §12.5 | Trademark | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §12.6 | Adopted direction | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13 | **Brand Clearance — "Sooner"** | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13.1 | Category availability — clear ✅ | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13.2 | Out-of-category collisions — moderate ⚠️ | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13.3 | Localisation — neutral | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13.4 | SEO and ASO | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13.5 | Required before we commit spend | [`business-analysis/brand.md`](business-analysis/brand.md) |
| §13.6 | Fallback if clearance comes back hostile | [`business-analysis/brand.md`](business-analysis/brand.md) |
| — | **Sources** | [`business-analysis/sources.md`](business-analysis/sources.md) |
