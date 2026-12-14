<div align="center">

<img src="docs/images/banner-binary-en.svg" alt="TrollGram — Telegram client for iOS with tweaks" width="100%">

**English** &nbsp;|&nbsp; [Русский](docs/README.ru.md)

<a href="https://github.com/vnikolas2009/TrollGram/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/vnikolas2009/TrollGram?color=00c853&style=flat-square&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/releases"><img alt="iOS" src="https://img.shields.io/badge/platform-iOS-00c853?logo=apple&style=flat-square&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/blob/master/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-GPL--2.0-00c853?style=flat-square&labelColor=06140b"></a>
<a href="https://t.me/TrollTweaks"><img alt="TrollTweaks" src="https://img.shields.io/badge/channel-TrollTweaks-00c853?logo=telegram&logoColor=00ff66&style=flat-square&labelColor=06140b"></a>

### Telegram channel: [t.me/TrollTweaks](https://t.me/TrollTweaks)

[Features](#features) &nbsp;/&nbsp; [Install](#install) &nbsp;/&nbsp; [Build](#build) &nbsp;/&nbsp; [Community](#community)

</div>

<br>

> **TrollGram** is an unofficial Telegram client for iOS, built on Telegram iOS and Swiftgram, with extra privacy tweaks.

## Features

### Invisibility

| Tweak | What it does |
| :--- | :--- |
| `Ghost Mode` | Master switch for the options below |
| `Hide Online Status` | You do not appear online |
| `Hide Read Receipts` | Messages are not marked as read for others |
| `Hide Typing Status` | No “typing…” indicator |
| `Hide Uploading Status` | No upload indicator |

### Messages and media

| Tweak | What it does |
| :--- | :--- |
| `Anti-Delete` | Keeps a local copy of deleted messages |
| `Edit History` | Keeps earlier versions of edited messages |
| `View Once Media` | Keeps view-once media from expiring |
| `Copy Protected Content` | Allows copying in protected chats |
| `Remove Sponsored Messages` | Hides ads in channels |

> [!NOTE]
> These tweaks work on your device. They do not guarantee anonymity or protection from Telegram's servers.

> [!IMPORTANT]
> **Plugins are not supported for now.** exteraGram plugins depend on Android internals, so they most likely cannot be done properly on iPhone.

## Install

1. Open the [latest release](https://github.com/vnikolas2009/TrollGram/releases/latest).
2. Download `TrollGram.ipa`. It is **unsigned**.
3. Install it with TrollStore (supported iOS versions only) or sign it with your own certificate.

## Build

Requires macOS, Xcode, Python 3 and Git.

```bash
git clone --recursive https://github.com/vnikolas2009/TrollGram.git
cd TrollGram

python3 build-system/Make/Make.py \
  --cacheDir="$HOME/bazel-cache" \
  --bazelUserRoot="$HOME/bazel-trollgram" \
  --overrideXcodeVersion \
  build \
  --configurationPath=build-system/appstore-configuration.json \
  --codesigningInformationPath=build-system/fake-codesigning \
  --configuration=release_arm64 \
  --buildNumber=1000 \
  --skipDsym
```

<details>
<summary><b>Build with GitHub Actions</b></summary>

<br>

Run the [build workflow](.github/workflows/build-ipa.yml). First add `TG_API_ID` and `TG_API_HASH` from [my.telegram.org/apps](https://my.telegram.org/apps) under **Settings → Secrets and variables → Actions**. Without them the login code does not arrive.

</details>

## Community

<div align="center">

News and tweaks:

## [t.me/TrollTweaks](https://t.me/TrollTweaks)

</div>

Bugs and ideas: [open an issue](https://github.com/vnikolas2009/TrollGram/issues) or read the [contributing guide](CONTRIBUTING.md).

---

## Credits

[Telegram iOS](https://github.com/TelegramMessenger/Telegram-iOS) &nbsp;/&nbsp; [Swiftgram](https://github.com/Swiftgram/Telegram-iOS) &nbsp;/&nbsp; [exteraGram](https://github.com/exteraSquad/exteraGram) (inspiration)

## License

<sub>TrollGram is an unofficial project, not affiliated with or endorsed by Telegram. Telegram is a trademark of its owner. Distributed under [GPL-2.0](LICENSE) or later; third-party components have their own licenses.</sub>
