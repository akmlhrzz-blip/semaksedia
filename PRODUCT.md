# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Users

Everyone in the UNITEN club-equipment pilot, three roles with equal weight:
- **Student organisers (renters):** plan an event, need gear from another club quickly, often between classes and on their phone. They browse, request dates, collect and return in person.
- **Club representatives:** list items, approve or decline requests, confirm handover and return, report damage.
- **Pilot admin (demo role):** verifies reps and organisers, resolves disputes, reads the pilot scorecard.

## Product Purpose

SemakSedia lets university clubs lend idle equipment (audio, photo and video, sports, events) to other students. The pilot with 2–3 clubs exists to test whether clubs will list gear and whether organisers will borrow it, before any payments, delivery or student-to-student listing are built.

## Positioning

Borrowing is owner-approved and club-to-student, with a written rental policy and damage-charge rules, not an open marketplace. Items stay private until a club chooses to list them.

## Operating Context

Self-pickup only. A request moves through requested, approved, picked up, returned and completed. Handover and return are confirmed by both sides, with photo and checklist evidence. Damage reports can be accepted or disputed, and an admin decides disputes. Currency is RM.

## Capabilities and Constraints

- Pilot scope: 2–3 clubs, self-pickup, no payments, no delivery, no student listings (all shown as "Coming later").
- Every request needs owner approval; inventory is private by default.
- Rental fees, damage charges (15% minor, 60% major, 100% missing of replacement value) and the policy text are drafts and are labelled "Draft policy" with placeholder amounts.
- Prototype: clickable, mock data, no backend. One Flutter codebase for iPhone and Android with an iPhone design language on both.
- Copy is plain English for Malaysian students.

## Brand Commitments

- Wordmark logo image (assets/logo.png) is the app title; it stays as supplied.
- Forest-green plant-app palette with sage and lime accents; wallpaper assets/bg.jpg with a dark vignette.
- Neutral colourless glassmorphism for all surfaces, with an Apple-style floating tab bar.
- SF Pro for all text except the wordmark. No emojis; icons only.
- Per-item 3D models that the user can rotate on the item page.

## Evidence on Hand

25 rendered item images (assets/items), 25 GLB models (assets/models), per-item "what you'll get" lists and per-category add-ons from the inventory reference file, a Business Model Canvas (V2). No real user quotes, usage data, or pilot results exist yet; the scorecard figures are mock data and must stay labelled as such.

## Product Principles

- Trust before convenience: approval, evidence and clear charges come before speed.
- Private by default: nothing is visible to other clubs until a club lists it.
- Say what is draft: unvalidated fees and policy are always labelled.
- One tap, one decision: each screen asks for a single clear action.
- Built for a phone in one hand, between classes.

## Accessibility & Inclusion

No formal standard established. Keep text legible on the dark glass backgrounds (iOS type scale, minimum 11 pt) and do not rely on colour alone for status.
