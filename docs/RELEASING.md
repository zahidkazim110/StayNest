# Building and releasing the Android app

The repository includes a GitHub Actions workflow at `.github/workflows/android-apk.yml`. It runs dependency resolution, static analysis and a release APK build when changes are pushed to `feature/play-store-polish`, when manually dispatched from the Actions tab, or when a version tag matching `v*` is pushed. Every successful build uploads the `staynest-android-apk` workflow artifact. Pushing a version tag also creates a GitHub **prerelease** and attaches `app-release.apk` to the release.

## Installable preview vs. distributable release

If no signing key is configured, Gradle uses the Android debug key to create an installable **preview APK**. This is for testing only and must not be treated as the permanent signing identity for public distribution.

For a distributable APK, create and protect a private upload/release keystore. Never commit the keystore or its passwords to this repository. Add these GitHub Actions repository secrets:

- `ANDROID_KEYSTORE_BASE64`: Base64-encoded contents of the keystore file.
- `ANDROID_KEYSTORE_PASSWORD`: Keystore password.
- `ANDROID_KEY_ALIAS`: Key alias.
- `ANDROID_KEY_PASSWORD`: Key password.

On Windows PowerShell, generate a keystore locally with `keytool`, then encode it with:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes(".\\staynest-release.jks")) | Set-Clipboard
```

Paste the result into the `ANDROID_KEYSTORE_BASE64` repository secret. Keep a secure offline backup of the keystore and passwords. Losing the signing key can prevent users from installing future updates over the existing app.

## Publish a GitHub prerelease

After the workflow is committed to your branch, create and push a version tag from the commit you want to publish:

```powershell
git checkout feature/play-store-polish
git pull origin feature/play-store-polish
git tag v1.0.1
git push origin v1.0.1
```

GitHub Actions will analyze the Flutter project, build the APK, and create a prerelease under the repository's **Releases** page. If release-signing secrets are configured, the APK uses your private release key. Without them, it is a debug-signed preview APK suitable for testing only; configure the permanent signing key before distributing an updateable public app.

## Build locally

The launcher icon is generated from `assets/app_icon/` (editable source: `assets/app_icon/source/make_icon.py`). After changing it, run `dart run flutter_launcher_icons` once so your local Android and iOS projects pick it up. CI does this automatically.

```powershell
flutter pub get
flutter analyze
flutter build apk --release
```

The APK is written to `build\\app\\outputs\\flutter-apk\\app-release.apk`.

Before public distribution, replace the template Android application ID `com.example.staynest` with a permanent package ID controlled by the app publisher. Changing it after distribution creates a different Android app identity.

