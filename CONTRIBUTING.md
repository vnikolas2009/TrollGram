<div align="center">

<img src="docs/images/contributing-en.svg" alt="Contributing to TrollGram" width="100%">

<br><br>

**🇬🇧 English** · [🇷🇺 Русский](docs/CONTRIBUTING.ru.md)

[Start](#-before-you-start) · [Setup](#-setup) · [Code](#-code) · [Pull requests](#-pull-requests) · [Bugs](#-bug-reports) · [README](README.md)

</div>

---

## 🧭 Before you start

- Search [existing issues and pull requests](https://github.com/vnikolas2009/TrollGram/issues).
- For a large change, open an issue first and describe the idea.
- Small fixes need no prior discussion.

## 🛠 Setup

You need **macOS**, **Xcode** (version in [`versions.json`](versions.json)), **Python 3** and **Git**.

```bash
git clone --recursive https://github.com/vnikolas2009/TrollGram.git
cd TrollGram
```

The build command is in the [README](README.md#-building).

## 🧩 Code

| Do | Avoid |
| :--- | :--- |
| Keep the diff small and focused | Reformatting upstream files |
| Follow the style of the surrounding code | Unrelated changes in one request |
| Keep existing defaults and data formats | New dependencies without a reason |

> [!IMPORTANT]
> Never commit certificates, provisioning profiles, IPA files, logs or credentials.

### Privacy features

For changes to read receipts, presence, message archiving, protected or view-once media, explain:

1. What behaviour changes and in which chats.
2. What is stored on the device.
3. Known limitations. A client-side feature is never a full privacy guarantee.

## 🔀 Pull requests

Describe **what** changed, **why**, **how you tested it** and **what is not covered**. If you could not build the app, say so.

```text
fix: correct archive lookup
feat: add privacy setting
docs: update installation steps
```

## 🐞 Bug reports

Include the device model, iOS version, TrollGram version, steps to reproduce, expected and actual result, and a screenshot or log without personal data.

> [!CAUTION]
> Do not publish security vulnerabilities in a public issue. Contact the maintainer privately first.

## 💬 Community

Telegram channel: [**@TrollCerts**](https://t.me/TrollCerts)

<sub>By contributing you agree that your work is distributed under the project [license](LICENSE).</sub>
