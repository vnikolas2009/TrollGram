<div align="center">

<img src="images/banner-binary-ru.svg" alt="TrollGram — неофициальный клиент Telegram для iOS" width="100%">

<br><br>

[🇬🇧 English](../README.md) · **🇷🇺 Русский**

<a href="https://github.com/vnikolas2009/TrollGram/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/vnikolas2009/TrollGram?style=for-the-badge&color=00c853&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/releases"><img alt="iOS" src="https://img.shields.io/badge/platform-iOS-00c853?style=for-the-badge&logo=apple&labelColor=06140b"></a>
<a href="https://swift.org"><img alt="Swift" src="https://img.shields.io/badge/built_with-Swift-00c853?style=for-the-badge&logo=swift&logoColor=00ff66&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/blob/master/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-GPL--2.0-00c853?style=for-the-badge&labelColor=06140b"></a>
<a href="https://t.me/TrollCerts"><img alt="Telegram" src="https://img.shields.io/badge/канал-%40TrollCerts-00c853?style=for-the-badge&logo=telegram&logoColor=00ff66&labelColor=06140b"></a>

[Возможности](#-возможности) · [Установка](#-установка) · [Сборка](#-сборка) · [Сообщество](#-сообщество) · [Благодарности](#-благодарности)

<sub><i>Независимый проект с открытым кодом. Не связан с Telegram и не одобрен им.</i></sub>

</div>

---

## ✨ Возможности

TrollGram — клиент Telegram для iOS на базе **Telegram iOS** и **Swiftgram** с дополнительными настройками приватности.

| 👻 Режим призрака | 🗂 Сообщения и медиа |
| :--- | :--- |
| **Ghost Mode** — общий переключатель | **Anti-Delete** — локальная копия удалённых сообщений |
| **Hide Online Status** — скрывает «в сети» | **Edit History** — прежние версии изменённых сообщений |
| **Hide Read Receipts** — без отметок о прочтении | **View Once Media** — одноразовые медиа |
| **Hide Typing Status** — без «печатает…» | **Copy Protected Content** — копирование защищённого |
| **Hide Uploading Status** — без статуса загрузки | **Remove Sponsored Messages** — без рекламы |

> [!NOTE]
> Функции работают на стороне клиента и не гарантируют анонимность или защиту от серверов Telegram.

> [!IMPORTANT]
> **Плагины пока не поддерживаются**, их код удалён. Плагины exteraGram завязаны на внутренности Android и Java, поэтому на iPhone их, скорее всего, нормально не реализовать.

## 📲 Установка

**1.** Откройте [**Releases**](https://github.com/vnikolas2009/TrollGram/releases/latest).

**2.** Выберите файл:

| Файл | Для чего |
| :--- | :--- |
| `TrollGram.ipa` | Без подписи. TrollStore (только на поддерживаемых версиях iOS) или своя подпись |
| `TrollGram-signed.ipa` | Подписан сертификатом и профилем репозитория |

**3.** Установите своим инструментом подписи. Требования зависят от способа подписи и версии iOS.

## 🛠 Сборка

Нужны **macOS**, **Xcode**, **Python 3** и **Git**.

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
<summary><b>⚙️ Сборка через GitHub Actions</b></summary>

<br>

Workflow: [`.github/workflows/build-ipa.yml`](../.github/workflows/build-ipa.yml)

Добавьте в **Settings → Secrets and variables → Actions**:

| Секрет | Зачем |
| :--- | :--- |
| `TG_API_ID`, `TG_API_HASH` | Своё приложение с [my.telegram.org/apps](https://my.telegram.org/apps) |
| `P12_BASE64`, `P12_PASSWORD` | Сертификат подписи (необязательно) |
| `MOBILEPROVISION_BASE64` | Профиль (необязательно) |

Без своих `api_id` и `api_hash` код входа в собранное приложение **не придёт**.

> [!CAUTION]
> Не добавляйте сертификаты, профили и пароли в репозиторий.

</details>

<details>
<summary><b>📁 Структура проекта</b></summary>

<br>

| Путь | Описание |
| :--- | :--- |
| `Swiftgram/SGTrollPrivacy` | Настройки приватности |
| `Swiftgram/SGTrollPrivacyCore` | Передаёт настройки в Telegram Core |
| `Swiftgram/SGSettingsUI` | Экран настроек |
| `submodules/TelegramCore` | Telegram Core |

</details>

## 💬 Сообщество

<div align="center">

<a href="https://t.me/TrollCerts"><img alt="TrollCerts в Telegram" src="https://img.shields.io/badge/Telegram_канал-%40TrollCerts-00c853?style=for-the-badge&logo=telegram&logoColor=00ff66&labelColor=06140b"></a>

**[t.me/TrollCerts](https://t.me/TrollCerts)**

</div>

Нашли ошибку или есть идея? [Создайте issue](https://github.com/vnikolas2009/TrollGram/issues) или прочитайте [CONTRIBUTING](CONTRIBUTING.ru.md).

## 🙏 Благодарности

- [Telegram iOS](https://github.com/TelegramMessenger/Telegram-iOS)
- [Swiftgram](https://github.com/Swiftgram/Telegram-iOS)
- [exteraGram](https://github.com/exteraSquad/exteraGram) — источник идей

## ⚖️ Отказ от ответственности и лицензия

TrollGram — неофициальный сторонний проект. Он не связан с Telegram и перечисленными выше проектами, не одобрен и не спонсируется ими. Telegram — товарный знак его правообладателя.

Распространяется по [GNU GPL версии 2](../LICENSE) или новее. У некоторых сторонних компонентов свои лицензии.
