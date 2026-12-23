# Developer Setup Guide

This guide explains how to set up and run the Thiruppugazh application on your local development environment.

## Prerequisites

-   **Flutter SDK**: Ensure you have the latest stable version of Flutter installed.
    -   `flutter doctor` should verify your installation.
-   **Dart SDK**: Included with Flutter.
-   **Android Studio / Xcode**: For emulator/simulator management and platform-specific builds.
-   **VS Code** (Recommended): With Flutter and Dart extensions.

## Getting Started

1.  **Clone the Repository**
    ```bash
    git clone <repository-url>
    cd thiruppugazh
    ```

2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```

3.  **Run the Application**
    -   **Android Emulator / Device**:
        ```bash
        flutter run
        ```
    -   **iOS Simulator / Device** (macOS only):
        ```bash
        open ios/Runner.xcworkspace
        # Or:
        flutter run -d <device-id>
        ```
    -   The app targets **Android** (the `ios/` folder is kept for a possible
        future iOS build). There are no Windows, Linux or macOS builds; those
        folders were removed. `flutter test` runs the database tests on your
        computer through `sqflite_common_ffi`, a dev-only dependency.

## Project Structure

-   `lib/`: Contains all Dart source code.
    -   `constants/`: App-wide constants, including `dbVersion` and preference keys.
    -   `data/`: Database helper, schema and migrations, models and repositories.
    -   `l10n/`: Localization files (ARB).
    -   `providers/`: State management (ChangeNotifiers).
    -   `services/`: Backup, reminders, search, and the learning, quiz and prayer rules.
    -   `theme/`: Colours and component themes.
    -   `ui/`: Screens and widgets.
    -   `utils/`: Helper utilities.
-   `assets/`: Images, the mascot, the pre-populated database (`thiruppugazh.db`), and the read-only prayers and Learning path (JSON).
-   `test/`: Unit and widget tests.
-   `scripts/`: Python tools that build the bundled data. `songs/` is kept only on the maintainer's computer, so the first two cannot run from a fresh clone.
    -   `build_db.py`: Rebuilds `assets/thiruppugazh.db` and the migration JSON from `songs/*.json`.
    -   `song_data_v8.py`: Song text corrections, and the update file that applies them to installed apps.
    -   `build_prayers.py`: Builds `assets/prayers.json` from `scriptures/prayers/`.
    -   `build_learning_path.py`: Builds `assets/learning_path.json`.
    -   `kuyil/` (experiment) rebuilds the voice model and its test data; it needs a clone of Kuyil and its weights ([`listen.md`](listen.md)).
    -   Their tests: `python -m pytest scripts`.
-   `web_app/`: Static fallback website for shared song links — see [`docs/web-app.md`](web-app.md). Separate from the app build; requires only Python (stdlib, no `pip install`), not Flutter.

## Troubleshooting

-   **Database Issues**: If you modify the schema or face issues, try uninstalling the app from the emulator/device to trigger a fresh database copy from assets.
-   **Localization**: After editing ARB files, run `flutter gen-l10n` to update `app_localizations.dart`.
