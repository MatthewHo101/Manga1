import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/model/author.dart';
import 'package:manhuagui_flutter/page/view/detail_table.dart';

/// 作者详情页，展示所给 [Author] 信息
class AuthorDetailPage extends StatefulWidget {
  const AuthorDetailPage({
    Key? key,
    required this.data,
  }) : super(key: key);

  final Author data;

  @override
  _AuthorDetailPageState createState() => _AuthorDetailPageState();
}

class _AuthorDetailPageState extends State<AuthorDetailPage> {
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
        title: Text('作者詳情'),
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
                DetailRow('aid', widget.data.aid.toString()),
                DetailRow('作者名', widget.data.name),
                DetailRow('作者別名', widget.data.alias.trim().isNotEmpty ? widget.data.alias.trim() : '暫無'),
                DetailRow('所屬地區', widget.data.zone),
                DetailRow('網頁連結', widget.data.url),
                DetailRow('人氣指數', widget.data.popularity.toString()),
                DetailRow('收錄漫畫數', widget.data.mangaCount.toString()),
                DetailRow('收錄更新時間', widget.data.formattedNewestDate),
                DetailRow('最新收錄漫畫', '《${widget.data.newestMangaTitle}》mid: ${widget.data.newestMangaId}'),
                DetailRow('評分最高漫畫', '《${widget.data.highestMangaTitle}》mid: ${widget.data.highestMangaId}'),
                DetailRow('最高評分', widget.data.highestScore.toString()),
                DetailRow('平均評分', widget.data.averageScore.toString()),
                DetailRow('作者介紹', widget.data.introduction.trim().isNotEmpty ? widget.data.introduction.trim() : '暫無'),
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
