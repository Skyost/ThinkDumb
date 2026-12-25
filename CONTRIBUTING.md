# Contributing to Think Dumb

[Run the app](#run-the-app) · [Find the code](#find-the-code) · [Edit translations](#edit-translations) · [Update screenshots](#update-screenshots) · [Check your changes](#check-your-changes) · [Publish a release](#publish-a-release)

Looking for a download? See [Get Think Dumb](README.md#get-think-dumb).

## Run the app

Use Flutter 3.50 or later with Dart 3.14.2 or later in the 3.x series. [GitHub Actions](.github/workflows/release.yml) uses Flutter 3.50.4. Run the commands in this guide from the repository root.

```sh
flutter doctor
flutter pub get --enforce-lockfile
flutter devices
```

Choose the target that matches your setup. Replace `<device-id>` with an ID from `flutter devices`.

| Target | Setup | Command |
| --- | --- | --- |
| Android | Android SDK and a device or emulator | `flutter run -d <device-id>` |
| iOS 15+ | Xcode on macOS and a device or simulator | `flutter run -d <device-id>` |
| Linux | Linux desktop toolchain | `flutter run -d linux` |
| macOS 12+ | Xcode on macOS | `flutter run -d macos` |
| Windows | Visual Studio on Windows with the **Desktop development with C++** workload | `flutter run -d windows` |

For a physical iPhone or iPad, open `ios/Runner.xcworkspace` in Xcode and select your team under **Runner → Signing & Capabilities**. You can use the simulator without a signing team.

## Find the code

The editing session owns the Fleather document, selection and undo history. Riverpod exposes immutable snapshots of the note and its save status. Keep the editor alive when saving or switching languages.

| Area | Source |
| --- | --- |
| Startup, ForUI theme and locale | [lib/main.dart](lib/main.dart) |
| Colors, spacing, typography and timings | [lib/constants/](lib/constants/) |
| Note format, save queue and disk storage | [lib/note/](lib/note/) |
| Editor, toolbar and page lifecycle | [lib/ui/](lib/ui/) |
| Version and license notices | [lib/about/](lib/about/) |
| Platform integration | [Dart adapters](lib/platform/), [Android widget](android/app/src/main/), [iOS](ios/Runner/), [Linux](linux/runner/), [macOS](macos/Runner/), [Windows](windows/runner/) |
| Automated tests | [test/](test/) |

### Preserve the note

Think Dumb stores a Parchment Delta in `note.json`. The editor requests a save after 500 ms of inactivity, on focus loss, when backgrounded and on close. Writes run in order. Each write flushes a temporary file before renaming it over the previous copy.

Keep unreadable files intact. If saving fails, preserve the draft and let the user decide whether to quit. Refresh the Android widget only after a successful save. A failed refresh can be retried without rewriting the note.

### Follow the project style

- Document public and private declarations. Order class members as fields, constructors, then methods. Put top-level functions after the types they use.
- Keep shared styling in [Flutter constants](lib/constants/), native widget sizes and colors in [Android resources](android/app/src/main/res/values/), and GTK defaults in [window_constants.h](linux/runner/window_constants.h).
- Use Conventional Commits such as `feat(editor): Add checklists.`

## Edit translations

1. Edit the matching JSON files in [English](lib/i18n/en/) and [French](lib/i18n/fr/). English is the fallback. The five domains are `about`, `editor`, `storage`, `homeWidget` and `window`.
2. Run `dart run tool/generate.dart` to regenerate the Slang files and native Android resources.
3. Include the generated changes in your commit. The launcher uses the native strings even when Flutter isn’t running.

The generator also writes day and night resources from the [widget colors](lib/constants/widget_paper.dart). Keep the enum names stable because Android stores them in widget preferences.

## Update screenshots

The [screenshot tool](tool/screenshots.dart) renders the editor with [sample notes](tool/screenshots/notes/) and an in-memory store. It leaves your own note and widgets untouched.

| Goal | Command | Output |
| --- | --- | --- |
| Refresh the README gallery | `dart run tool/screenshots.dart` | [docs/screenshots/](docs/screenshots/) |
| Preview the French gallery | `dart run tool/screenshots.dart --locale fr --output build/screenshots` | `build/screenshots/` |
| Generate Google Play artwork | `dart run tool/screenshots.dart --play` | `build/google-play/metadata/` |
| Preview French Play artwork | `dart run tool/screenshots.dart --play --locale fr --output build/play-preview` | `build/play-preview/` |

The README gallery contains eight PNGs covering Android and Linux, English and French, and both themes. Capture the [home screen widget](docs/android-widget-fr.png) separately on an Android device or emulator.

For Google Play, edit [play-en.json](tool/screenshots/notes/play-en.json) and [play-fr.json](tool/screenshots/notes/play-fr.json). To refresh the [widget images](tool/screenshots/widget/), capture the entire 1080 × 1920 launcher screen with a sample note in each language.

Review `preview-en-US.png` and `preview-fr-FR.png` in the output directory. Each locale includes four 1080 × 1920 phone screenshots, a 1024 × 500 feature graphic and a 512 × 512 icon.

## Check your changes

Run the same checks as the [release workflow](.github/workflows/release.yml) before opening a pull request.

```sh
flutter pub get --enforce-lockfile
dart run tool/generate.dart
git status --short -- lib/i18n android/app/src/main/res
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze --no-pub
flutter test --no-pub
```

Review any generated changes. Running the generator again after committing should leave those paths clean. If formatting fails, run `dart format lib test tool` and review the diff.

For Android widget changes, also run the native tests with a JDK available. The workflow uses Java 21. On a fresh checkout, run `flutter build apk --debug` first so Flutter creates the Gradle wrapper.

```sh
(cd android && ./gradlew :app:testDebugUnitTest)
```

On Windows, run `android\gradlew.bat -p android :app:testDebugUnitTest` from the repository root.

In your pull request, describe the change and list the platforms you tested. For visible changes, include a screenshot using sample text.

## Publish a release

The following steps are for maintainers. You can run the standard checks above without release credentials.

### Choose the version

1. For Google Play, check the highest uploaded version code, including drafts. Choose a higher build number.
2. Run `dart run release` in a Git checkout. Review the proposed version **and build number**. Enter the intended value if the proposal differs.
3. Review [pubspec.yaml](pubspec.yaml) and [CHANGELOG.md](CHANGELOG.md) before accepting the separate Git prompts. The changelog skips the `docs`, `version` and `deps` scopes and the `test` type.

In a repository without tags, the tool can create a baseline tag on the first commit and propose an initial version.

### Configure Android signing

Add the following repository secrets under **Settings → Secrets and variables → Actions**. Keep the keystore and its encoded contents out of Git.

| Secret | Value |
| --- | --- |
| `ANDROID_RELEASE_KEYSTORE_BASE64` | Upload keystore encoded as a single Base64 line |
| `ANDROID_RELEASE_STORE_PASSWORD` | Keystore password |
| `ANDROID_RELEASE_ALIAS` | Private key alias |
| `ANDROID_RELEASE_KEY_PASSWORD` | Private key password, which may match the keystore password |

On Linux with Wayland, use `base64 -w 0 /path/to/upload.jks | wl-copy --sensitive` to copy the encoded keystore.

### Build and publish on GitHub

Run **Release builds** from the **Actions** tab to test all five platforms. A push to `main` that changes [release.yml](.github/workflows/release.yml) also triggers a test build.

- After the shared checks pass, the five builds run in parallel. Windows and macOS repeat the disk storage tests on their own filesystems.
- Android uses a temporary keystore and verifies the APK certificate before upload. Windows produces an unsigned ZIP distribution. macOS uses ad hoc signing without notarization. iOS compiles without signing and produces no download.
- Actions retains the [four downloadable builds](README.md#get-think-dumb) for seven days.

Publish a **GitHub release** to build and attach the downloads. Pushing a tag alone won’t trigger the workflow. If one platform fails, rerun the failed job. The workflow preserves files already uploaded successfully.

### Prepare Google Play

Generate the [Play artwork](#update-screenshots) for both languages. If you have local store descriptions and release notes in `play/metadata/`, copy them into the generated directory before validation. Git ignores `play/`.

```sh
cp -R play/metadata/. build/google-play/metadata/
gplay metadata validate --dir build/google-play/metadata
gplay validate screenshots --dir build/google-play/metadata
```

Set `ANDROID_RELEASE_STORE_FILE` to the absolute path of the upload keystore. Export the three password and alias variables from [Android signing](#configure-android-signing). Without a keystore path, local release builds use the debug key.

```sh
: "${ANDROID_RELEASE_STORE_FILE:?Set the upload keystore path}"
flutter build appbundle --release
gplay preflight --file build/app/outputs/bundle/release/app-release.aab
```

After editing [PRIVACY.md](PRIVACY.md), regenerate [GitHub Markdown Render](https://github.com/Skyost/GithubMarkdownRender) and check the [public privacy policy](https://gmr.skyost.eu/Skyost/ThinkDumb/main/PRIVACY.md/).
