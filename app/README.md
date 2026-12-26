# Atlas (iOS app, version 1)

## Run it on a Mac
1. `brew install xcodegen`
2. `python3 Scripts/import_text.py` (preview text; see below)
3. `xcodegen`, then open `Atlas.xcodeproj`
4. Pick your team under Signing for both targets and run.

## Change the name
Edit `APP_DISPLAY_NAME` in `project.yml`, then run `xcodegen` again.

## Before release
- `APP_BUNDLE_ID` in `project.yml`: replace the `com.example` placeholder. It cannot change after release.
- Replace the preview text with a checked public-domain edition (1920 or earlier):
  `python3 Scripts/import_text.py your_file.txt`, then set `AppConfig.textEditionVerified = true`.
  The preview file (Project Gutenberg eBook 17) has wording newer than 1920.
- `SupportEmail` and `AppStoreID` in `project.yml`. The suggestion and review buttons stay hidden until set.
- In App Store Connect create: `unlock.full` (non-consumable, $4.99), `tip.casserole` (consumable, $4.99),
  `supporter.ward` (non-consumable, $99.99), `supporter.stake` (non-consumable, $499.99).
- Check timeline dates, places and map layout against the text.

## Not in version 1 yet
Family lines, plates flow, reminders, journey routes, era scrubber, notes, reading plan, other languages.
