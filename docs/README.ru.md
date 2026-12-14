<div align="center">

<img src="images/banner-binary-ru.svg" alt="TrollGram — клиент Telegram для iOS с твиками" width="100%">

[English](../README.md) &nbsp;|&nbsp; **Русский**

<a href="https://github.com/vnikolas2009/TrollGram/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/vnikolas2009/TrollGram?color=00c853&style=flat-square&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/releases"><img alt="iOS" src="https://img.shields.io/badge/platform-iOS-00c853?logo=apple&style=flat-square&labelColor=06140b"></a>
<a href="https://github.com/vnikolas2009/TrollGram/blob/master/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-GPL--2.0-00c853?style=flat-square&labelColor=06140b"></a>
<a href="https://t.me/TrollTweaks"><img alt="TrollTweaks" src="https://img.shields.io/badge/канал-TrollTweaks-00c853?logo=telegram&logoColor=00ff66&style=flat-square&labelColor=06140b"></a>

### Telegram-канал: [t.me/TrollTweaks](https://t.me/TrollTweaks)

[Возможности](#возможности) &nbsp;/&nbsp; [Установка](#установка) &nbsp;/&nbsp; [Сборка](#сборка) &nbsp;/&nbsp; [Сообщество](#сообщество)

</div>

<br>

> **TrollGram** — неофициальный клиент Telegram для iOS на базе Telegram iOS и Swiftgram с дополнительными твиками приватности.

## Возможности

### Невидимость

| Твик | Что делает |
| :--- | :--- |
| `Ghost Mode` | Общий переключатель для функций ниже |
| `Hide Online Status` | Вас не видно «в сети» |
| `Hide Read Receipts` | Собеседник не видит, что вы прочитали |
| `Hide Typing Status` | Не показывает «печатает…» |
| `Hide Uploading Status` | Не показывает статус загрузки |

### Сообщения и медиа

| Твик | Что делает |
| :--- | :--- |
| `Anti-Delete` | Сохраняет локальную копию удалённых сообщений |
| `Edit History` | Сохраняет прежние версии изменённых сообщений |
| `View Once Media` | Одноразовые медиа не исчезают |
| `Copy Protected Content` | Копирование в защищённых чатах |
| `Remove Sponsored Messages` | Убирает рекламу в каналах |

> [!NOTE]
> Твики работают на вашем устройстве и не гарантируют анонимность или защиту от серверов Telegram.

> [!IMPORTANT]
> **Плагины пока не поддерживаются.** Плагины exteraGram завязаны на внутренности Android, поэтому на iPhone их, скорее всего, нормально не сделать.

## Установка

1. Откройте [последний релиз](https://github.com/vnikolas2009/TrollGram/releases/latest).
2. Скачайте `TrollGram.ipa`. Он **без подписи**.
3. Установите через TrollStore (только на поддерживаемых версиях iOS) или подпишите своим сертификатом.

## Сборка

Нужны macOS, Xcode, Python 3 и Git.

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
<summary><b>Сборка через GitHub Actions</b></summary>

<br>

Запустите [workflow сборки](../.github/workflows/build-ipa.yml). Сначала добавьте `TG_API_ID` и `TG_API_HASH` с [my.telegram.org/apps](https://my.telegram.org/apps) в **Settings → Secrets and variables → Actions**. Без них код входа не придёт.

</details>

## Сообщество

<div align="center">

Новости и твики:

## [t.me/TrollTweaks](https://t.me/TrollTweaks)

</div>

Ошибки и идеи: [создайте issue](https://github.com/vnikolas2009/TrollGram/issues) или прочитайте [руководство участника](CONTRIBUTING.ru.md).

---

## Благодарности

[Telegram iOS](https://github.com/TelegramMessenger/Telegram-iOS) &nbsp;/&nbsp; [Swiftgram](https://github.com/Swiftgram/Telegram-iOS) &nbsp;/&nbsp; [exteraGram](https://github.com/exteraSquad/exteraGram) (источник идей)

## Лицензия

<sub>TrollGram — неофициальный проект, не связанный с Telegram и не одобренный им. Telegram — товарный знак правообладателя. Распространяется по [GPL-2.0](../LICENSE) или новее; у сторонних компонентов свои лицензии.</sub>
