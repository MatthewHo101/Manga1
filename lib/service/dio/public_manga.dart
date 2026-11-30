import 'package:manhuagui_flutter/traditional_chinese.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;
import 'package:manhuagui_flutter/model/author.dart';
import 'package:manhuagui_flutter/model/category.dart';
import 'package:manhuagui_flutter/model/chapter.dart';
import 'package:manhuagui_flutter/model/manga.dart';

/// Reads metadata and the chapter links displayed on a public series page.
Manga parsePublicManga(String source, int mid, {Manga? api}) {
  final doc = html.parse(source);
  final url = Uri.https('www.manhuagui.com', '/comic/$mid/');
  final title = doc.querySelector('.book-title h1')?.text.trim() ?? '';
  if (title.isEmpty) throw const FormatException('漫畫頁面缺少標題');
  final fields = <String, List<Element>>{};
  for (final label in doc.querySelectorAll('.detail-list strong')) {
    fields[label.text.replaceAll('：', '').trim()] = label.parent?.querySelectorAll('a') ?? [];
  }
  String firstValue(String key) => (fields[key]?.isNotEmpty ?? false) ? fields[key]!.first.text.trim() : '';
  final groups = <MangaChapterGroup>[];
  final seen = <int>{};
  final chapterPath = RegExp('^/comic/$mid/([0-9]+)\\.html\$');
  var group = '章節';
  for (final node in doc.querySelectorAll('.chapter h4, .chapter .chapter-list')) {
    if (node.localName == 'h4') {
      group = traditional(node.text.trim());
      continue;
    }
    final oldestFirst = <TinyMangaChapter>[];
    // The site lays out batches oldest first, with links newest first in each batch.
    for (final batch in node.querySelectorAll('ul')) {
      for (final link in batch.querySelectorAll('a[href]').reversed) {
        final href = url.resolve(link.attributes['href']!);
        final match = chapterPath.firstMatch(href.path);
        if (href.scheme != 'https' || href.host != url.host || match == null) continue;
        final id = int.parse(match.group(1)!);
        final name = link.attributes['title']?.trim() ?? '';
        if (name.isEmpty || !seen.add(id)) continue;
        final count = RegExp(r'\d+').firstMatch(link.querySelector('i')?.text ?? '');
        oldestFirst.add(TinyMangaChapter(
          cid: id, mid: mid, title: traditional(name), url: href.toString(), group: group,
          number: oldestFirst.length + 1, pageCount: int.tryParse(count?.group(0) ?? '') ?? 0,
          isNew: link.querySelector('.new') != null,
        ));
      }
    }
    if (oldestFirst.isNotEmpty) {
      groups.add(MangaChapterGroup(title: group, chapters: oldestFirst.reversed.toList()));
    }
  }
  if (groups.isEmpty) throw const FormatException('此漫畫頁面未提供公開章節');
  final authors = <TinyAuthor>[];
  for (final a in fields['漫画作者'] ?? <Element>[]) {
    final href = url.resolve(a.attributes['href'] ?? '');
    final match = RegExp(r'^/author/(\d+)/?$').firstMatch(href.path);
    final id = int.tryParse(match?.group(1) ?? '');
    if (id != null) authors.add(TinyAuthor(aid: id, name: a.text.trim(), url: href.toString()));
  }
  final genres = <Category>[];
  for (final a in fields['漫画剧情'] ?? <Element>[]) {
    final href = url.resolve(a.attributes['href'] ?? '');
    final parts = href.pathSegments.where((s) => s.isNotEmpty).toList();
    if (parts.length == 2) genres.add(Category(name: parts.last, title: traditional(a.text.trim()), url: href.toString(), cover: ''));
  }
  final cover = doc.querySelector('.book-cover img')?.attributes['src'];
  final status = doc.querySelector('.detail-list .status')?.text ?? '';
  return Manga(
    mid: mid, title: traditional(title), cover: cover == null ? '' : url.resolve(cover).toString(), url: url.toString(),
    publishYear: firstValue('出品年代'), mangaZone: traditional(firstValue('漫画地区')), authors: authors, genres: genres,
    aliases: fields['漫画别名']?.map((a) => traditional(a.text.trim())).toList() ?? [],
    finished: status.contains('已完结'), newestChapter: traditional(doc.querySelector('.status a.blue')?.text ?? ''),
    newestDate: RegExp(r'\d{4}-\d{2}-\d{2}').firstMatch(status)?.group(0) ?? '',
    briefIntroduction: traditional(doc.querySelector('#intro-cut')?.text.trim() ?? ''),
    introduction: traditional(doc.querySelector('#intro-all')?.text.trim() ?? doc.querySelector('#intro-cut')?.text.trim() ?? ''),
    mangaRank: doc.querySelector('.book-detail .rank')?.text.trim() ?? '',
    averageScore: api?.averageScore ?? 0, scoreCount: api?.scoreCount ?? 0,
    perScores: api?.perScores ?? const [], banned: api?.banned ?? false,
    copyright: api?.copyright ?? true, chapterGroups: groups,
  );
}
