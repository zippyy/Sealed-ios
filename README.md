# Sealed — Adult Catholic Confirmation

**Version 1.0.0 • Native SwiftUI • iOS / iPadOS 17+ • Offline**

Sealed is an independent study companion for adults preparing for the Catholic sacrament of Confirmation or exploring Christian initiation. Its original catechesis is guided by the Catechism of the Catholic Church, the Latin Church's Code of Canon Law and USCCB resources, linked within the app.

## Features

- **Journey:** resume the next lesson, see reading and planning progress, and access a daily prayer. The dashboard uses an adaptive grid for wider displays.
- **Learn:** 16 structured lessons on Catholic foundations, sacraments, Confirmation and discipleship, with Scripture and Catechism references, practice activities, and autosaved reflection fields.
- **Review:** 48 multiple-choice questions with explanatory feedback, individual lesson review, a shuffled full-course practice review, best-score history and flashcards.
- **Prayer:** 19 traditional prayers, original devotional prayers, and guides; favorites, search, confession preparation and an interactive, bead-by-bead guided Rosary.
- **Saints:** 22 searchable saint profiles, favorites and a personal Confirmation saint selection.
- **Prepare:** choose an appropriate parish-discussion path, manage your parish/sponsor/date, use a personal planning checklist, and learn what to expect at the celebration.
- **Journal:** local journal, lesson reflections, editing/deletion, and optional manual sharing.
- **Settings:** optional local daily prayer notification, official Church reference links, and privacy information.

No backend, advertisements, analytics, external packages, login or subscription. Content remains available offline; the external reference links require internet access. App data stays in its local container (iOS device backup settings may apply). The app does not assess official sacramental readiness or replace parish formation. Names, calendars and practical expectations can vary.

## Build in Xcode (Mac)

1. Unzip this project. Open **Sealed.xcodeproj** using Xcode 16 or later.
2. Select the shared **Sealed** scheme and an iPhone or iPad simulator and press Run.
3. For device installation through Xcode, select the app target, choose your signing team in Signing & Capabilities, and change the bundle identifier if necessary. Default identifier: `com.zippyy.sealed.confirmation`.
4. Choose a supported device and Run.

The minimum deployment target is iOS/iPadOS 17. The adaptive SwiftUI interface supports compact and wider layouts and landscape/portrait. A specific foldable device's hardware behavior has not been validated.

## Build an unsigned IPA (Mac)

From the project root:

```bash
bash scripts/build-ipa.sh
```

The output is `build/Sealed-unsigned.ipa`. It is a Release configuration device build packaged without a signing identity. This file is **not installable as-is**. Use a valid certificate and matching provisioning profile through an authorized signing workflow (for example your own signing setup). A simulator build cannot be signed into an installable device IPA.

## Build an unsigned IPA using GitHub Actions

The included workflow is ready for a GitHub repository:

1. Create a repository you control and upload the **contents** of this project directory, including the hidden `.github` folder, to its `main` branch.
2. In GitHub, go to **Actions → Build Sealed iOS IPA → Run workflow** if a push build has not already started.
3. The workflow validates the content, compiles a simulator build, compiles a device build and uploads the unsigned `Sealed-unsigned-IPA` artifact.
4. Download the artifact ZIP, extract `Sealed-unsigned.ipa`, and sign it with your own valid provisioning workflow.

No repository was created or modified for this delivery. A macOS runner is required; the source files and static validation have been completed in Linux, but Xcode compilation, simulator testing, notification permission testing and hardware installation have not been performed.

## Project structure

- `Sealed.xcodeproj/` — ready-to-open Xcode project with shared scheme
- `Sealed/SealedApp.swift` — app entry, tab navigation, theme and dashboard
- `Sealed/Models.swift` — curriculum decoding, persistence, reminders
- `Sealed/Learning.swift` — lessons, quizzes, cards and handbook
- `Sealed/PrayerAndSaints.swift` — prayer library, Rosary and saints
- `Sealed/Preparation.swift` — planning, sponsor, ritual guide, journal, settings
- `Sealed/Resources/curriculum.json` — bundled study material
- `Sealed/Assets.xcassets/` — original app icon
- `scripts/validate.py` — portable data/project integrity validation
- `scripts/build-ipa.sh` — macOS unsigned device IPA builder
- `.github/workflows/build.yml` — macOS CI and downloadable IPA artifact

Run the portable checks: `python3 scripts/validate.py`.

## Source and pastoral notes

The app includes original study explanations rather than reproducing the Catechism or copyrighted liturgical texts. Traditional prayers are provided in historical English wording; the Nicene Creed is a study summary, not an official text for liturgy. Confirmation ritual descriptions are original overviews; use your parish's approved ritual texts and instructions.

For the Latin Church, relevant references include CCC 1285–1321, CCC 1830–1832, canons 874 and 879–896, and the USCCB's Christian Initiation of Adults guidance. The app was not reviewed or endorsed by a priest or diocesan authority.
