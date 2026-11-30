import 'package:flutter_test/flutter_test.dart';
import 'package:manhuagui_flutter/model/chapter.dart';
import 'package:manhuagui_flutter/service/dio/public_manga.dart';
import 'package:manhuagui_flutter/traditional_chinese.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadChineseDictionary);

  test('catalog text changes script and image URLs stay exact', () {
    final fields = localizeFields({'title': '连载漫画', 'cover': 'https://example.org/连载.jpg'});
    expect(fields['title'], '連載漫畫');
    expect(fields['cover'], 'https://example.org/连载.jpg');
  });

  test('public pages still parse original labels and expose Traditional chapters', () {
    const page = '<div class="book-title"><h1>连载漫画</h1></div>'
        '<ul class="detail-list"><li><span><strong>漫画地区：</strong><a>台湾</a></span></li></ul>'
        '<div class="chapter"><h4>单话</h4><div class="chapter-list"><ul>'
        '<li><a href="/comic/42/1.html" title="第一话">第一话</a></li></ul></div></div>';
    final manga = parsePublicManga(page, 42);
    expect(manga.title, '連載漫畫');
    expect(manga.mangaZone, contains('灣'));
    expect(manga.chapterGroups.regularGroup!.chapters.single.title, '第一話');
  });
}
