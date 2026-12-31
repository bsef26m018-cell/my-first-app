# SplotMate
**Split Smart. Stay Friends.**

SplotMate is a friendly expense-sharing app for groups, friends and everyday spending.

## Included
- Dashboard, groups, friends, expenses, settlements, activity and analytics.
- Equal, unequal, percentage and exact expense splits.
- Partial and full payment records.
- Light, dark and system themes.
- Four accent palettes: Emerald, Ocean, Violet and Coral.
- Local browser storage and JSON backup.
- CSV export in the browser.
- Flutter Android wrapper using a bundled local HTML asset.

## Build the Android APK with GitHub Actions
1. Create a GitHub repository.
2. Upload the contents of this project folder, including the hidden `.github` folder.
3. Open the repository's **Actions** tab.
4. Select **Build SplotMate APK** and press **Run workflow**, or push to `main` / `master`.
5. Open the completed workflow run.
6. Download **SplotMate-Android-APK** from Artifacts.
7. Extract the ZIP and install `app-release.apk` on your Android phone.

The workflow generates the Android platform folder in CI, so it does not need to be committed to the repository.

## Run locally
Install Flutter stable, then run:

```bash
flutter pub get
flutter create --platforms=android --org com.splotmate --project-name app /tmp/splotmate_android
cp -R /tmp/splotmate_android/android ./android
flutter run
```

For the browser version, open `web/index.html`.

## Data and privacy
Data is stored locally in the browser/WebView on the device. There is no account sync or cloud backup. Browser storage and Android WebView storage are separate. Export a JSON backup regularly and keep it somewhere safe.

In the Android app, **Export backup** copies the JSON backup to the clipboard. You can paste it into a secure notes app or file. Browser exports download a JSON file.

## Important
The GitHub Actions APK is a debug-signed release build for personal testing. For public distribution, configure a private release signing key and keep its credentials in GitHub Actions secrets. Do not share signing keys or passwords.
