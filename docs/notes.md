# Book of Mormon app: collected notes

Status: collecting information. Nothing is being built yet.

## Languages (as given)

| Tier | Language | App Store Connect locales |
|---|---|---|
| Core (launch) | English | en-US, en-CA, en-GB, en-AU |
| Core (launch) | Spanish | es-MX, es-ES |
| Core (launch) | Portuguese | pt-BR, pt-PT |
| v1.1 | Japanese | ja |
| v1.1 | Korean | ko |
| v1.1 | Traditional Chinese | zh-Hant |
| v1.1 | French | fr-FR, fr-CA |
| v1.1 | German | de-DE |
| Optional | Italian | it |
| Optional | Swedish, Danish, Norwegian | sv, da, no |

Stated reasoning: the core three cover about 91% of members (English 46%, Spanish 35%,
Portuguese 9%); the v1.1 markets have high iOS use and willingness to pay; content will
go through a JSON pipeline.

## Checks (2026-12-26)

- All locale codes are on Apple's list:
  https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes
- Member language shares match a 2022 unofficial article citing 2021 polls; no official
  figure found: https://lds365.com/2022/01/14/church-membership-and-languages-worldwide/
- "Zero localized competition" is wrong. The Church's own Book of Mormon app is free, with
  text and audio in over 100 languages:
  https://www.churchofjesuschrist.org/learn/mobile-applications/book-of-mormon-app
- Text rights: the Church's site terms forbid commercial use and app reuse of its material
  without written permission (reply takes about 45 days or more), and list "Book of Mormon"
  and "Mormon" as its trademarks: https://www.churchofjesuschrist.org/legal/terms-of-use

## Research doc (read 2026-12-26)

Source: the owner's Google Doc "Book of Mormon App Market Research, ASO Playbook,
Volume-First Pricing, and Master Build Prompt"
https://docs.google.com/document/d/18SQPvO8ORZ-n32UHPmBmMCJvxcVFyxdUzLc5ah2YmC4

What it proposes:
- Product: offline visual atlas of the Book of Mormon (timeline with flashbacks, internal
  relative map, people and plates graph, reader with search, widgets).
- Price: free download, one-time unlock about $4.99 / $2.49 / $1.49 by market, Family
  Sharing, no ads, no subscription. Free tier: full English reader, atlas up to Enos.
- Tech: SwiftUI (iOS 17+), bundled SQLite with FTS5, SwiftData with CloudKit, StoreKit 2.
- Text: public-domain English bundled; other languages link out to Gospel Library.
- Timing: launch Q1-Q2 2027 in 14 locales, ahead of the 2028 curriculum year.
- Includes a build prompt. Not run yet.

To fix before building:
- The suggested text source, bcbooks/scriptures-json, matches the 2013 edition according
  to its own README, not 1920: https://github.com/bcbooks/scriptures-json
- The store listings put "Book of Mormon", "Mormon", "LDS" and "Come, Follow Me" in names
  and keywords. Apple guidelines 2.3.7 and 5.2.1 bar trademarked terms there without
  permission: https://developer.apple.com/app-store/review/guidelines/
- The pricing scenario comparison table is missing.
- Source 34, cited for the listing checks, has no real URL. The lengths themselves were
  recounted here and are within Apple's limits.
- Other figures and competitor claims in the doc have not been checked.

## Open questions

- Launch languages: the 3 core ones, or all 14 locales as the doc says?
- Working name: Nephite Atlas. New listings in docs/store-listing.md.
- Which 1920 (or earlier) text file will be used?

## Name check (2026-12-26, screening only, not legal clearance)

- "BOOK OF MORMON" is a registered US word mark of Intellectual Reserve (reg. 8018073,
  class 9, includes downloadable religious and educational books; reg. 2883572, classes 9
  and 16). Avoid it in the app name without permission.
- No match found in the WIPO Global Brand Database: ChronoPlates, PlatesAtlas,
  ScriptureAtlas, CronoAtlas. No same-named app in the US App Store search for
  ChronoPlates, PlatesAtlas, CronoAtlas.
- "Scripture Atlas" is already an app (Oneekz Productions). Do not use it.
- Not checked: other countries' App Stores, similar-sounding marks, domains.

## Permission request

- 2026-12-26: emailed the Church's Intellectual Property Division
  (cor-intellectualproperty@ChurchofJesusChrist.org) asking to use "Book of Mormon"
  descriptively in the subtitle, keywords and description, and to link to Gospel Library.
- Awaiting a reply. The site terms mention about 45 days for requests, and the Church
  directs third parties to https://permissions.churchofjesuschrist.org/

## App design (Figma)

File: https://www.figma.com/design/hCNnda87ALvR4eT2pAVl6I

- Page "App screens": 21 iPhone screens (onboarding, unlock, timeline, atlas, records, reader, search, reading plan, settings, widgets) with clickable prototype flows and timeline animations on key screens.
- Page "Art direction & motion": colours, type and the motion spec, including Reduce Motion behaviour.
- Content in the screens is sample content. Check event dates, lineage and map placement before building.
- Not designed yet: light appearance, large Dynamic Type sizes, translated layouts, purchase-success animation.
- Not checked yet: the prototype clicked through by hand, the animations played back.

## Design update: day mode, paintings, extras

- Day mode is the default; night kept (four sample screens in Figma).
- Art: public-domain paintings from The Met Open Access (Lane, Cole, Church, Kensett), cropped. Figma AI image credits are exhausted until 2027-01-01.
- Added: Lock Screen widgets and notifications, reminder settings (all off by default), large home screen widgets, tip jar.
- Proposed pricing: free, $4.99 one-time unlock ($2.49 LATAM, $1.49 emerging); optional tips $1.99 / $4.99 / $9.99 through in-app purchase, unlocking nothing.
- Ideas not designed yet: shareable verse cards, read-aloud with the system voice, family map quiz.

## Tips, verse cards and version 1 plan

- Tips: $4.99 consumable, quantity 1-10; supporter tiers $99.99 and $499.99 (non-consumable, restorable) with update letters and suggestions. This replaces the $1.99/$4.99/$9.99 tiers above.
- Verse cards designed: square and story, four paintings, reached from the verse menu.
- V1 scope: English, reader and search, timeline, atlas map, verse cards, day/night, one widget, unlock and tips. Target: TestFlight in week one, release in weeks two to three.
- Blockers: Apple Developer enrollment, Paid Apps agreement, a Mac with Xcode, a public-domain text edition, a support email address.

## Painting library and store shots

- Owner reports Apple Developer enrollment and the related setup steps are done (not checked from here).
- Figma: gallery, painting view, collage welcome screen, three App Store screenshot frames (430x932, export at 3x).
- Painting library: twelve works from The Met Open Access, all public domain, frames trimmed. Cole: View on the Catskill; The Mountain Ford; Clouds. Gifford: Tivoli; Isola Bella in Lago Maggiore; A Gorge in the Mountains. Cropsey: The Valley of Wyoming. Inness: Spring Blossoms, Montclair; Delaware Water Gap. Church: The Aegean Sea. Bierstadt: Mountain Scene. Kensett: Lake George, Free Study.
