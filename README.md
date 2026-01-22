# MediaGrab

**MediaGrab** is a high-performance, minimalist YouTube video downloader built with Flutter. It is designed for speed and simplicity, allowing users to fetch, preview, and download content in just two clicks. The application features a modern Material 3 interface and robust background downloading capabilities.

## 📱 Screenshots

| **Home Screen** | **Media Preview** | **Downloads Library** | **Background Progress** |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/Screenshot_1769117047.png" width="220" /> | <img src="screenshots/Screenshot_1769117051.png" width="220" /> | <img src="screenshots/Screenshot_1769117060.png" width="220" /> | <img src="screenshots/Screenshot_1769117066.png" width="220" /> |

---

## 🚀 Key Features

*   **Instant Extraction:** robustly parses YouTube links to extract video metadata and available quality streams using `youtube_explode_dart`.
*   **Background Downloading:** Utilizes a native background isolate via `flutter_downloader` to ensure reliable downloads even when the app is minimized.
*   **Real-time Notifications:** Native Android notifications show download progress, success, or failure status.
*   **Gallery Integration:** Automatically saves downloaded media to the device's public gallery for easy access.
*   **Modern UI/UX:** Built with **Material 3**, featuring a clean Teal theme, dark mode support, and smooth animations.
*   **Smart Clipboard:** One-tap paste functionality to instantly grab links from the clipboard.

## 🏗️ Architecture & State Management

This project follows a **Feature-First Architecture** combined with the **BLoC (Business Logic Component)** pattern to ensure scalability, testability, and separation of concerns.

### Directory Structure
```
lib/
├── core/                # Global utilities (Validators, Logger, Permissions)
├── features/
│   └── downloader/      # Self-contained feature module
│       ├── bloc/        # State Management (Events & States)
│       ├── models/      # Data models (MediaInfo)
│       ├── services/    # Data sources (API, File System)
│       ├── ui/          # Screens and Widgets
│       └── widgets/     # Reusable feature components
└── main.dart            # App entry point and DI setup
```

### State Management (BLoC)
The app uses `flutter_bloc` to manage state predictably:
*   **Events:** `FetchMediaEvent`, `StartDownloadEvent`, `LoadDownloadsEvent`.
*   **States:** `DownloaderInitial`, `DownloaderLoading`, `MediaLoaded`, `DownloadsListLoaded`, `DownloaderError`.

This decoupling allows the UI to remain purely reactive, listening for state changes triggered by the underlying business logic.

## 🛠️ Tech Stack

*   **Framework:** Flutter & Dart
*   **State Management:** [flutter_bloc](https://pub.dev/packages/flutter_bloc)
*   **YouTube Extraction:** [youtube_explode_dart](https://pub.dev/packages/youtube_explode_dart)
*   **Downloading:** [flutter_downloader](https://pub.dev/packages/flutter_downloader) (Native WorkManager/Isolate)
*   **Storage:** [image_gallery_saver_plus](https://pub.dev/packages/image_gallery_saver_plus), [path_provider](https://pub.dev/packages/path_provider)
*   **Video Playback:** [video_player](https://pub.dev/packages/video_player)
*   **Permissions:** [permission_handler](https://pub.dev/packages/permission_handler)

## ⚙️ Setup & Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/yourusername/media_grab.git
    cd media_grab
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the app:**
    ```bash
    flutter run
    ```

### Android Requirements
*   Minimum SDK: 21
*   Permissions (handled automatically): Internet, Storage (Read/Write/Manage for legacy), Notification.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.