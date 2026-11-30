import 'package:manhuagui_flutter/traditional_chinese.dart';
import 'package:manhuagui_flutter/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manhuagui_flutter/app_setting.dart';
import 'package:manhuagui_flutter/model/entity.dart';
import 'package:manhuagui_flutter/page/dlg/manga_dialog.dart';
import 'package:manhuagui_flutter/page/manga.dart';
import 'package:manhuagui_flutter/page/view/shelf_cache_line.dart';
import 'package:manhuagui_flutter/page/view/list_hint.dart';
import 'package:manhuagui_flutter/service/db/shelf_cache.dart';
import 'package:manhuagui_flutter/service/evb/evb_manager.dart';
import 'package:manhuagui_flutter/service/evb/events.dart';

/// 订阅-书架
class ShelfSubPage extends StatefulWidget {
  const ShelfSubPage({
    Key? key,
    this.action,
    this.isSepPage = false,
  }) : super(key: key);

  final ActionController? action;
  final bool isSepPage;

  @override
  _ShelfSubPageState createState() => _ShelfSubPageState();
}

class _ShelfSubPageState extends State<ShelfSubPage> with AutomaticKeepAliveClientMixin {
  final _pdvKey = GlobalKey<PaginationDataViewState>();
  final _controller = ScrollController();
  final _fabController = AnimatedFabController();
  final _cancelHandlers = <VoidCallback>[];

  @override
  void initState() {
    super.initState();
    widget.action?.addAction(() => _controller.scrollToTop());
    _cancelHandlers.add(EventBusManager.instance.listen<ShelfUpdatedEvent>((ev) => _updateByEvent(ev)));
  }

  @override
  void dispose() {
    widget.action?.removeAction();
    _cancelHandlers.forEach((c) => c.call());
    _controller.dispose();
    _fabController.dispose();
    super.dispose();
  }

  final _data = <ShelfCache>[];
  var _total = 0;

  Future<PagedList<ShelfCache>> _getData({required int page}) async {
    final entries = await ShelfCacheDao.getShelfCaches(username: LOCAL_LIBRARY, page: page);
    if (entries == null) throw StateError('無法讀取本地書架');
    _total = await ShelfCacheDao.getShelfCacheCount(username: LOCAL_LIBRARY) ?? entries.length;
    if (mounted) setState(() {});
    return PagedList(list: entries, next: entries.length < 20 ? 0 : page + 1);
  }

  void _updateByEvent(ShelfUpdatedEvent event) {
    _pdvKey.currentState?.refresh();
  }

  void _showPopupMenu({required ShelfCache manga}) {
    showPopupMenuForMangaList(
      context: context,
      mangaId: manga.mangaId,
      mangaTitle: manga.mangaTitle,
      mangaCover: manga.mangaCover,
      mangaUrl: manga.mangaUrl,
      fromShelfList: true,
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: PaginationDataView<ShelfCache>(
        key: _pdvKey,
        style: !AppSetting.instance.ui.showTwoColumns ? UpdatableDataViewStyle.listView : UpdatableDataViewStyle.gridView,
        data: _data,
        getData: ({indicator}) => _getData(page: indicator),
        scrollController: _controller,
        paginationSetting: PaginationSetting(
          initialIndicator: 1,
          nothingIndicator: 0,
        ),
        setting: UpdatableDataViewSetting(
          padding: EdgeInsets.symmetric(vertical: 0),
          interactiveScrollbar: true,
          scrollbarMainAxisMargin: 2,
          scrollbarCrossAxisMargin: 2,
          placeholderSetting: PlaceholderSetting().copyWithTraditionalChinese(),
          onPlaceholderStateChanged: (_, __) => _fabController.hide(),
          refreshFirst: true /* <<< refresh first */,
          clearWhenRefresh: false,
          clearWhenError: false,
          updateOnlyIfNotEmpty: false,
          onError: (e) {
            if (_data.isNotEmpty) {
              Fluttertoast.showToast(msg: e.toString());
            }
          },
        ),
        separator: Divider(height: 0, thickness: 1),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 0.0,
          mainAxisSpacing: 0.0,
          childAspectRatio: ShelfCacheLineView.getChildAspectRatioForTwoColumns(context),
        ),
        itemBuilder: (c, _, item) => ShelfCacheLineView(
          manga: item,
          onPressed: () => Navigator.of(context).push(CustomPageRoute(context: context, builder: (_) => MangaPage(id: item.mangaId, title: item.mangaTitle, url: item.mangaUrl))),
          onLongPressed: () => _showPopupMenu(manga: item),
        ),
        extra: UpdatableDataViewExtraWidgets(
          outerTopWidgets: [
            ListHintView.textWidget(
              padding: EdgeInsets.fromLTRB(10, 5, 10 - 3, 5), // for popup btn
              leftText: '本地書架',
              rightWidget: Text('共 $_total 部'),
            ),
          ],
        ),
      ),
      floatingActionButton: ScrollAnimatedFab(
        controller: _fabController,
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
