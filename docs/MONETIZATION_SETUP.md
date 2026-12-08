# Missing Pieces monetization setup

## Current code status
The app has a test-mode AdMob banner/rewarded-ad service and Google Play Billing product-query, buy, restore, and purchase-stream scaffolding. It is not production-ready: the Android runner, AdMob App ID, real ad units, Play Console products, server-side purchase verification, privacy policy, and consent flow are still required.

## AdMob
1. Create the Android app in AdMob and create banner + rewarded ad units.
2. Replace the Google test unit IDs in `lib/services/monetization_service.dart` only after internal testing.
3. Add the AdMob App ID metadata to `android/app/src/main/AndroidManifest.xml`:
   `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY"/>`
4. Initialize the service after Flutter binding in app startup. Do not serve production ads until consent/privacy disclosures are implemented.
5. Never click live ads yourself. Keep test IDs for development.

## Google Play Billing
Create one-time in-app products in Play Console using exactly:
- `missing_pieces_remove_ads`
- `missing_pieces_premium_nature_pack`

Set prices and regional availability in Play Console. Add license testers and test purchase, pending, cancel, restore, and refund cases. Before public launch, validate purchase tokens on a trusted backend (or a verified purchase entitlement service); do not trust a client-only entitlement flag.

## Offline art and licensing
Only add image files after documenting the asset source, author, exact license, source URL, download date, and any attribution requirements in `assets/licenses/ASSET_CREDITS.md`. Prefer CC0/public-domain assets or artwork commissioned/created for this game. Do not package arbitrary Unsplash source URLs as offline assets without downloading each original and recording its license provenance. Every bundled pack must ship with its license/attribution text where required.

## Release secrets
Never commit signing keys or passwords. Configure GitHub Actions secrets:
- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

A release build cannot be signed until these are provided by the repository owner.
