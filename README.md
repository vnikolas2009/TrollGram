<div align="center">

<img src="docs/images/banner-binary-en.svg" alt="TrollGram — an unofficial Telegram client for iOS" width="100%">

<br><br>

**🇬🇧 English** · [🇷🇺 Русский](docs/README.ru.md)

<a href="https://github.com/vnikolas2009/TrollGram/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/vnikolas2009/TrollGram?style=for-the-badge&color=00c853&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/releases"><img alt="iOS" src="https://img.shields.io/badge/platform-iOS-00c853?style=for-the-badge&logo=apple&labelColor=06140b"></a>
<a href="https://swift.org"><img alt="Swift" src="https://img.shields.io/badge/built_with-Swift-00c853?style=for-the-badge&logo=swift&logoColor=00ff66&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/blob/master/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-GPL--2.0-00c853?style=for-the-badge&labelColor=06140b"></a>
<a href="https://t.me/TrollCerts"><img alt="Telegram" src="https://img.shields.io/badge/channel-%40TrollCerts-00c853?style=for-the-badge&logo=telegram&logoColor=00ff66&labelColor=06140b"></a>

[Features](#-features) · [Installation](#-installation) · [Building](#-building) · [Community](#-community) · [Credits](#-credits)

<sub><i>Independent open-source project. Not affiliated with or endorsed by Telegram.</i></sub>

</div>

---

## ✨ Features

TrollGram is an iOS Telegram client built on **Telegram iOS** and **Swiftgram**, with extra privacy controls.

| 👻 Ghost mode | 🗂 Messages and media |
| :--- | :--- |
| **Ghost Mode** — one master switch | **Anti-Delete** — keeps a local copy of deleted messages |
| **Hide Online Status** | **Edit History** — keeps previous versions of edited messages |
| **Hide Read Receipts** | **View Once Media** |
| **Hide Typing Status** | **Copy Protected Content** |
| **Hide Uploading Status** | **Remove Sponsored Messages** |

> [!NOTE]
> These features work on the client side. They do not guarantee anonymity or protection from Telegram's servers.

> [!IMPORTANT]
> **Plugins are not supported for now** and the plugin code has been removed. exteraGram plugins depend on Android and Java internals, so they most likely cannot be implemented properly on iPhone.

## 📲 Installation

**1.** Open [**Releases**](https://github.com/vnikolas2009/TrollGram/releases/latest).

**2.** Pick a file:

| File | For |
| :--- | :--- |
| `TrollGram.ipa` | Unsigned. TrollStore (supported iOS versions only) or your own signing |
| `TrollGram-signed.ipa` | Signed with the repository certificate and profile |

**3.** Install it with your signing tool. Requirements depend on the signing method and your iOS version.

## 🛠 Building

You need **macOS**, **Xcode**, **Python 3** and **Git**.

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
<summary><b>⚙️ Building with GitHub Actions</b></summary>

<br>

Workflow: [`.github/workflows/build-ipa.yml`](.github/workflows/build-ipa.yml)

Add these under **Settings → Secrets and variables → Actions**:

| Secret | Purpose |
| :--- | :--- |
| `TG_API_ID`, `TG_API_HASH` | Your own app from [my.telegram.org/apps](https://my.telegram.org/apps) |
| `P12_BASE64`, `P12_PASSWORD` | Signing certificate (optional) |
| `MOBILEPROVISION_BASE64` | Provisioning profile (optional) |

Without your own `api_id` and `api_hash`, the login code is **not delivered** to the built app.

> [!CAUTION]
> Never commit certificates, provisioning profiles or passwords to the repository.

</details>

<details>
<summary><b>📁 Project structure</b></summary>

<br>

| Path | Description |
| :--- | :--- |
| `Swiftgram/SGTrollPrivacy` | Privacy options |
| `Swiftgram/SGTrollPrivacyCore` | Passes the options to Telegram Core |
| `Swiftgram/SGSettingsUI` | Settings screen |
| `submodules/TelegramCore` | Telegram Core |

</details>

## 💬 Community

<div align="center">

<a href="https://t.me/TrollCerts"><img alt="TrollCerts on Telegram" src="https://img.shields.io/badge/Telegram_channel-%40TrollCerts-00c853?style=for-the-badge&logo=telegram&logoColor=00ff66&labelColor=06140b"></a>

**[t.me/TrollCerts](https://t.me/TrollCerts)**

</div>

Found a bug or have an idea? [Open an issue](https://github.com/vnikolas2009/TrollGram/issues) or read [CONTRIBUTING](CONTRIBUTING.md).

## 🙏 Credits

- [Telegram iOS](https://github.com/TelegramMessenger/Telegram-iOS)
- [Swiftgram](https://github.com/Swiftgram/Telegram-iOS)
- [exteraGram](https://github.com/exteraSquad/exteraGram) — inspiration

## ⚖️ Disclaimer and license

TrollGram is an unofficial third-party project. It is not affiliated with, endorsed by or sponsored by Telegram or any of the projects listed above. Telegram is a trademark of its respective owner.

Distributed under the [GNU GPL, version 2](LICENSE) or later. Some third-party components have their own licenses.
