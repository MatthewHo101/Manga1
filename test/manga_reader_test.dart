import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manhuagui_flutter/service/prefs/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:manhuagui_flutter/service/dio/public_manga.dart';
import 'package:manhuagui_flutter/service/dio/retrofit.dart';

const seriesPage = '''
<div class="book-title"><h1>Test series</h1></div>
<div class="chapter"><h4>单话</h4><div class="chapter-list">
<ul><li><a href="/comic/42/12.html" title="Second"><i>12p</i></a></li>
<li><a href="/comic/42/11.html" title="First"><i>7p</i></a></li></ul>
<ul><li><a href="/comic/42/14.html" title="Fourth"></a></li>
<li><a href="/comic/42/13.html" title="Third"></a></li>
<li><a href="/comic/99/99.html" title="Other series"></a></li></ul>
</div><h4>番外篇</h4><div class="chapter-list"><ul>
<li><a href="/comic/42/51.html" title="Extra"></a></li>
</ul></div></div>
''';

void main() {
  test('public chapter batches keep their reading order and series identity', () {
    final manga = parsePublicManga(seriesPage, 42);
    expect(manga.title, 'Test series');
    expect(manga.chapterGroups.map((g) => g.title), ['单话', '番外篇']);
    final main = manga.chapterGroups.first.chapters;
    expect(main.map((c) => c.cid), [14, 13, 12, 11]);
    expect(main.map((c) => c.number), [4, 3, 2, 1]);
    expect(main.last.pageCount, 7);
    expect(main.last.url, 'https://www.manhuagui.com/comic/42/11.html');
  });

  test('an empty or unrelated page reports missing public chapters', () {
    expect(() => parsePublicManga('<html></html>', 42), throwsFormatException);
    expect(() => parsePublicManga(seriesPage, 100), throwsFormatException);
  });

  test('an empty successful API result loads the public chapter index', () async {
    final api = parsePublicManga(seriesPage, 42).toJson()
      ..addAll({'title': '', 'chapter_groups': [], 'average_score': 8.5});
    final requests = <Uri>[];
    final dio = Dio()..interceptors.add(InterceptorsWrapper(onRequest: (r, h) {
      requests.add(r.uri);
      expect(r.headers.containsKey('Authorization'), isFalse);
      final data = r.uri.host == 'www.manhuagui.com'
          ? seriesPage
          : {'code': 200, 'message': 'success', 'data': api};
      h.resolve(Response(requestOptions: r, statusCode: 200, data: data));
    }));
    final result = await RestClient(dio).getManga(mid: 42);
    expect(requests.map((u) => u.path), ['/v1/manga/42', '/comic/42/']);
    expect(result.data.averageScore, 8.5);
    expect(result.data.chapterGroups.first.chapters.last.cid, 11);
  });

  test('upgrading removes old credentials and preserves device preferences', () async {
    for (final version in [null, 3]) {
      SharedPreferences.setMockInitialValues({
        if (version != null) 'VERSION': version,
        'AuthPrefs_token': 'test', 'USERNAME_PASSWORD_PAIRS': ['test'],
        'readerSetting': 7,
      });
      final prefs = await SharedPreferences.getInstance();
      await PrefsManager.instance.upgradePrefs(prefs);
      expect(prefs.containsKey('AuthPrefs_token'), isFalse);
      expect(prefs.containsKey('USERNAME_PASSWORD_PAIRS'), isFalse);
      expect(prefs.getInt('readerSetting'), 7);
    }
  });

  test('a public series opens a chapter and fetches its first image', () async {
    final dio = Dio(BaseOptions(connectTimeout: 15000, receiveTimeout: 20000));
    try {
      final client = RestClient(dio);
      final series = (await client.getManga(mid: 7580)).data;
      final first = series.chapterGroups.first.chapters.last;
      final chapter = (await client.getMangaChapter(mid: series.mid, cid: first.cid)).data;
      expect(chapter.pageCount, greaterThan(0));
      expect(chapter.pages.length, chapter.pageCount);
      final image = await dio.get<List<int>>(chapter.pages.first,
          options: Options(responseType: ResponseType.bytes, headers: {'Referer': 'https://www.manhuagui.com/'}));
      expect(image.headers.value('content-type'), startsWith('image/'));
      expect(image.data!.length, greaterThan(0));
    } finally {
      dio.close();
    }
  }, skip: !const bool.fromEnvironment('LIVE_READER_TEST'), timeout: const Timeout(Duration(minutes: 2)));
}
