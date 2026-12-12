# Smart Note

A modern, offline-first note-taking application built with **Flutter**. Create, organize, and manage your notes with rich-text editing, Myanmar language support, and cloud synchronization.

## ✨ Features

- **Note Management** – Create, view, edit, and delete notes.
- **Rich Text Editor** – Format notes with Flutter Quill.
- **Offline-First** – Store and access notes locally without an internet connection.
- **Myanmar Language Support** – Optimized typography using Noto Sans Myanmar.
- **Google Authentication** – Sign in securely using your Google account.
- **Cloud Synchronization** – Synchronize notes across devices using Firebase Realtime Database.
- **Image Support** – Attach and store images using Firebase Storage.
- **Automatic Synchronization** – Sync local changes when connectivity is available.

<!-- > **Note:** Features are planned as part of the project roadmap and may not all be implemented yet. -->

## 🛠️ Tech Stack

| Technology                 | Purpose                            |
| -------------------------- | ---------------------------------- |
| Flutter & Dart             | Cross-platform development         |
| Riverpod                   | State management                   |
| Flutter Hooks              | Widget lifecycle and state helpers |
| go_router                  | Navigation and routing             |
| Hive CE                    | Local database                     |
| Flutter Quill              | Rich-text editor                   |
| Firebase Authentication    | User authentication                |
| Firebase Realtime Database | Cloud note storage                 |
| Firebase Storage           | Image storage                      |
| Noto Sans Myanmar          | Myanmar typography                 |

## 💻 Development Environment

| Tool                       | Version       |
| -------------------------- | ------------- |
| Flutter SDK                | 3.44.5        |
| Dart SDK                   | 3.12.2        |
| Android Studio             | Latest Stable |
| Android SDK Platform       | Android 37    |
| Android SDK Build-Tools    | 36.0.0        |
| Android NDK                | 28.2.13676358 |
| Android Command-line Tools | 22.0          |
| Java (JDK)                 | 25.0.5.0.3    |
| Visual Studio Code         | Latest Stable |
| Git                        | Latest Stable |

## 📁 Project Architecture

Smart Note follows a **Feature-First Clean Architecture** approach.

```text
lib/
├── app/
│   ├── app.dart
│   ├── localization/
│   ├── providers/
│   ├── router/
│   └── theme/
│
├── core/
│   ├── constants/
│   ├── enums/
│   ├── extensions/
│   ├── firebase/
│   ├── network/
│   ├── services/
│   ├── storage/
│   ├── synchronization/
│   ├── utils/
│   ├── widgets/
│   └── core.dart
│
├── features/
│   ├── editor/
│   │   ├── application/
│   │   ├── domain/
│   │   ├── infrastructure/
│   │   └── presentation/
│   │
│   ├── notes/
│   │   ├── application/
│   │   ├── domain/
│   │   ├── infrastructure/
│   │   └── presentation/
│   │
│   ├── settings/
│   │   ├── application/
│   │   ├── domain/
│   │   ├── infrastructure/
│   │   └── presentation/
│
├── app_process.dart
├── bootstrap.dart
├── main.dart
└── overlay_layer.dart
```

## 🚀 Getting Started

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/yaachay/smart_note.git
```

**2. Navigate to the project directory**

```bash
cd smart_note
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

## 🔤 Font & Language Support

Smart Note uses **Noto Sans Myanmar** as its primary font family.

Supported font weights:

- Thin (100)
- ExtraLight (200)
- Light (300)
- Regular (400)
- Medium (500)
- SemiBold (600)
- Bold (700)
- ExtraBold (800)

The application is designed to support both English and Myanmar Unicode text.

## ⚙️ Code Generation

Smart Note uses code generation for supported packages.

**Generate code:**

```bash
dart run build_runner build --delete-conflicting-outputs
```

**Watch for changes:**

```bash
dart run build_runner watch --delete-conflicting-outputs
```

## 🗺️ Development Roadmap

- [ ] Project foundation and architecture
- [ ] App theme and typography
- [ ] Local database configuration
- [ ] Note CRUD operations
- [ ] Rich-text editor integration
- [ ] Image attachment support
- [ ] Google authentication
- [ ] Firebase Realtime Database integration
- [ ] Firebase Storage integration
- [ ] Offline-to-online synchronization
- [ ] Conflict resolution
- [ ] Testing and performance optimization

## 👨‍💻 Author

**Yaa Chay**

## 📄 License

This project is currently public and not intended for public package distribution.