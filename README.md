# Sealed — Adult Catholic Confirmation

**Version 1.1.0 • Native SwiftUI • iOS / iPadOS 17+ • Offline**

Sealed is an independent study companion for adults preparing for the Catholic sacrament of Confirmation or exploring Christian initiation. Its original catechesis is guided by the Catechism of the Catholic Church, the Latin Church's Code of Canon Law and USCCB resources, linked within the app.

## Features

- **Journey:** resume the next lesson, see reading and planning progress, and access a daily prayer. The dashboard uses a native fold-aware two-pane arrangement for wider displays.
- **Learn:** 16 structured lessons on Catholic foundations, sacraments, Confirmation and discipleship, with Scripture and Catechism references, practice activities, and autosaved reflection fields.
- **Review:** 48 multiple-choice questions with explanatory feedback, individual lesson review, a shuffled full-course practice review, best-score history and flashcards.
- **Prayer:** 19 traditional prayers, original devotional prayers, and guides; favorites, search, confession preparation and an interactive, bead-by-bead guided Rosary.
- **Saints:** 22 searchable saint profiles, favorites and a personal Confirmation saint selection.
- **Prepare:** choose an appropriate parish-discussion path, manage your parish/sponsor/date, use a personal planning checklist, and learn what to expect at the celebration.
- **Journal:** local journal, lesson reflections, editing/deletion, and optional manual sharing.
- **Settings:** optional local daily prayer notification, official Church reference links, and privacy information.

No backend, advertisements, analytics, external packages, login or subscription. Content remains available offline; the external reference links require internet access. App data stays in its local container (iOS device backup settings may apply). The app does not assess official sacramental readiness or replace parish formation. Names, calendars and practical expectations can vary.

## Build in Xcode (Mac)

1. Unzip this project. Open **Sealed.xcodeproj** using Xcode 27.x (27.1 or later for the iPhone Duo simulator).
2. Select the shared **Sealed** scheme and an iPhone Duo simulator in Device Hub, or another iPhone/iPad simulator, and press Run.
3. For device installation through Xcode, select the app target, choose your signing team in Signing & Capabilities, and change the bundle identifier if necessary. Default identifier: `com.zippyy.sealed.confirmation`.
4. Choose a supported device and Run.

The minimum deployment target remains iOS/iPadOS 17. The binary must be built with the iOS 27 SDK for native Duo resizing. On iOS 27, the Journey and Prepare screens use SwiftUI's native `ArrangementView` and reserved-region queries to place two scrollable panes around the fold. Learn, Prayer and Saints use a single `NavigationSplitView` that collapses on the outer display and expands into a list and readable detail pane on the inner display. Native navigation and tab bars can reposition with the system; no device identifiers or screen sizes are hard-coded.

### iPhone Duo layout verification

In Xcode 27.1 or later, run Sealed on an iPhone Duo simulator in Device Hub. Test closed, partially open and fully open using the pose controls below the bezel, in both orientations. Open a lesson, a quiz, a prayer and the Rosary before changing poses to verify navigation and study state. Check the Journey and Prepare panes, search fields, toolbar actions, journal editing and larger Dynamic Type sizes. The CI smoke test launches the app and captures one default-pose screenshot when the simulator is available; it does not replace interactive pose testing or physical-device validation.

Apple's guidance: [Preparing your app for iPhone Duo](https://developer.apple.com/iphone-duo/prepare/) and [Designing for iPhone Duo](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo).

## Build an unsigned IPA (Mac)

From the project root:

```bash
bash scripts/build-ipa.sh
```

The output is `build/Sealed-unsigned.ipa`. It is a Release configuration device build packaged without a signing identity. This file is **not installable as-is**. Use a valid certificate and matching provisioning profile through an authorized signing workflow (for example your own signing setup). A simulator build cannot be signed into an installable device IPA.

## Build an unsigned IPA using GitHub Actions

The workflow runs on GitHub's dedicated `xcode-27` runner and prefers stable Xcode 27.2 when installed. It verifies the device and simulator SDK versions before compilation and verifies the packaged device binary metadata afterward.

1. Open [this repository's Actions](https://github.com/zippyy/Sealed-ios/actions).
2. Select **Build Sealed iOS IPA → Run workflow** if a push build has not already started.
3. The workflow validates the content, compiles both simulator and device builds, and uploads the unsigned `Sealed-unsigned-IPA` artifact.
4. Download the artifact ZIP, extract `Sealed-unsigned.ipa`, and sign it with your own valid provisioning workflow.
5. When an iPhone Duo simulator is installed on the runner, the workflow also runs a launch smoke check and uploads a screenshot/status in `Sealed-iPhone-Duo-smoke`.

The existing bundle identifier and local data schema are unchanged. Installing an update with the same identifier and compatible signing configuration should retain the study data. Hardware testing is a separate step.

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
- `scripts/build-ipa.sh` — macOS unsigned device IPA builder and SDK metadata check
- `scripts/verify-xcode.sh` — checks that Xcode and both iOS SDKs are version 27
- `scripts/smoke-duo.py` — iPhone Duo simulator boot/install/launch check
- `.github/workflows/build.yml` — macOS CI and downloadable IPA artifact

Run the portable checks: `python3 scripts/validate.py`.

## Source and pastoral notes

The app includes original study explanations rather than reproducing the Catechism or copyrighted liturgical texts. Traditional prayers are provided in historical English wording; the Nicene Creed is a study summary, not an official text for liturgy. Confirmation ritual descriptions are original overviews; use your parish's approved ritual texts and instructions.

For the Latin Church, relevant references include CCC 1285–1321, CCC 1830–1832, canons 874 and 879–896, and the USCCB's Christian Initiation of Adults guidance. The app was not reviewed or endorsed by a priest or diocesan authority.
