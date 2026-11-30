import 'package:flutter/services.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';

final _dictionary = <String, String>{};
final _maxLengths = <int, int>{};

Future<void> loadChineseDictionary() async {
  if (_dictionary.isNotEmpty) return;
  final data = await rootBundle.loadString('lib/assets/chinese/dictionary.txt');
  for (final line in data.split('\n')) {
    final tab = line.indexOf('\t');
    if (tab <= 0) continue;
    final word = line.substring(0, tab);
    _dictionary[word] = line.substring(tab + 1).trimRight();
    final first = word.codeUnitAt(0);
    if (word.length > (_maxLengths[first] ?? 0)) _maxLengths[first] = word.length;
  }
}

String traditional(String source) {
  final out = StringBuffer();
  for (int i = 0; i < source.length;) {
    var n = _maxLengths[source.codeUnitAt(i)] ?? 0;
    if (n > source.length - i) n = source.length - i;
    String? replacement;
    while (n > 0) {
      replacement = _dictionary[source.substring(i, i + n)];
      if (replacement != null) break;
      n--;
    }
    if (replacement == null) {
      out.writeCharCode(source.codeUnitAt(i++));
    } else {
      out.write(replacement);
      i += n;
    }
  }
  return out.toString();
}

// Only convert display fields. URLs, page filenames, and API keys are opaque.
Map<String, dynamic> localizeFields(Map<String, dynamic> json) {
  const textKeys = {'title', 'group', 'alias', 'brief_introduction', 'introduction',
    'content', 'newest_chapter', 'manga_title', 'highest_manga_title', 'newest_manga_title',
    'manga_zone', 'zone', 'newest_date', 'newest_duration', 'last_duration', 'last_chapter',
    'comment_time', 'change_logs', 'updated_at', 'publish_year'};
  return json.map((key, value) {
    if (textKeys.contains(key) && value is String) return MapEntry(key, traditional(value));
    if (key == 'aliases' && value is List) return MapEntry(key, value.map((e) => e is String ? traditional(e) : e).toList());
    return MapEntry(key, value);
  });
}

extension TraditionalPlaceholder on PlaceholderSetting {
  PlaceholderSetting copyWithTraditionalChinese({
    String loadingText = '載入中…', String nothingText = '沒有內容',
    String nothingRetryText = '重試', String unknownErrorText = '未知錯誤', String errorRetryText = '重試',
  }) => copyWith(loadingText: loadingText, nothingText: nothingText, nothingRetryText: nothingRetryText,
      unknownErrorText: unknownErrorText, errorRetryText: errorRetryText);
}
