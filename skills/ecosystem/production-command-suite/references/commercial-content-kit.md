---
metadata:
  hermes:
    tags: [commercial, content, kitab-surgawi, compliance]
---

# Commercial Content Kit — Kitab Surgawi / ZBMaus

Use when building a promotion kit for demo products through a religious/community channel. This is a drafting and approval workflow, not a publishing workflow.

## Ordered file set

1. `00-baca-dulu-kerangka.md` — scope, two-lane model, claim limits, placeholder conventions, owner gates.
2. `01-hero-90-detik.md` — 90-second hero: shot list, VO, on-screen text, captions, thumbnail variants, platform versions.
3. `02-video-30-detik.md` — three 30-second scripts, one core message each.
4. `03-video-15-detik.md` — five 15-second scripts plus hook bank and sequencing.
5. `04-carousel-5-set.md` — five carousels with slide copy, captions, alt text, design notes.
6. `05-landing-faq-offer.md` — landing copy, FAQ answers, offer structure, lead form, meta/footer copy.
7. `06-platform-placement.md` — YouTube/Facebook/Instagram/TikTok matrix, posting sequence, CTA/link handling.
8. `07-cta-utm.md` — CTA hierarchy, UTM convention, landing map, events, link QA.
9. `08-disclosure-kompliance.md` — sponsor labels, claim boundaries, price/terms, privacy, asset rights, accessibility, go/no-go.
10. `09-pengukuran-30-60-90.md` — KPIs, 0–30/31–60/61–90 phases, reporting, decision rules.
11. `10-checklist-produksi.md` — production runbook, asset checklist, upload QC, post-publish checks, naming.

## Copy rules

- Keep two lanes: religious/educational content and labeled commercial promotion. Never blend them silently.
- No invented prices, offers, guarantees, audience sizes, or unverified claims. Use `[HARGA — PLACEHOLDER]`, `[SYARAT — PLACEHOLDER]`, and similar explicit placeholders.
- Every commercial segment needs a clear sponsor/promo label. The presenter or on-screen copy must make the commercial intent understandable.
- Product facts must be checked against the live product/repo. Mark demo limitations, paused demos, and auth-gated surfaces.
- Privacy: no personal data without consent; no doxxing; no asset use without rights.

## Approval gates

- Owner decision: may this channel carry sponsorship at all? If not, move promotion to a separate Niumination/community channel.
- Product decision: which 1–3 products lead; what is verified; what remains demo/unverified.
- Legal/compliance review for claims, disclosure, privacy, and asset rights.
- Publishing gate: no live ads until the owner approves final scripts, visuals, targeting, and measurement.

## Production checklist

- Script matches the approved offer and claim boundaries.
- Captions and alt text exist; accessibility checked.
- Thumbnail/creative readable on mobile; no misleading crop.
- CTA/UTM links resolve; landing/FAQ/offer pages are current.
- Sponsor label and disclosure present.
- Analytics/events fire correctly; report path defined.
- Post-publish review: claims, comments, compliance, and conversion metrics.

## Artifact verification recipe

Use this when a kit or asset set is the deliverable, not just the writing.

1. **Inventory against a manifest.** Enumerate the actual files and compare them with the requested manifest or planned file set. Record counts by type and missing/extra names. A missing file is a failure, not a note; do not infer a completed kit from a directory listing.
2. **Scan placeholders and unfinished markers.** Search for `PLACEHOLDER`, `TODO`, and `TBD` by name. Report the count and the locations. A placeholder is acceptable only where the owner explicitly deferred that value; list every remaining one in the final status.
3. **Verify visual assets at intended dimensions.** Rasterize SVG/PNG drafts at the target canvas size and check text overflow, mobile safe areas, and misleading crops. Measure text width with font metrics when possible (`Pillow` `ImageFont.truetype(...).getlength(text)` against the box width), then inspect a rendered frame. Do not use byte counts or file existence as a visual check.
4. **Record evidence per asset.** Include path, type, dimensions/duration or checksum, placeholder status, verification command/output, and `PASS`/`UNCHECKED`/`BLOCKED`. If no visual inspection is available, the status is `UNCHECKED`, never `PASS`.
5. **Use a status vocabulary.** `DRAFT` = content exists, evidence incomplete; `REVIEW` = content and evidence ready for human/owner review; `READY` = required checks passed and owner gates recorded; `BLOCKED` = a required channel, permission, or verification is unavailable. `DRAFT — visual QA UNCHECKED` is a valid final state and must not be described as ready.

## Creative remediation sequence

Use after an audit, before the final gate. Fix technical defects; do not resolve owner-gated commercial values.

1. **Reconcile inventory by type.** Enumerate actual files by extension and compare with the manifest/requested file set. Counts may disagree across a manifest, a directory, and an older report; state which source is authoritative and list every extra/missing file. A directory listing alone is not a completed manifest.
2. **Add accessible metadata.** Each SVG needs exactly one descriptive `<title>` and one `<desc>` linked to the asset, with alt text in the content/placement copy. XML well-formedness is necessary, not sufficient: it does not prove readable layout.
3. **Fix safe area and crop.** Keep text inside the content-safe/card area and keep a DRAFT watermark inside the intended safe area and the 1:1 crop. If a bleed/outside-safe placement is deliberate, record that decision rather than silently cropping it. Check text bounds with font metrics or a rendered frame, not byte counts.
4. **Fix layout without changing hierarchy.** Split long text, narrow cards, widen chips, move arrows, and adjust sizes only until the text fits and the message stays readable. Record the changed boxes/coordinates and keep the revision limited to the broken asset.
5. **Make CTA consistent across script and slides.** One CTA per set, placed where the sequencing file says it belongs; remove hardcoded domains from CTA/SVG/manifest or replace them with an explicit `[Landing URL — PLACEHOLDER]`. A missing CTA slide is a gap to record, not a placeholder to invent.
6. **Reconcile manifest tokens and inventory.** Check that every asset references real tokens/entries and that token usage matches the manifest; fix flow-style entries to the documented style when the manifest parser or a human reviewer expects it. Report manifest/asset gaps by name.
7. **Re-run exact checks:** XML parse; dimensions/viewBox; one `<title>`+`<desc>` per SVG; overflow/safe-area scan; manifest parse; per-asset token match; inventory count; price/claim scan; 1:1 crop check. Use the commands/outputs in the report, not a self-assessment.
8. **Keep the final status honest.** Technical remediation can make the pack cleaner while publication remains `NO-GO` or `REVIEW` because owner decisions, claims, prices/offers, or final QA are still open. Never label cleanup as `READY` or `GO`.

Pitfalls: do not edit prices/offers/claims/status just to make a scan clean; do not replace a missing slide with an invented CTA; do not treat `title`/`desc` as a visual review; do not let a manifest count override the actual directory; and do not promise publication when the only change is internal cleanup.
