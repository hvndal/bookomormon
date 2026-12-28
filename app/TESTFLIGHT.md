# Getting a build into TestFlight

The upload runs on a GitHub Mac, so no Mac of your own is needed. Do these once.

1. **Register the app.** In [App Store Connect](https://appstoreconnect.apple.com/apps): Apps > + > New App.
   Platform iOS, name `Nephite Atlas: Scripture Maps`, bundle ID `com.hvndal.scriptureatlas`
   (if it is not listed, add it first under
   [Identifiers](https://developer.apple.com/account/resources/identifiers/list)), any SKU.
2. **Make an API key.** App Store Connect > Users and Access > Integrations > App Store Connect API >
   Team Keys > +. Give it the **Admin** role. Download the `.p8` file (only possible once).
3. **Add four secrets** in this repo: Settings > Secrets and variables > Actions > New repository secret.
   - `ASC_KEY_ID`: the key's ID
   - `ASC_ISSUER_ID`: the Issuer ID shown above the key list
   - `ASC_KEY_P8`: the whole text of the `.p8` file, including the BEGIN and END lines
   - `APPLE_TEAM_ID`: your Team ID, from developer.apple.com > Account > Membership details
4. **Run it.** Actions tab > TestFlight > Run workflow.

For purchases to work in the test build, also accept the **Paid Apps** agreement (App Store
Connect > Business) and create these in-app purchases on the app record:
`unlock.full` (non-consumable, $4.99), `tip.casserole` (consumable, $4.99),
`supporter.ward` (non-consumable, $99.99), `supporter.stake` (non-consumable, $499.99).
Without them, prices show as a dash and buying fails.

The repo is public. Secrets stay hidden, but never put the key in a file or a chat.

The build carries **preview scripture text** that has not been checked, so it is marked for
internal testing only. Do not invite outside testers until a checked edition is in.
