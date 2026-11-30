import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:manhuagui_flutter/service/db/db_manager.dart';
import 'package:manhuagui_flutter/service/native/notification.dart';
import 'package:manhuagui_flutter/service/prefs/app_setting.dart';
import 'package:manhuagui_flutter/service/prefs/prefs_manager.dart';
import 'package:manhuagui_flutter/service/storage/download_notification.dart';

/// 初始页 (flutter_native_splash)
class SplashPage extends StatefulWidget {
  const SplashPage({
    Key? key,
    required this.home,
  }) : super(key: key);

  final Widget home;

  @override
  State<SplashPage> createState() => _SplashPageState();

  static void preserve(WidgetsBinding widgetsBinding) => FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  static void remove() => FlutterNativeSplash.remove();

  static Future<void> prepare() async {
    // 2. upgrade db and prefs
    await DBManager.instance.getDB();
    await PrefsManager.instance.loadPrefs();

    // 3. load all settings
    await AppSettingPrefs.loadAllSettings();
  }

  static void prepareWithContext(BuildContext context) async {
    // 1. register something to notification
    NotificationManager.instance.registerContext(context);
    NotificationManager.instance.registerHandler(DownloadNotificationHandler());

  }

}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance?.addPostFrameCallback((_) {
      // remove native splash page first
      SplashPage.remove();

      // prepare asynchronously
      SplashPage.prepareWithContext(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.home;
  }
}
