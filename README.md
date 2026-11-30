# Manga

[下載繁體中文版 Android 安裝檔（1.3.3）](https://github.com/MatthewHo101/Manga1/raw/refs/heads/main/downloads/Manga-1.3.3.apk)

An account-free Android manga reader based on AoiHosizora's Manhuagui Flutter client. The bookshelf, favorites, reading history, and downloaded chapters are stored on the device. Search, rankings, and chapter images use the upstream public API. If it returns incomplete series details, the reader loads the chapter links displayed on the public Manhuagui series page.

The app installs alongside the upstream reader under the package name `com.matthewho101.manga`. Each installation has its own library.

### Build and test

Use Flutter 2.10.5 (Dart 2.16.2), JDK 17, and Android SDK Platform 34. Run the following commands from the repository root with Bash, Git, curl, and GNU sed available. On Windows, use Git Bash for the dependency script.

```bash
bash process_deps.sh
flutter pub get
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Local builds use the Android debug key unless you supply release signing properties in `android/key.properties`. Keep the same signing key for future updates.

To exercise a live public series, its chapter index, and the first image, run `flutter test --dart-define=LIVE_READER_TEST=true`.

The original [Flutter client](https://github.com/Aoi-hosizora/manhuagui_flutter) and its [backend](https://github.com/Aoi-hosizora/manhuagui_api) are by AoiHosizora.

### Tips

+ Manhuagui is a free and open-source software, and is released under the **MIT License**, but commercial use is **FORBIDDEN**.
+ Copyright (c) 2020-2023 AoiHosizora (青いほしぞら). Visit [LICENSE](./LICENSE) for details.
+ Note: Some UI in this application is referenced from [动漫之家](http://www.idmzj.com/) and [ガンマ!](https://ganma.jp/) android client.
+ Some disclaimers and statements in Simplified Chinese:
    1. 本应用仅供学习使用，客户端和服务端代码完全开源，仅供非商业用途。
    2. 本应用与漫画柜内容提供方无任何关系，若有问题，请发邮件或 Issue 联系。

### Upstream screenshots

| ![screenshot1](./assets/screenshot1.jpg)   | ![screenshot2](./assets/screenshot2.jpg)   | ![screenshot3](./assets/screenshot3.jpg)   | ![screenshot4](./assets/screenshot4.jpg)   | ![screenshot5](./assets/screenshot5.jpg)   | ![screenshot6](./assets/screenshot6.jpg)   | ![screenshot7](./assets/screenshot7.jpg)   |
|--------------------------------------------|--------------------------------------------|--------------------------------------------|--------------------------------------------|--------------------------------------------|--------------------------------------------|--------------------------------------------|
| ![screenshot8](./assets/screenshot8.jpg)   | ![screenshot9](./assets/screenshot9.jpg)   | ![screenshot10](./assets/screenshot10.jpg) | ![screenshot11](./assets/screenshot11.jpg) | ![screenshot12](./assets/screenshot12.jpg) | ![screenshot13](./assets/screenshot13.jpg) | ![screenshot14](./assets/screenshot14.jpg) |
| ![screenshot15](./assets/screenshot15.jpg) | ![screenshot16](./assets/screenshot16.jpg) | ![screenshot17](./assets/screenshot17.jpg) | ![screenshot18](./assets/screenshot18.jpg) | ![screenshot19](./assets/screenshot19.jpg) | ![screenshot20](./assets/screenshot20.jpg) | ![screenshot21](./assets/screenshot21.jpg) |
