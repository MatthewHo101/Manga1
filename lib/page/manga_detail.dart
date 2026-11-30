import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/model/manga.dart';
import 'package:manhuagui_flutter/page/view/detail_table.dart';

/// 漫画详情页，展示所给 [Manga] 信息
class MangaDetailPage extends StatefulWidget {
  const MangaDetailPage({
    Key? key,
    required this.data,
  }) : super(key: key);

  final Manga data;

  @override
  _MangaDetailPageState createState() => _MangaDetailPageState();
}

class _MangaDetailPageState extends State<MangaDetailPage> {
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
        title: Text('漫畫詳情'),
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
                DetailRow('mid', widget.data.mid.toString()),
                DetailRow('標題', '《${widget.data.title}》', textForCopy: widget.data.title),
                DetailRow(
                  '標題別名',
                  widget.data.aliases.isEmpty ? '暫無' : widget.data.aliases.map((a) => '《$a》').join('\n'),
                  textForCopy: widget.data.aliases.join('\n'),
                  canCopy: widget.data.aliases.isNotEmpty,
                ),
                DetailRow('封面連結', widget.data.cover),
                DetailRow('網頁連結', widget.data.url),
                DetailRow('狀態', widget.data.finished ? '已完結' : '連載中'),
                DetailRow('出版年份', widget.data.publishYear),
                DetailRow('漫畫地區', widget.data.mangaZone),
                DetailRow('漫畫類別', widget.data.genres.map((g) => g.title).join(', ')),
                DetailRow('漫畫作者', widget.data.authors.map((a) => a.name).join(', ')),
                DetailRow('最新章節', widget.data.newestChapter),
                DetailRow('更新時間', widget.data.formattedNewestDate),
                DetailRow('總章節數', widget.data.chapterGroups.expand((g) => g.chapters).length.toString()),
                DetailRow('章節分組數', widget.data.chapterGroups.length.toString()),
                for (var group in widget.data.chapterGroups) //
                  DetailRow('【${group.title}】章節數', group.chapters.length.toString()),
                DetailRow('包含色情暴力', widget.data.banned ? '是' : '否', canCopy: false),
                DetailRow('擁有版權', widget.data.copyright ? '是' : '否', canCopy: false),
                DetailRow('漫畫排名', widget.data.mangaRank),
                DetailRow('平均得分', widget.data.averageScore.toStringAsFixed(1)),
                DetailRow('評分人數', widget.data.scoreCount.toString()),
                for (var num in [5, 4, 3, 2, 1]) //
                  DetailRow('評 $num 星比例', widget.data.perScores[num]),
                DetailRow('簡要介紹', widget.data.briefIntroduction),
                DetailRow('詳細介紹', widget.data.introduction),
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
