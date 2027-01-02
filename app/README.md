# Atlas (iOS app, version 1)

## Run it on a Mac
1. `brew install xcodegen`
2. `python3 Scripts/import_text.py` (preview text; see below)
3. `xcodegen`, then open `Atlas.xcodeproj`
4. Pick your team under Signing for both targets and run.

## Change the name
Edit `APP_DISPLAY_NAME` in `project.yml`, then run `xcodegen` again.

## Before release
- `APP_BUNDLE_ID` in `project.yml` (`com.hvndal.scriptureatlas`) cannot change after release.
- Replace the preview text with a checked public-domain edition (1920 or earlier):
  `python3 Scripts/import_text.py your_file.txt`, then set `AppConfig.textEditionVerified = true`.
  The preview file (Project Gutenberg eBook 17) has wording newer than 1920.
- `SupportEmail` and `AppStoreID` in `project.yml`. The suggestion and review buttons stay hidden until set.
- In App Store Connect create: `unlock.full` (non-consumable, $4.99), `tip.casserole` (consumable, $4.99),
  `supporter.ward` (non-consumable, $99.99), `supporter.stake` (non-consumable, $499.99).
- Check timeline dates, places and map layout against the text.

## Narration
The "Listen" buttons stream the LibriVox recording (public domain, read by volunteers) from the
Internet Archive: 60 parts, about 26 hours. Nothing is bundled in the app. It was not checked word
for word against the bundled text.

## Languages
The interface is translated into 32 languages besides English (`Resources/Localization`). Scripture text and
narration are English; other languages get a button that opens the chapter on the official site. No native
speaker has reviewed the translations. The App Store has no listing language for Bulgarian, Estonian,
Latvian, Lithuanian, Albanian or Serbian, so those are not included.

## Links into the app
`nephiteatlas://` followed by `journey`, `chronological`, `atlas`, `place/<id>`, `read`, `card`, `search`,
`listen`, `gallery` or `event/<id>`. The custom product pages use these. Locked content shows the paywall.

## Widget
A different short verse each day (26 in rotation) over a painting, read from the bundled text.
`Scripts/check_refs.py` confirms every verse the app quotes exists in that text; run it after changing editions.

## Store pictures
The "iOS build and screenshots" workflow takes the screenshots and renders everything into its
`store-assets` download. To render on your own machine:
`node store/render.js <shots folder> <fonts folder> <output folder>` (needs the Noto fonts).

## Reviews
Apple's own rating prompt is requested once, after a few days of use. The quiet "Leave a review" card
stays hidden until `AppStoreID` is set. Apple says it rejects custom review prompts, so remove the card
if App Review objects.

## Not in version 1 yet
Family lines, plates flow, reminders, journey routes, era scrubber, notes, reading plan.
