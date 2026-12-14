# Smart Note

Smart Note is an offline-first Flutter app for creating and managing rich-text notes. It supports English and Myanmar, and can synchronize notes across devices signed in to the same Google account.

## Features

- **Note management** – Create, edit, and delete notes; select and delete multiple notes.
- **Rich-text editing** – Format text with Flutter Quill, use undo and redo, search within a document, and switch between edit and read-only modes.
- **Local storage** – Notes are stored on-device with Hive CE and remain available offline.
- **Account sign-in** – Sign in with Google using Firebase Authentication where supported.
- **Cloud sync** – Authenticated notes are synchronized through Firebase Realtime Database. Changes are observed in real time, and pending operations are retried when connectivity returns.
- **Sync and network status** – In-app banners report synchronization and connectivity changes.
- **Appearance and language settings** – Choose system, light, or dark theme, and switch between English and Myanmar.
- **App information** – View the installed app version and build number in Settings.
- **Myanmar typography** – Noto Sans Myanmar fonts are included in multiple weights.

Synchronization merges notes using their update timestamps and uses deletion markers to propagate deletes. It is not a collaborative, character-by-character editing system.

## Technology

| Technology | Purpose |
| --- | --- |
| Flutter and Dart | Cross-platform application |
| Riverpod and Flutter Hooks | State management and widget lifecycle |
| go_router | Navigation |
| Hive CE | Local notes, settings, account, and pending sync-operation storage |
| Flutter Quill | Rich-text editing |
| Firebase Authentication and Google Sign-In | Account authentication |
| Firebase Realtime Database | Per-account remote note storage and change watching |
| connectivity_plus | Network connectivity status |
| easy_localization | English and Myanmar localization |
| package_info_plus | Installed app version and build information |

## Project structure

The code is organized by app-wide concerns and product features. Feature folders use the layers that currently exist for that feature; not every feature has every layer.

```text
lib/
├── app/
│   ├── localization/       # Supported locales and localization setup
│   ├── providers/          # App-wide settings and locale providers
│   ├── router/             # Routes and route names
│   ├── theme/              # Colors, typography, and themes
│   └── app.dart
├── core/
│   ├── auth/               # Authentication state and user model
│   ├── constants/
│   ├── enums/
│   ├── extensions/
│   ├── firebase/           # Firebase initialization and service adapters
│   ├── network/            # Connectivity monitoring
│   ├── presentation/       # Shared buttons, dialogs, sheets, and widgets
│   ├── services/
│   ├── storage/            # Hive initialization and boxes
│   ├── synchronization/    # Sync queue, remote merge, and sync status
│   └── utils/
├── features/
│   ├── editor/
│   │   └── presentation/
│   ├── notes/
│   │   ├── application/    # Note operations and content helpers
│   │   ├── domain/         # Note model and repository contract
│   │   ├── infrastructure/ # Repository implementation and use cases
│   │   └── presentation/   # Notes list, cards, and empty states
│   └── settings/
│       └── presentation/   # Account, appearance, language, and app info
├── app_process.dart
├── bootstrap.dart
├── firebase_options.dart
├── hive_registrar.g.dart
├── main.dart
└── overlay_layer.dart      # Network and sync status banners
```

## Getting started

### Requirements

- Flutter SDK with Dart **3.12.2 or newer**, as specified in `pubspec.yaml`
- A configured Firebase project for Google sign-in and cloud synchronization

### Run locally

```bash
git clone https://github.com/yaachay/smart_note.git
cd smart_note
flutter pub get
flutter run
```

For Firebase features, configure the app for your Firebase project, enable Google as an Authentication provider, and set up Realtime Database with access rules that restrict each signed-in user to their own `users/{uid}` data. The app includes generated Firebase options in `lib/firebase_options.dart`; replace or regenerate them when using a different Firebase project.

## Localization and fonts

Translations are in `assets/translations/en-US.json` and `assets/translations/my-MM.json`. The app uses the Noto Sans Myanmar family from `assets/fonts/` for Myanmar text.

## Code generation

When changing models or generated code inputs, regenerate files with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Future work

- Image attachments
- More advanced conflict resolution for simultaneous edits
- Broader automated test coverage and performance tuning

## Author

**Yaa Chay**

## License

This project is currently public and is not intended for public package distribution.
