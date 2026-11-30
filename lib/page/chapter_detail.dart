import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/model/chapter.dart';
import 'package:manhuagui_flutter/page/view/detail_table.dart';

/// 漫画章节详情页，展示所给 [TinyMangaChapter] 信息
class ChapterDetailPage extends StatefulWidget {
  const ChapterDetailPage({
    Key? key,
    required this.data,
    required this.chapterCover,
    required this.groupLength,
    required this.mangaTitle,
    required this.mangaCover,
    required this.mangaUrl,
    required this.isTocLoaded,
  }) : super(key: key);

  final TinyMangaChapter data;
  final String? chapterCover;
  final int? groupLength;
  final String mangaTitle;
  final String mangaCover;
  final String mangaUrl;
  final bool isTocLoaded;

  @override
  _ChapterDetailPageState createState() => _ChapterDetailPageState();
}

class _ChapterDetailPageState extends State<ChapterDetailPage> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('漫畫章節詳情'),
        leading: AppBarActionButton.leading(context: context),
      ),
      body: ExtendedScrollbar(
        controller: _controller,
        interactive: true,
        mainAxisMargin: 2,
        crossAxisMargin: 2,
        child: ListView(
          controller: _controller,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            DetailTableView(
              rows: [
                DetailRow('cid', widget.data.cid.toString()),
                DetailRow('章節標題', '《${widget.data.title}》', textForCopy: widget.data.title),
                DetailRow('章節封面', widget.chapterCover == null ? '未知' : widget.chapterCover!, canCopy: widget.chapterCover != null),
                DetailRow('章節網頁連結', widget.data.url),
                DetailRow('章節頁數', widget.data.pageCount.toString()),
                DetailRow('(mid)', widget.data.mid.toString()),
                DetailRow('(漫畫標題)', '《${widget.mangaTitle}》', textForCopy: widget.mangaTitle),
                DetailRow('(漫畫封面)', widget.mangaCover),
                DetailRow('(漫畫網頁連結)', widget.mangaUrl),
                if (widget.isTocLoaded) ...[
                  DetailRow('最近上傳', widget.data.isNew ? '是' : '否', canCopy: false),
                  DetailRow('章節所屬分組', widget.data.group.isEmpty ? '未知' : widget.data.group, canCopy: widget.data.group.isNotEmpty),
                  DetailRow('分組內順序', '正序 ${widget.data.number <= 0 ? '未知' : widget.data.number} (總數 ${widget.groupLength ?? '未知'})'),
                ],
                if (!widget.isTocLoaded) ...[
                  DetailRow('最近上傳', '未知', canCopy: false),
                  DetailRow('章節所屬分組', '未知', canCopy: false),
                  DetailRow('分組內順序', '未知', canCopy: false),
                ],
              ],
              tableWidth: MediaQuery.of(context).size.width - MediaQuery.of(context).padding.horizontal - 40,
            ),
          ],
        ),
      ),
      floatingActionButton: ScrollAnimatedFab(
        scrollController: _controller,
        condition: ScrollAnimatedCondition.direction,
        fab: FloatingActionButton(
          child: Icon(Icons.vertical_align_top),
          heroTag: null,
          onPressed: () => _controller.scrollToTop(),
        ),
      ),
    );
  }
}
