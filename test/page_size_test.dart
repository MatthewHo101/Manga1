import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manhuagui_flutter/app_setting.dart';
import 'package:manhuagui_flutter/page/view/extended_gallery.dart';
import 'package:manhuagui_flutter/page/view/manga_gallery.dart';
import 'package:manhuagui_flutter/service/prefs/app_setting.dart';
import 'package:manhuagui_flutter/service/prefs/prefs_manager.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('existing installs start on auto and a saved size survives settings reload', () async {
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.instance.reloadPrefs();
    await AppSettingPrefs.loadAllSettings(alsoFireEvent: false);
    expect(AppSetting.instance.view.pageSizePercent, 0);
    AppSetting.instance.update(view: AppSetting.instance.view.copyWith(pageSizePercent: 85), alsoFireEvent: false);
    await AppSettingPrefs.saveViewSetting();
    AppSetting.instance.update(view: ViewSetting.defaultSetting, alsoFireEvent: false);
    await PrefsManager.instance.reloadPrefs();
    await AppSettingPrefs.loadAllSettings(alsoFireEvent: false);
    expect(AppSetting.instance.view.pageSizePercent, 85);
  });

  for (final vertical in [false, true]) {
    testWidgets('uses the available page area with vertical scrolling $vertical', (tester) async {
      final waiting = Completer<File?>();
      await tester.pumpWidget(MaterialApp(home: Center(child: SizedBox(
        width: 440, height: 500,
        child: MangaGalleryView(
          pageSizePercent: 85, imageCount: 1, imageUrlFutures: [Future.value(null)],
          imageFileFutures: [waiting.future], networkTimeout: null, preloadPagesCount: 0,
          verticalScroll: vertical, horizontalReverseScroll: false, horizontalViewportFraction: 1,
          verticalViewportPageSpace: 0, slideWidthRatio: 0.25, slideHeightRatio: 0.25,
          onPageChanged: (_, __, ___) {}, fileAndUrlNotFoundMessage: '',
          onLongPressed: (_) {}, onCenterAreaTapped: (_) {},
          firstPageBuilder: (_) => const SizedBox(height: 100), lastPageBuilder: (_) => const SizedBox(height: 100),
        ),
      ))));
      final context = tester.element(find.byType(MangaGalleryView));
      final options = vertical
          ? tester.widget<VerticalGalleryView>(find.byType(VerticalGalleryView)).imagePageBuilder(context, 0)
          : tester.widget<HorizontalGalleryView>(find.byType(HorizontalGalleryView)).imagePageBuilder(context, 0);
      expect(options.customSize, const Size(440, 500));
      expect((options.initialScale as PhotoViewComputedScale).multiplier, 0.85);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    });
  }
}
