<div align="center">
  <img src="docs/icon.svg" width="82" height="82" alt="">
  <h1>Think Dumb</h1>
  <p><strong>One sticky note for Android, iOS, Linux, macOS and Windows.</strong><br>
  Open it, jot something down, and pick up where you left off.</p>
  <p>
    <a href="https://github.com/Skyost/ThinkDumb/releases/latest">Downloads</a> ·
    <a href="#run-it-locally">Get started</a> ·
    <a href="#working-on-think-dumb">Development</a> ·
    <a href="CHANGELOG.md">Changelog</a> ·
    <a href="LICENSE">GNU GPL v3</a>
  </p>
  <p>
    <a href="https://play.google.com/store/apps/details?id=fr.skyost.thinkdumb"><img src="docs/google-play.png" height="48" alt="Get Think Dumb on Google Play"></a>
  </p>
</div>

<p align="center">
  <a href="docs/screenshots/en/android-light.png"><img src="docs/screenshots/en/android-light.png" width="28%" alt="Android editor with a highlighted meeting time and a packing checklist"></a>
  <a href="docs/screenshots/en/linux-dark.png"><img src="docs/screenshots/en/linux-dark.png" width="41%" alt="Linux editor in dark mode with a window pin and formatting toolbar"></a>
  <a href="docs/android-widget-fr.png"><img src="docs/android-widget-fr.png" width="24%" alt="Read-only Think Dumb widget on an Android home screen in French"></a>
</p>

<p align="center">
  <a href="docs/screenshots/en">English screenshots</a> ·
  <a href="docs/screenshots/fr">French screenshots</a>
</p>

**Think Dumb** is a playful, word-for-word translation of *pense-bête*, the French term for a reminder note.

The app opens straight to your note. Highlight a departure time, check off a shopping list, or keep a few lines of text beside your work. The app saves changes locally and follows your system’s light or dark theme. Each installation keeps its own note.

## Keep your note in sight

**On Android**, add Think Dumb from your launcher's widget picker. Swipe vertically to read the saved note. For exceptionally long notes, use the arrows to switch between scrollable pages. Tap the text or a checkbox to open the editor. The widget is read-only, and anyone who can see your home screen can scroll through the note.

Each widget has its own appearance. Choose one of seven paper colours, adjust the background opacity, change the text size or hide the title and icon. Each colour has a light and a dark shade. Pick one or let the widget follow your system theme.

To change the appearance later, long-press the widget and choose the settings option. If your launcher doesn't offer it, remove the widget and add it again. Your note stays in the app. You can preview changes and reset the controls to their defaults before choosing **Save**.

**On Linux, macOS and Windows**, click the pin to keep the window above other apps for the current session. Launching Think Dumb again brings the same window forward. Some Wayland compositors may ignore the pin request.

Select the **ⓘ** button in the header to check the installed version and read how Think Dumb handles your note. The [privacy policy](PRIVACY.md) also explains how to delete local data and how system backups may affect it. Choose **Licenses** to read the GNU GPL v3 and third-party notices offline.

Select text to apply **bold**, *italic*, ~~strikethrough~~ or a highlight. You can also choose a style before typing. The toolbar supports bullets and checklists, and the header keeps undo and redo within reach. To open a link, long-press it on Android or iOS, or hold <kbd>Ctrl</kbd> while clicking on desktop. Use <kbd>⌘</kbd> for clicks on macOS and for the shortcuts below on Apple keyboards.

| Keyboard shortcut | Action |
| --- | --- |
| <kbd>Ctrl</kbd> + <kbd>B</kbd> / <kbd>Ctrl</kbd> + <kbd>I</kbd> | Toggle bold / italic |
| <kbd>Tab</kbd> | Indent a list item |
| <kbd>F6</kbd> | Move focus from the editor to the toolbar |
| <kbd>Ctrl</kbd> + <kbd>S</kbd> | Save immediately |

## Where your note lives

Think Dumb saves your text and formatting as an unencrypted Parchment Delta in `note.json` in the app’s support directory. There’s no account or cross-device sync. The table shows where to find the file on desktop.

| Platform | Note file |
| --- | --- |
| Linux | `~/.local/share/fr.skyost.thinkdumb/note.json` |
| macOS | `~/Library/Containers/fr.skyost.thinkdumb/Data/Library/Application Support/fr.skyost.thinkdumb/note.json` |
| Windows | `%APPDATA%\Skyost\Think Dumb\note.json` |

The editor saves after 500 ms without a change. It also requests a save when the app loses focus, moves to the background or receives a close request. A forced shutdown can interrupt an unfinished save.

<details>
<summary><strong>How saving and recovery work</strong></summary>

- The app writes each revision in order. It flushes a temporary file before renaming it over the previous copy.
- If a save fails, keep the editor open and choose **Retry**. The draft stays in memory. If you close the desktop window before a save succeeds, the app asks whether to quit without your latest changes. If the file cannot be read at startup, Think Dumb leaves it untouched.
- The Android widget reads the same saved file and displays the formatted text in a scrollable list. A widget refresh can fail independently of a successful save. Reopening the app requests another refresh.

</details>

## Run it locally

Use Flutter 3.50 or later with Dart 3.14.2 or later in the 3.x series. Set up the Flutter toolchain for your target, then run these commands from the project root.

```sh
flutter pub get
flutter run -d linux
```

For Windows or macOS, replace `linux` with `windows` or `macos` on the corresponding host. For Android or iOS, run `flutter devices`, then `flutter run -d <device-id>` with the ID of your device, emulator or simulator. The Apple targets require Xcode on macOS and target iOS 15+ and macOS 12+. For a physical iOS device, select a signing team for Runner in `ios/Runner.xcworkspace`.

## Working on Think Dumb

The editor uses **ForUI** controls and a **Fleather** document. The editing session owns the mutable controller, selection and undo history. **Riverpod** exposes immutable snapshots of the note and its save status. Saving or changing languages keeps the current editor alive.

| Area | Where to look |
| --- | --- |
| Application setup | [Theme, providers and locale](lib/main.dart) |
| Design and behavior | [Colors, spacing, dimensions, typography and timings](lib/constants/) |
| Note and persistence | [Immutable snapshots, save queue and disk storage](lib/note/) |
| About | [Installed version and bundled licenses](lib/about/) |
| Editor | [Page lifecycle, rich text and toolbar](lib/ui/) |
| Platform integration | [Dart adapters](lib/platform/), [Android widget](android/app/src/main/), [iOS](ios/Runner/), [Linux](linux/runner/), [macOS](macos/Runner/), [Windows](windows/runner/) |
| Verification | [Storage, controller, localization and widget tests](test/) |

Document private and public declarations. Put fields before constructors, then methods. Place top-level functions after the types they use. Keep Flutter styling in `lib/constants/`, native widget sizes and colors in [Android resources](android/app/src/main/res/values/), and GTK defaults in [window_constants.h](linux/runner/window_constants.h).

### Translations

Slang reads five domains in [English](lib/i18n/en/) and [French](lib/i18n/fr/). English is the fallback language. Edit the matching `about`, `editor`, `storage`, `homeWidget` or `window` JSON files, then regenerate the checked-in Dart files and Android widget strings.

```sh
dart run tool/generate.dart
flutter analyze
flutter test
```

The native strings let the launcher show a localized widget even while Flutter is stopped. The same command generates Android day and night resources from the [widget paper colours](lib/constants/widget_paper.dart). Keep the colour names stable across releases because Android saves them in widget preferences.

### Screenshots

```sh
dart run tool/screenshots.dart
dart run tool/screenshots.dart --locale fr --output build/screenshots
```

The [screenshot tool](tool/screenshots.dart) renders the actual editor in Flutter’s headless test engine. The first command writes eight PNGs to [docs/screenshots](docs/screenshots/) for Android and Linux in both languages and themes. The second writes only the four French images to a separate directory.

The renderer uses [sample notes](tool/screenshots/notes/) and an in-memory store. It never opens your note or publishes a widget preview. The [home screen image](docs/android-widget-fr.png) above was captured separately on an Android emulator. To refresh it, add the widget to a test launcher and take a device screenshot.

#### Google Play artwork

```sh
dart run tool/screenshots.dart --play
dart run tool/screenshots.dart --play --locale fr --output build/play-preview
```

Open `build/google-play/metadata/preview-fr-FR.png` or `preview-en-US.png` to review the gallery. The first command generates both languages, with four 1080 × 1920 phone screenshots, a 1024 × 500 feature graphic and a 512 × 512 icon in each locale’s `images/` directory. The second command renders only the French set in a separate directory.

Edit the captions and sample notes in [play-en.json](tool/screenshots/notes/play-en.json) and [play-fr.json](tool/screenshots/notes/play-fr.json). The first screen shares the README itinerary. The other editor screens show a shopping list and a change of plans. The widget uses [real launcher captures](tool/screenshots/widget/) because Flutter’s test engine cannot display Android widgets. To refresh those inputs, capture the whole 1080 × 1920 home screen on a test device with a sample note in the matching language.

The generator runs locally without a phone or a Play account. Git ignores the local `play/` directory. If you have the store descriptions and release notes in `play/metadata/`, validate them together with the generated images after generating the full set.

```sh
cp -R play/metadata/. build/google-play/metadata/
gplay metadata validate --dir build/google-play/metadata
gplay validate screenshots --dir build/google-play/metadata
```

### Releases

Use Conventional Commits such as `feat(editor): Add checklists.` in a Git checkout. When you’re ready to cut a release, run the interactive command from the project root.

```sh
dart run release
```

Review the proposed version **including the build number**. On a repository without tags, the tool can create a baseline tag on the first commit and propose an initial version. Enter the intended version explicitly if the proposal differs.

The [release configuration](pubspec.yaml) lets the tool update the version and build number in `pubspec.yaml` and prepend a dated entry to [CHANGELOG.md](CHANGELOG.md). The default filters skip the `docs`, `version` and `deps` scopes and the `test` type. Review the changes before accepting the separate Git prompts.

For Google Play, use a signed Android App Bundle. Set `ANDROID_RELEASE_STORE_FILE` to the absolute keystore path and supply the password and alias variables listed below. Check the highest version code already uploaded to Play, including drafts, before choosing the build number in `pubspec.yaml`.

```sh
: "${ANDROID_RELEASE_STORE_FILE:?Set the upload keystore path}"
flutter build appbundle --release
gplay preflight --file build/app/outputs/bundle/release/app-release.aab
```

The [public privacy policy](https://gmr.skyost.eu/Skyost/ThinkDumb/main/PRIVACY.md/) is generated from [PRIVACY.md](PRIVACY.md). Regenerate [Github Markdown Render](https://github.com/Skyost/GithubMarkdownRender) after changing the policy.

### GitHub builds

Run [Release builds](.github/workflows/release.yml) from the **Actions** tab to test a build. Changes to `.github/workflows/release.yml` on `main` also trigger a build. The workflow checks the generated Dart and Android translations, formatting, static analysis and tests. It then builds all five platforms in parallel and runs the disk storage tests again on Windows and macOS. Actions keeps the four downloads for seven days.

| Target | GitHub release download | How to use it |
| --- | --- | --- |
| Android | `thinkdumb-android.apk` | Install the signed APK. |
| Linux x64 | `thinkdumb-linux-x64.tar.gz` | Extract the archive and run `thinkdumb/thinkdumb`. |
| Windows x64 | `thinkdumb-windows-x64.zip` | Extract the entire ZIP and run `thinkdumb.exe`. Keep the DLLs and `data` folder next to it. |
| macOS | `thinkdumb-macos.zip` | Extract `Think Dumb.app` and move it to Applications. |
| iOS | Build check only | The workflow compiles for devices without signing. Installation requires a signed build. |

The Windows binary is unsigned. The macOS app uses ad hoc signing without Developer ID or notarization. Windows and macOS may display a warning or block the first launch.

Publishing a GitHub release also runs the workflow and attaches each successful build to that release. A tag push alone does not trigger it. You can rerun a failed build without replacing downloads that already uploaded successfully.

In **Settings → Secrets and variables → Actions**, add these four **repository secrets** for Android signing.

| Secret | Value |
| --- | --- |
| `ANDROID_RELEASE_KEYSTORE_BASE64` | The upload keystore encoded as a single Base64 line |
| `ANDROID_RELEASE_STORE_PASSWORD` | Password for the keystore |
| `ANDROID_RELEASE_ALIAS` | Alias of the private key in that keystore |
| `ANDROID_RELEASE_KEY_PASSWORD` | Password for the private key, which may match the keystore password |

On Linux with Wayland, copy the encoded keystore to the clipboard with `base64 -w 0 /path/to/upload.jks | wl-copy --sensitive`. Paste it into the first secret. Keep the keystore and its encoded contents out of Git.

The Android job creates a temporary keystore, sets `ANDROID_RELEASE_STORE_FILE`, and compares the signed APK’s certificate with the selected key before uploading. Local release builds without that path use the debug key. The Linux build uses no signing secrets. GitHub provides the token for attaching downloads.

## License

Copyright © 2026 Hugo DELAUNAY “Skyost”

Think Dumb is free software. You can redistribute it and modify it under the [GNU General Public License, version 3 only](LICENSE) (`GPL-3.0-only`). Think Dumb comes without warranty to the extent permitted by law.
