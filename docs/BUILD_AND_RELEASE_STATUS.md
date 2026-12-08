# Build and release status

This repository is source-only. A signed Android package has not yet been generated.

## Automated checks
- Flutter analyze and widget tests run on pushes to main via GitHub Actions.
- Android release workflow generates the Android runner and requires owner-provided upload-key secrets.
- Android release target API is set to 36 for Google Play's August 2026 requirement.

## Required owner actions
1. Create a Play Console app and configure package name, store listing, testers, and product IDs.
2. Create an AdMob app and production ad units; current IDs are Google's test IDs only.
3. Add GitHub Actions secrets: ANDROID_KEYSTORE_BASE64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD.
4. Replace the privacy policy email placeholder and publish docs/PRIVACY_POLICY_DRAFT.md at a public HTTPS URL.
5. Replace network demo artwork with verified licensed, bundled offline assets before public release.
6. Test on physical Android devices, including purchases, restore, photo picker, offline mode, and ad consent.

## Release gate
Do not upload a build publicly until all checks above are complete and a release AAB has been installed/tested through Play's internal testing track.
