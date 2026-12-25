<div align="center">
  <img src="docs/icon.svg" width="82" height="82" alt="">
  <h1>Think Dumb</h1>
  <p><strong>One sticky note that saves as you type.</strong><br>
  Open the app and start typing. Your note is there when you come back.<br>
  Works offline, with no account or ads.</p>
  <p>
    <a href="https://play.google.com/store/apps/details?id=fr.skyost.thinkdumb"><img src="docs/google-play.png" height="48" alt="Get Think Dumb on Google Play"></a>
  </p>
  <p>
    <a href="https://github.com/Skyost/ThinkDumb/releases/latest">Download on GitHub</a> ·
    <a href="#get-think-dumb">Installation guide</a> ·
    <a href="CHANGELOG.md">What’s new</a>
  </p>
</div>

<p align="center">
  <a href="docs/screenshots/en/android-light.png"><img src="docs/screenshots/en/android-light.png" width="28%" alt="Android editor with a highlighted meeting time and a packing checklist"></a>
  <a href="docs/screenshots/en/linux-dark.png"><img src="docs/screenshots/en/linux-dark.png" width="41%" alt="Linux editor in dark mode with a window pin and formatting toolbar"></a>
  <a href="docs/android-widget-fr.png"><img src="docs/android-widget-fr.png" width="24%" alt="Think Dumb widget on an Android home screen in French"></a>
</p>

<p align="center">
  <a href="docs/screenshots/en">English screenshots</a> ·
  <a href="docs/screenshots/fr">Captures en français</a>
</p>

## Keep your note in sight

Highlight the time of the last train home. Turn your packing list into a checklist. Cross off each item as it goes into your bag. The editor follows your system’s light or dark theme.

**On desktop**, click the pin to keep the note above other windows until you unpin it or quit. Some Linux desktops running Wayland may ignore this setting.

**On Android**, add Think Dumb from the home screen widget picker. Scroll to read your note. Tap the text or a checkbox to open the editor. Anyone who can see your home screen can read the entire note.

## Get Think Dumb

Install the app from [Google Play](https://play.google.com/store/apps/details?id=fr.skyost.thinkdumb) or look under **Assets** in the [latest GitHub release](https://github.com/Skyost/ThinkDumb/releases/latest). Available downloads vary by release.

| Platform | Download | How to start |
| --- | --- | --- |
| Android | `thinkdumb-android.apk` | Open the APK to install it. |
| Linux x64 | `thinkdumb-linux-x64.tar.gz` | Extract the archive and run `thinkdumb/thinkdumb`. |
| Windows x64 | `thinkdumb-windows-x64.zip` | Extract the whole ZIP and run `thinkdumb.exe` from that folder. |
| macOS 12+ | `thinkdumb-macos.zip` | Extract `Think Dumb.app` and move it to Applications. |

Windows and macOS may warn you or block the first launch. The Windows app is unsigned and the Mac app isn’t notarized.

**iOS 15+** is available [from source](CONTRIBUTING.md#run-the-app). Installing on an iPhone or iPad requires a signed build.

## Tips and shortcuts

<details>
<summary><strong>Customize the Android widget</strong></summary>

Choose from seven paper colors, adjust text size and background opacity, or hide the title and icon. Each widget has its own settings. Preview the changes, then tap **Save**.

To change them later, long-press the widget and open its settings. If your launcher doesn’t offer that option, remove the widget and add it again. Your note stays in the app.

The widget is read-only. Use the arrows to turn pages in long notes.

</details>

<details>
<summary><strong>Formatting, links and keyboard shortcuts</strong></summary>

Select text or choose a style before typing. The toolbar supports **bold**, *italic*, ~~strikethrough~~, highlights, bullets and checklists. **Undo** and **Redo** are at the top.

Long-press a link on Android or iOS. On desktop, hold <kbd>Ctrl</kbd> while clicking. Use <kbd>⌘</kbd> in place of <kbd>Ctrl</kbd> on macOS and iOS.

| Action | Shortcut |
| --- | --- |
| Toggle bold or italic | <kbd>Ctrl</kbd> + <kbd>B</kbd> or <kbd>Ctrl</kbd> + <kbd>I</kbd> |
| Indent a list item | <kbd>Tab</kbd> |
| Move focus to the toolbar | <kbd>F6</kbd> |
| Save immediately | <kbd>Ctrl</kbd> + <kbd>S</kbd> |

</details>

## Where your note lives

Each device keeps its own note. Think Dumb saves it locally without encryption and doesn’t sync it across devices. Your operating system may include it in backups. See the [privacy policy](PRIVACY.md) for details.

- **Note not saved** — Keep the editor open and choose **Retry**. Wait for **Saved** before quitting.
- **Note saved, widget not updated** — Your changes are safe. Choose **Retry** to refresh the Android widget.

<details>
<summary><strong>Find the saved file on desktop</strong></summary>

Close the app after it finishes saving. These are the usual locations of `note.json`.

| Platform | File |
| --- | --- |
| Linux | `~/.local/share/fr.skyost.thinkdumb/note.json` |
| macOS | `~/Library/Containers/fr.skyost.thinkdumb/Data/Library/Application Support/fr.skyost.thinkdumb/note.json` |
| Windows | `%APPDATA%\Skyost\Think Dumb\note.json` |

If Think Dumb can’t read the file when it starts, it leaves the file untouched.

</details>

---

*Why Think Dumb?* It’s a playful, literal translation of *pense-bête*, French for a reminder note.

[Report a bug](https://github.com/Skyost/ThinkDumb/issues/new) · [Contributing](CONTRIBUTING.md) · [Terms of use](TERMS.md)

Copyright © 2026 Hugo DELAUNAY “Skyost”. Think Dumb is free software distributed under the [GNU GPL v3 only](LICENSE), without warranty. Open **About → Licenses** for third-party notices.
