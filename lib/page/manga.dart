import 'package:manhuagui_flutter/traditional_chinese.dart';
import 'package:manhuagui_flutter/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manhuagui_flutter/app_setting.dart';
import 'package:manhuagui_flutter/model/chapter.dart';
import 'package:manhuagui_flutter/model/comment.dart';
import 'package:manhuagui_flutter/model/entity.dart';
import 'package:manhuagui_flutter/model/manga.dart';
import 'package:manhuagui_flutter/page/author.dart';
import 'package:manhuagui_flutter/page/comment.dart';
import 'package:manhuagui_flutter/page/dlg/comment_dialog.dart';
import 'package:manhuagui_flutter/page/dlg/manga_dialog.dart';
import 'package:manhuagui_flutter/page/dlg/setting_ui_dialog.dart';
import 'package:manhuagui_flutter/page/download_choose.dart';
import 'package:manhuagui_flutter/page/download_manga.dart';
import 'package:manhuagui_flutter/page/favorite_author.dart';
import 'package:manhuagui_flutter/page/comments.dart';
import 'package:manhuagui_flutter/page/image_viewer.dart';
import 'package:manhuagui_flutter/page/manga_detail.dart';
import 'package:manhuagui_flutter/page/manga_toc.dart';
import 'package:manhuagui_flutter/page/manga_viewer.dart';
import 'package:manhuagui_flutter/page/sep_genre.dart';
import 'package:manhuagui_flutter/page/view/action_row.dart';
import 'package:manhuagui_flutter/page/view/app_drawer.dart';
import 'package:manhuagui_flutter/page/view/full_ripple.dart';
import 'package:manhuagui_flutter/page/view/manga_rating.dart';
import 'package:manhuagui_flutter/page/view/manga_toc.dart';
import 'package:manhuagui_flutter/page/view/comment_line.dart';
import 'package:manhuagui_flutter/page/view/network_image.dart';
import 'package:manhuagui_flutter/service/db/download.dart';
import 'package:manhuagui_flutter/service/db/favorite.dart';
import 'package:manhuagui_flutter/service/db/history.dart';
import 'package:manhuagui_flutter/service/db/shelf_cache.dart';
import 'package:manhuagui_flutter/service/dio/dio_manager.dart';
import 'package:manhuagui_flutter/service/dio/retrofit.dart';
import 'package:manhuagui_flutter/service/dio/wrap_error.dart';
import 'package:manhuagui_flutter/service/evb/evb_manager.dart';
import 'package:manhuagui_flutter/service/evb/events.dart';
import 'package:manhuagui_flutter/service/native/android.dart';
import 'package:manhuagui_flutter/service/native/browser.dart';
import 'package:manhuagui_flutter/service/native/clipboard.dart';
import 'package:manhuagui_flutter/service/storage/download_task.dart';
import 'package:manhuagui_flutter/service/storage/queue_manager.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

/// 漫画页，网络请求并展示 [Manga] 和 [Comment] 信息
class MangaPage extends StatefulWidget {
  const MangaPage({
    Key? key,
    required this.id,
    required this.title,
    required this.url,
  }) : super(key: key);

  final int id;
  final String title;
  final String url;

  @override
  _MangaPageState createState() => _MangaPageState();
}

class _MangaPageState extends State<MangaPage> {
  final _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();
  final _controller = ScrollController();
  final _fabController = AnimatedFabController();
  final _cancelHandlers = <VoidCallback>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance?.addPostFrameCallback((_) => _loadData());

    _cancelHandlers.add(EventBusManager.instance.listen<AppSettingChangedEvent>((_) => mountedSetState(() {})));
    _cancelHandlers.add(EventBusManager.instance.listen<HistoryUpdatedEvent>((ev) async {
      if (!ev.fromMangaPage && ev.mangaId == widget.id) {
        _history = await HistoryDao.getHistory(username: LOCAL_LIBRARY, mid: widget.id);
        if (mounted) setState(() {});
      }
    }));
    _cancelHandlers.add(EventBusManager.instance.listen<DownloadUpdatedEvent>((ev) async {
      if (!ev.fromMangaPage && ev.mangaId == widget.id) {
        _downloadEntity = await DownloadDao.getManga(mid: widget.id);
        if (mounted) setState(() {});
      }
    }));
    _cancelHandlers.add(EventBusManager.instance.listen<ShelfUpdatedEvent>((ev) async {
      if (!ev.fromMangaPage && ev.mangaId == widget.id) {
        _inShelf = ev.added;
        if (mounted) setState(() {});
      }
    }));
    _cancelHandlers.add(EventBusManager.instance.listen<FavoriteUpdatedEvent>((ev) async {
      if (!ev.fromMangaPage && ev.mangaId == widget.id) {
        _favoriteManga = await FavoriteDao.getFavorite(username: LOCAL_LIBRARY, mid: ev.mangaId);
        _inFavorite = _favoriteManga != null;
        if (mounted) setState(() {});
      }
    }));
  }

  @override
  void dispose() {
    _cancelHandlers.forEach((c) => c.call());
    _controller.dispose();
    _fabController.dispose();
    super.dispose();
  }

  var _loading = true; // initialize to true
  Manga? _data;
  var _error = '';
  TinyMangaChapter? _firstChapter;
  MangaHistory? _history;
  DownloadedManga? _downloadEntity;

  FavoriteManga? _favoriteManga;
  var _subscribing = false; // 执行订阅操作中
  var _inShelf = false; // 书架
  var _inFavorite = false; // 收藏
  var _showBriefIntroduction = true;

  Future<void> _loadData() async {
    _loading = true;
    _data = null;
    if (mounted) setState(() {});

    // 1. 异步加载漫画评论首页
    _getComments();

    // 2. 异步获取漫画书架情况
    final client = RestClient(DioManager.instance.dio);
    _inShelf = await ShelfCacheDao.checkExistence(username: LOCAL_LIBRARY, mid: widget.id) ?? false;

    // 3. 获取数据库的各种信息
    _history = await HistoryDao.getHistory(username: LOCAL_LIBRARY, mid: widget.id); // 阅读历史
    _downloadEntity = await DownloadDao.getManga(mid: widget.id); // 下载记录
    _favoriteManga = await FavoriteDao.getFavorite(username: LOCAL_LIBRARY, mid: widget.id); // 本地收藏
    _inFavorite = _favoriteManga != null;

    try {
      // 4. 获取漫画信息
      var result = await client.getManga(mid: widget.id);
      if (result.data.title == '') {
        if (!result.data.copyright) {
          throw SpecialException('該漫畫暫無版權');
        }
        throw SpecialException('未知錯誤'); // <<< 获取的漫画数据有问题
      }
      _data = null;
      _error = '';
      if (mounted) setState(() {});
      await Future.delayed(kFlashListDuration);
      _data = result.data;
      _firstChapter = _data!.chapterGroups.getFirstNotEmptyGroup()?.chapters.lastOrNull; // get first chapter

      // 5. 更新数据库的各种信息
      await _updateDatabaseAfterGot(/* update all */);
    } catch (e, s) {
      _data = null;
      _error = wrapError(e, s).text;
    } finally {
      _loading = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _updateDatabaseAfterGot({
    bool updateHistory = true,
    bool updateDownload = true,
    bool updateFavorite = true,
  }) async {
    // => 获取到漫画数据后更新数据库
    if (_data == null) {
      return;
    }

    // 1. 更新漫画阅读历史
    if (updateHistory) {
      MangaHistory newHistory;
      if (_history != null) {
        newHistory = _history!.copyWith(
          mangaId: _data!.mid,
          mangaTitle: _data!.title,
          mangaCover: _data!.cover,
          mangaUrl: _data!.url,
          lastTime: _history!.read ? _history!.lastTime : DateTime.now(), // 只有未阅读过才修改时间
        );
      } else {
        newHistory = MangaHistory(
          mangaId: _data!.mid,
          mangaTitle: _data!.title,
          mangaCover: _data!.cover,
          mangaUrl: _data!.url,
          chapterId: 0 /* 未开始阅读 */,
          chapterTitle: '',
          chapterPage: 1,
          lastTime: DateTime.now(), // 新历史
        );
      }
      if (_history == null || !newHistory.equals(_history!)) {
        var toAdd = _history == null;
        _history = newHistory;
        await HistoryDao.addOrUpdateHistory(username: LOCAL_LIBRARY, history: newHistory);
        EventBusManager.instance.fire(HistoryUpdatedEvent(mangaId: _data!.mid, reason: toAdd ? UpdateReason.added : UpdateReason.updated, fromMangaPage: true));
        if (mounted) setState(() {});
      }
    }

    // 2. 更新漫画下载信息
    if (updateDownload && _downloadEntity != null) {
      var newDownload = _downloadEntity!.copyWith(
        mangaId: _data!.mid,
        mangaTitle: _data!.title,
        mangaCover: _data!.cover,
        mangaUrl: _data!.url,
        needUpdate: false,
      );
      if (!newDownload.equals(_downloadEntity!)) {
        _downloadEntity = newDownload;
        await DownloadDao.addOrUpdateManga(manga: newDownload);
        EventBusManager.instance.fire(DownloadUpdatedEvent(mangaId: _data!.mid, fromMangaPage: true));
        if (mounted) setState(() {});
      }
    }

    // 4. 更新漫画收藏信息
    if (updateFavorite && _favoriteManga != null) {
      var newFavorite = _favoriteManga!.copyWith(
        mangaId: _data!.mid,
        mangaTitle: _data!.title,
        mangaCover: _data!.cover,
        mangaUrl: _data!.url,
      );
      if (!newFavorite.equals(_favoriteManga!)) {
        _favoriteManga = newFavorite;
        await FavoriteDao.addOrUpdateFavorite(username: LOCAL_LIBRARY, favorite: newFavorite);
        EventBusManager.instance.fire(FavoriteUpdatedEvent(mangaId: _data!.mid, group: newFavorite.groupName, reason: UpdateReason.updated, fromMangaPage: true));
        if (mounted) setState(() {});
      }
    }
  }

  var _commentLoading = true;
  final _comments = <Comment>[];
  var _commentError = '';
  var _commentTotal = 0;

  Future<void> _getComments() async {
    _commentLoading = true;
    _comments.clear();
    _commentTotal = 0;
    if (mounted) setState(() {});

    final client = RestClient(DioManager.instance.dio);
    try {
      var result = await client.getMangaComments(mid: widget.id, page: 1);
      _comments.addAll(result.data.data.sublist(0, 20.clamp(0, result.data.data.length))); // # = 30 -> 20
      _commentError = '';
      _commentTotal = result.data.total;
    } catch (e, s) {
      _comments.clear();
      _commentError = wrapError(e, s).text;
    } finally {
      _commentLoading = false;
      if (mounted) setState(() {});
    }
  }

  void _subscribe() {
    showPopupMenuForSubscribing(
      context: context,
      mangaId: _data!.mid,
      mangaTitle: _data!.title,
      mangaCover: _data!.cover,
      mangaUrl: _data!.url,
      fromMangaPage: true,
      nowInShelf: _inShelf,
      nowInFavorite: _inFavorite,
      favoriteManga: _favoriteManga,
      subscribing: (s) => mountedSetState(() => _subscribing = s),
      inShelfSetter: (s) => mountedSetState(() => _inShelf = s),
      inFavoriteSetter: (f) {
        _inFavorite = f != null;
        _favoriteManga = f;
        if (mounted) setState(() {});
      },
    );
  }

  void _read({required int? chapterId}) async {
    if (chapterId != null) {
      // 选择章节阅读
      Navigator.of(context).push(
        CustomPageRoute(
          context: context,
          builder: (c) => MangaViewerPage(
            mangaId: _data!.mid,
            chapterId: chapterId,
            mangaTitle: _data!.title,
            mangaCover: _data!.cover,
            mangaUrl: _data!.url,
            chapterGroups: _data!.chapterGroups,
            initialPage: _history?.chapterId == chapterId
                ? _history?.chapterPage ?? 1 // have read
                : 1 /* have not read */,
            onlineMode: true,
          ),
        ),
      );
      return;
    }

    // 开始阅读 / 继续阅读
    int cid;
    int page;
    if (_history?.read != true) {
      // 未访问 or 未开始阅读 => 开始阅读
      var group = _data!.chapterGroups.getFirstNotEmptyGroup(); // 首要选【单话】分组，否则选首个拥有非空章节的分组
      if (group == null) {
        Fluttertoast.showToast(msg: '該漫畫還沒有章節，無法開始閱讀');
        return;
      }
      cid = group.chapters.last.cid; // get last chapter
      page = 1;
    } else {
      // 继续阅读
      cid = _history!.chapterId;
      page = _history!.chapterPage;
      if (_data!.chapterGroups.findChapter(cid)?.pageCount == page) {
        // 该章节已阅读完，寻找下一章节
        var nextChapter = _data!.chapterGroups.findNextChapter(cid); // 从全部分组的章节中选取，尽量达到和 MangaViewerPage 阅读上/下一章节 一样的效果
        if (nextChapter == null) {
          // 未找到下一个章节
          var ok = await showYesNoAlertDialog(
            context: context,
            title: Text('繼續閱讀'),
            content: Text('該章節 (${_history!.chapterTitle}) 已閱讀至最後一頁，且暫無下一章節，是否繼續閱讀該章節？'),
            yesText: Text('閱讀'),
            noText: Text('取消'),
          );
          if (ok != true) {
            return;
          }
        } else {
          // 已找到下一个章节
          var readNew = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text('繼續閱讀'),
              content: Text('該章節 (${_history!.chapterTitle}) 已閱讀至最後一頁，是否選擇閱讀下一章節 (${nextChapter.title})？'),
              actions: [
                TextButton(child: Text('開始閱讀新章節'), onPressed: () => Navigator.of(c).pop(true)),
                TextButton(child: Text('繼續閱讀該章節'), onPressed: () => Navigator.of(c).pop(false)),
                TextButton(child: Text('取消'), onPressed: () => Navigator.of(c).pop()),
              ],
            ),
          );
          if (readNew == null) {
            return;
          }
          if (readNew == true) {
            cid = nextChapter.cid;
            page = 1; // 从头阅读新章节
          }
        }
      }
    }

    Navigator.of(context).push(
      CustomPageRoute(
        context: context,
        builder: (c) => MangaViewerPage(
          mangaId: _data!.mid,
          chapterId: cid,
          mangaTitle: _data!.title,
          mangaCover: _data!.cover,
          mangaUrl: _data!.url,
          chapterGroups: _data!.chapterGroups,
          initialPage: page,
          onlineMode: true,
        ),
      ),
    );
  }

  void _showAuthor() {
    showDialog(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text('檢視作者'),
        children: [
          for (var author in _data!.authors)
            IconTextDialogOption(
              icon: Icon(Icons.person),
              text: Text(author.name),
              onPressed: () {
                Navigator.of(c).pop();
                Navigator.of(context).push(
                  CustomPageRoute(
                    context: context,
                    builder: (c) => AuthorPage(
                      id: author.aid,
                      name: author.name,
                      url: author.url,
                    ),
                  ),
                );
              },
            ),
          IconTextDialogOption(
            icon: Icon(Icons.people),
            text: Text('檢視已收藏的作者'),
            onPressed: () {
              Navigator.of(c).pop();
              Navigator.of(context).push(
                CustomPageRoute(
                  context: context,
                  builder: (c) => FavoriteAuthorPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showDownloadDetailDialog() {
    var noChapter = _downloadEntity == null || _downloadEntity!.triedChaptersCount == 0;
    var success = !noChapter && _downloadEntity!.allChaptersSucceeded;
    var paused = QueueManager.instance.getDownloadMangaQueueTask(_data!.mid) == null;
    var downloading = QueueManager.instance.getDownloadMangaQueueTask(_data!.mid)?.cancelRequested == false;

    String text;
    if (noChapter) {
      text = '尚未下載任何章節。';
    } else if (success) {
      text = '${_downloadEntity!.totalChaptersCount} 個章節已全部下載完成。';
    } else {
      var started = _downloadEntity!.triedChaptersCount;
      var success = _downloadEntity!.successChaptersCount;
      var tot = _downloadEntity!.totalChaptersCount;
      text = (paused ? '下載已暫停' : '漫畫正在下載') + '，已開始下載 $started/$tot 個章節，其中共 $success/$tot 個章節已下載完成。';
    }

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('漫畫下載情況'),
        content: Text(text),
        actions: [
          if (noChapter)
            TextButton(
              child: Text('去下載'),
              onPressed: () {
                Navigator.of(c).pop();
                Navigator.of(context).push(
                  CustomPageRoute(
                    context: context,
                    builder: (c) => DownloadChoosePage(
                      mangaId: _data!.mid,
                      mangaTitle: _data!.title,
                      mangaCover: _data!.cover,
                      mangaUrl: _data!.url,
                      groups: _data!.chapterGroups,
                    ),
                  ),
                );
              },
            ),
          if (!noChapter)
            TextButton(
              child: Text('檢視下載'),
              onPressed: () {
                Navigator.of(c).pop();
                Navigator.of(context).push(
                  CustomPageRoute(
                    context: context,
                    builder: (c) => DownloadMangaPage(
                      mangaId: _data!.mid,
                      gotoDownloading: !success,
                    ),
                    settings: DownloadMangaPage.buildRouteSetting(
                      mangaId: _data!.mid,
                    ),
                  ),
                );
              },
            ),
          if (!noChapter && !success && downloading)
            TextButton(
              child: Text('暫停下載'),
              onPressed: () {
                Navigator.of(c).pop();
                QueueManager.instance.getDownloadMangaQueueTask(_data!.mid)?.cancel();
              },
            ),
          TextButton(
            child: Text('確定'),
            onPressed: () => Navigator.of(c).pop(),
          ),
        ],
      ),
    );
  }

  void _showHistoryPopupMenu() {
    // 显示对话框、更新数据库、更新界面[↴]、发送通知
    // 本页引起的更新 => 更新历史相关的界面
    showDialog(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text('漫畫閱讀歷史'),
        children: [
          if (_history != null && _history!.read)
            IconTextDialogOption(
              icon: Icon(MdiIcons.bookClock),
              text: Text('僅保留瀏覽歷史'),
              onPressed: () async {
                Navigator.of(c).pop();
                var newHistory = _history!.copyWith(chapterId: 0 /* 未开始阅读 */, chapterTitle: '', chapterPage: 1, lastTime: DateTime.now());
                await HistoryDao.addOrUpdateHistory(username: LOCAL_LIBRARY, history: newHistory);
                _history = newHistory;
                if (mounted) setState(() {});
                EventBusManager.instance.fire(HistoryUpdatedEvent(mangaId: _data!.mid, reason: UpdateReason.updated, fromMangaPage: true));
              },
            ),
          if (_history != null)
            IconTextDialogOption(
              icon: Icon(MdiIcons.deleteClock),
              text: Text(!_history!.read ? '刪除瀏覽歷史' : '刪除閱讀歷史'),
              onPressed: () async {
                Navigator.of(c).pop();
                _history = null;
                await HistoryDao.deleteHistory(username: LOCAL_LIBRARY, mid: _data!.mid);
                if (mounted) setState(() {});
                EventBusManager.instance.fire(HistoryUpdatedEvent(mangaId: _data!.mid, reason: UpdateReason.deleted, fromMangaPage: true));
              },
            ),
          if (_history == null)
            IconTextDialogOption(
              icon: Icon(MdiIcons.bookClock),
              text: Text('保留瀏覽歷史'),
              onPressed: () async {
                Navigator.of(c).pop();
                _history = MangaHistory(
                  mangaId: _data!.mid,
                  mangaTitle: _data!.title,
                  mangaCover: _data!.cover,
                  mangaUrl: _data!.url,
                  chapterId: 0 /* 未开始阅读 */,
                  chapterTitle: '',
                  chapterPage: 1,
                  lastTime: DateTime.now(),
                );
                await HistoryDao.addOrUpdateHistory(username: LOCAL_LIBRARY, history: _history!);
                if (mounted) setState(() {});
                EventBusManager.instance.fire(HistoryUpdatedEvent(mangaId: _data!.mid, reason: UpdateReason.added, fromMangaPage: true));
              },
            ),
        ],
      ),
    );
  }

  void _showDescriptionPopupMenu() {
    showDialog(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text('漫畫介紹'),
        children: [
          if (_data!.aliases.isNotEmpty)
            IconTextDialogOption(
              icon: Icon(Icons.copy),
              text: Text('複製漫畫別名'),
              onPressed: () {
                Navigator.of(c).pop();
                copyText(_data!.aliases.map((a) => '《$a》').join(), showToast: true);
              },
            ),
          IconTextDialogOption(
            icon: Icon(Icons.subject),
            text: Text(_showBriefIntroduction ? '展開詳細介紹' : '收起詳細介紹'),
            onPressed: () {
              Navigator.of(c).pop();
              _showBriefIntroduction = !_showBriefIntroduction;
              if (mounted) setState(() {});
            },
          ),
          IconTextDialogOption(
            icon: Icon(Icons.copy),
            text: Text('複製簡要介紹'),
            onPressed: () async {
              Navigator.of(c).pop();
              copyText(_data!.briefIntroduction, showToast: false);
              await Fluttertoast.cancel();
              Fluttertoast.showToast(msg: '漫畫簡要介紹已經複製到剪貼簿');
            },
          ),
          IconTextDialogOption(
            icon: Icon(Icons.copy),
            text: Text('複製詳細介紹'),
            onPressed: () async {
              Navigator.of(c).pop();
              copyText(_data!.introduction, showToast: false);
              await Fluttertoast.cancel();
              Fluttertoast.showToast(msg: '漫畫詳細介紹已經複製到剪貼簿');
            },
          ),
        ],
      ),
    );
  }

  void _showChapterPopupMenu({required int chapterId, required bool forMangaPage}) {
    var chapter = _data!.chapterGroups.findChapter(chapterId);
    if (chapter == null) {
      Fluttertoast.showToast(msg: '未從漫畫章節列表中找到章節'); // almost unreachable
      return;
    }

    // (更新数据库)、更新界面[↴]、(弹出提示)、(发送通知)
    // 本页引起的更新 => 更新历史相关的界面
    showPopupMenuForMangaToc(
      context: context,
      mangaId: _data!.mid,
      mangaTitle: _data!.title,
      mangaCover: _data!.cover,
      mangaUrl: _data!.url,
      fromMangaPage: forMangaPage,
      chapter: chapter,
      chapterGroups: _data!.chapterGroups,
      onHistoryUpdated: forMangaPage //
          ? (h) => mountedSetState(() => _history = h)
          : null /* MangaTocPage 内的界面更新由 evb 处理 */,
    );
  }

  void _gotoTocPage() {
    // 直接打开 MangaTocPage (阅读历史和下载情况等数据由该页自行通过 EventBus 处理)
    Navigator.of(context).push(
      CustomPageRoute(
        context: context,
        builder: (c) => MangaTocPage(
          mangaId: _data!.mid,
          mangaTitle: _data!.title,
          groups: _data!.chapterGroups,
          onChapterPressed: (cid) => _read(chapterId: cid),
          onChapterLongPressed: (cid) => _showChapterPopupMenu(chapterId: cid, forMangaPage: false),
        ),
      ),
    );
  }

  void _showMoreChaptersPopupMenu() {
    showDialog(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(_data!.title),
        children: [
          IconTextDialogOption(
            icon: Icon(Icons.notes),
            text: Text('檢視全部漫畫章節'),
            onPressed: () {
              Navigator.of(c).pop();
              _gotoTocPage();
            },
          ),
          IconTextDialogOption(
            icon: Icon(Icons.settings),
            text: Text('漫畫章節列表顯示設定'),
            onPressed: () {
              Navigator.of(c).pop();
              showUiSettingDialog(context: context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_data?.title ?? widget.title),
        leading: AppBarActionButton.leading(context: context, allowDrawerButton: false),
        actions: [
          AppBarActionButton(
            icon: Icon(Icons.open_in_browser),
            tooltip: '用瀏覽器開啟',
            onPressed: () => launchInBrowser(
              context: context,
              url: _data?.url ?? widget.url,
            ),
          ),
        ],
      ),
      drawer: AppDrawer(
        currentSelection: DrawerSelection.none,
      ),
      drawerEdgeDragWidth: MediaQuery.of(context).size.width,
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _loadData,
        child: PlaceholderText.from(
          isLoading: _loading,
          errorText: _error,
          isEmpty: _data == null,
          setting: PlaceholderSetting().copyWithTraditionalChinese(),
          onRefresh: () => _loadData(),
          childBuilder: (c) => ExtendedScrollbar(
            controller: _controller,
            interactive: true,
            mainAxisMargin: 2,
            crossAxisMargin: 2,
            child: ListView(
              controller: _controller,
              padding: EdgeInsets.zero,
              physics: AlwaysScrollableScrollPhysics(),
              cacheExtent: 999999 /* <<< keep states in ListView */,
              children: [
                // ****************************************************************
                // 头部框
                // ****************************************************************
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: const [0, 0.5, 1],
                      colors: [
                        Colors.blue[100]!,
                        Colors.orange[100]!,
                        Colors.purple[100]!,
                      ],
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ****************************************************************
                      // 封面
                      // ****************************************************************
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: FullRippleWidget(
                          child: NetworkImageView(
                            url: _data!.cover,
                            height: 160,
                            width: 120,
                            quality: FilterQuality.high,
                          ),
                          onTap: () => Navigator.of(context).push(
                            CustomPageRoute(
                              context: context,
                              builder: (c) => ImageViewerPage(
                                url: _data!.cover,
                                title: '漫畫封面',
                              ),
                            ),
                          ),
                        ),
                      ),
                      // ****************************************************************
                      // 信息
                      // ****************************************************************
                      Container(
                        width: MediaQuery.of(context).size.width - 14 * 3 - 120, // | ▢ ▢▢ |
                        padding: EdgeInsets.only(top: 10, bottom: 10, right: 0),
                        alignment: Alignment.centerLeft,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconText(
                              icon: Icon(Icons.person, size: 20, color: Colors.orange),
                              text: TextGroup.normal(
                                texts: [
                                  PlainTextItem(text: '作者：'),
                                  for (var i = 0; i < _data!.authors.length; i++) ...[
                                    LinkTextItem(
                                      text: _data!.authors[i].name,
                                      pressedColor: Theme.of(context).primaryColor,
                                      showUnderline: true,
                                      onTap: () => Navigator.of(context).push(
                                        CustomPageRoute(
                                          context: context,
                                          builder: (c) => AuthorPage(
                                            id: _data!.authors[i].aid,
                                            name: _data!.authors[i].name,
                                            url: _data!.authors[i].url,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (i != _data!.authors.length - 1) PlainTextItem(text: ' / '),
                                  ],
                                ],
                              ),
                              space: 8,
                              iconPadding: EdgeInsets.symmetric(vertical: 3.3),
                            ),
                            IconText(
                              icon: Icon(Icons.category, size: 20, color: Colors.orange),
                              text: TextGroup.normal(
                                texts: [
                                  PlainTextItem(text: '類別：'),
                                  for (var i = 0; i < _data!.genres.length; i++) ...[
                                    LinkTextItem(
                                      text: _data!.genres[i].title,
                                      pressedColor: Theme.of(context).primaryColor,
                                      showUnderline: true,
                                      onTap: () => Navigator.of(context).push(
                                        CustomPageRoute(
                                          context: context,
                                          builder: (c) => SepGenrePage(
                                            genre: _data!.genres[i].toTiny(),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (i != _data!.genres.length - 1) PlainTextItem(text: ' / '),
                                  ],
                                ],
                              ),
                              space: 8,
                              iconPadding: EdgeInsets.symmetric(vertical: 3.3),
                            ),
                            IconText(
                              icon: Icon(Icons.event, size: 20, color: Colors.orange),
                              text: Text('釋出於 ${_data!.publishYear} ${_data!.mangaZone.replaceAll('漫画', '')}'),
                              space: 8,
                              iconPadding: EdgeInsets.symmetric(vertical: 3.3),
                            ),
                            IconText(
                              icon: Icon(Icons.stars, size: 20, color: Colors.orange),
                              text: Text('排名 ${_data!.mangaRank}'),
                              space: 8,
                              iconPadding: EdgeInsets.symmetric(vertical: 3.3),
                            ),
                            IconText(
                              icon: Icon(Icons.notes, size: 20, color: Colors.orange),
                              text: Flexible(
                                child: Text(
                                  '最新章節：${_data!.newestChapter}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              space: 8,
                              iconPadding: EdgeInsets.symmetric(vertical: 3.3),
                            ),
                            IconText(
                              icon: Icon(Icons.update, size: 20, color: Colors.orange),
                              text: Text('更新於 ${_data!.formattedNewestDate}・${_data!.finished ? '已完结' : '连载中'}'),
                              space: 8,
                              iconPadding: EdgeInsets.symmetric(vertical: 3.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // ****************************************************************
                // 几个按钮
                // ****************************************************************
                Container(
                  color: Colors.white,
                  child: ActionRowView.five(
                    action1: ActionItem(
                      text: !_inShelf && !_inFavorite
                          ? '訂閱漫畫'
                          : _inShelf && _inFavorite
                              ? '檢視訂閱'
                              : (_inShelf && !_inFavorite ? '已放書架' : '已加收藏'),
                      icon: !_inShelf && !_inFavorite ? Icons.sell : Icons.loyalty,
                      action: _subscribing ? null : () => _subscribe(),
                      longPress: _subscribing ? null : () => _subscribe(),
                      enable: !_subscribing,
                    ),
                    action2: ActionItem(
                      text: '檢視作者',
                      icon: Icons.person,
                      action: () => _showAuthor(),
                      longPress: () => _showAuthor(),
                    ),
                    action3: ActionItem(
                      text: '下載漫畫',
                      icon: Icons.download,
                      action: () => Navigator.of(context).push(
                        CustomPageRoute(
                          context: context,
                          builder: (c) => DownloadChoosePage(
                            mangaId: _data!.mid,
                            mangaTitle: _data!.title,
                            mangaCover: _data!.cover,
                            mangaUrl: _data!.url,
                            groups: _data!.chapterGroups,
                          ),
                        ),
                      ),
                      longPress: _showDownloadDetailDialog,
                    ),
                    action4: ActionItem(
                      text: '漫畫詳情',
                      icon: Icons.subject,
                      action: () => Navigator.of(context).push(
                        CustomPageRoute(
                          context: context,
                          builder: (c) => MangaDetailPage(data: _data!),
                        ),
                      ),
                    ),
                    action5: ActionItem(
                      text: '分享漫畫',
                      icon: Icons.share,
                      action: () => shareText(text: '【${_data!.title}】${_data!.url}'),
                      longPress: () => shareText(text: _data!.url),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  color: Colors.white,
                  child: Divider(height: 0, thickness: 1),
                ),
                // ****************************************************************
                // 阅读历史
                // ****************************************************************
                Material(
                  color: Colors.white,
                  child: InkWell(
                    onTap: () => _read(chapterId: null),
                    onLongPress: _showHistoryPopupMenu,
                    child: IconText(
                      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 9), // | ▢° ▢▢ |
                      space: 14 /* 14 + 2 <= 16 (narrow than horizontal_padding_18) */,
                      icon: Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(right: 2),
                            child: Icon(Icons.import_contacts, size: 26, color: Colors.black54),
                          ),
                          if (_history == null || !_history!.read)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                height: 11,
                                width: 11,
                                decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                child: _history != null ? null : Icon(Icons.close, size: 9.0, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      text: Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _history == null || !_history!.read //
                                  ? '開始閱讀該漫畫 (${_firstChapter?.title ?? '未知话'})'
                                  : (_data!.chapterGroups.findChapter(_history!.chapterId)?.pageCount == _history!.chapterPage).let(
                                      (fin) => '繼續閱讀該漫畫 (${_history!.chapterTitle} 第${_history!.chapterPage}頁${fin ? ' 完' : ''})',
                                    ),
                              style: Theme.of(context).textTheme.bodyText2!.copyWith(fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 1),
                            Text(
                              _history == null || !_history!.read //
                                  ? '無閱讀歷史${_history == null ? '，且不保留浏览历史' : ''}'
                                  : '最近閱讀於 ${_history!.formattedLastTimeAndFullDuration}',
                              style: Theme.of(context).textTheme.bodyText2!.copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(height: 12),
                // ****************************************************************
                // 介绍
                // ****************************************************************
                Material(
                  color: Colors.white,
                  child: InkWell(
                    onTap: () {
                      _showBriefIntroduction = !_showBriefIntroduction;
                      if (mounted) setState(() {});
                    },
                    onLongPress: () => _showDescriptionPopupMenu(),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      child: TextGroup.normal(
                        style: Theme.of(context).textTheme.bodyText2?.copyWith(fontSize: 15, height: 1.5),
                        texts: [
                          if (_data!.aliases.isNotEmpty) //
                            PlainTextItem(text: '漫畫別名${_data!.aliases.map((a) => '《$a》').join()}\n'),
                          if (_showBriefIntroduction) ...[
                            PlainTextItem(text: _data!.briefIntroduction),
                            PlainTextItem(
                              text: '　展開詳情',
                              style: TextStyle(color: Theme.of(context).primaryColor),
                            ),
                          ],
                          if (!_showBriefIntroduction) ...[
                            PlainTextItem(text: _data!.introduction),
                            PlainTextItem(
                              text: '　收起介紹',
                              style: TextStyle(color: Theme.of(context).primaryColor),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  color: Colors.white,
                  child: Divider(height: 0, thickness: 1),
                ),
                // ****************************************************************
                // 评分投票
                // ****************************************************************
                Material(
                  color: Colors.white,
                  child: InkWell(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      child: MangaRatingView(
                        averageScore: _data!.averageScore,
                        scoreCount: _data!.scoreCount,
                      ),
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text('投票評分詳情'),
                        scrollable: true,
                        content: MangaRatingDetailView(
                          averageScore: _data!.averageScore,
                          scoreCount: _data!.scoreCount,
                          perScores: _data!.perScores,
                        ),
                        actions: [
                          TextButton(
                            child: Text('確定'),
                            onPressed: () => Navigator.of(c).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(height: 12),
                // ****************************************************************
                // 章节列表
                // ****************************************************************
                Container(
                  color: Colors.white,
                  child: MangaTocView(
                    groups: _data!.chapterGroups,
                    full: false,
                    firstGroupRowsIfNotFull: AppSetting.instance.ui.regularGroupRows,
                    otherGroupsRowsIfNotFull: AppSetting.instance.ui.otherGroupRows,
                    gridPadding: EdgeInsets.symmetric(horizontal: 12),
                    highlightedChapters: [_history?.chapterId ?? 0],
                    customBadgeBuilder: (cid) => DownloadBadge.fromEntity(
                      entity: _downloadEntity?.downloadedChapters.where((el) => el.chapterId == cid).firstOrNull,
                    ),
                    onChapterPressed: (cid) => _read(chapterId: cid),
                    onChapterLongPressed: (cid) => _showChapterPopupMenu(chapterId: cid, forMangaPage: true),
                    onMoreChaptersPressed: () => _gotoTocPage(),
                    onMoreChaptersLongPressed: () => _showMoreChaptersPopupMenu(),
                  ),
                ),
                Container(height: 12),
                // ****************************************************************
                // 评论
                // ****************************************************************
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(12, 6, 6, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '評論區 (共 $_commentTotal 條)',
                        style: Theme.of(context).textTheme.subtitle1,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  color: Colors.white,
                  child: Divider(height: 0, thickness: 1),
                ),
                Container(
                  color: Colors.white,
                  child: PlaceholderText.from(
                    isEmpty: _comments.isEmpty,
                    isLoading: _commentLoading,
                    errorText: _commentError.isEmpty ? '' : '載入漫畫評論失敗\n$_commentError',
                    displayRule: PlaceholderDisplayRule.errorFirst,
                    setting: PlaceholderSetting(
                      useAnimatedSwitcher: false,
                      wholePaddingUnlessNormal: EdgeInsets.symmetric(vertical: 15),
                    ).copyWithTraditionalChinese(
                      loadingText: '評論載入中...',
                      nothingText: '暫無評論',
                    ),
                    onRefresh: () => _getComments(),
                    childBuilder: (_) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _comments.length; i++) ...[
                          CommentLineView.normalWithReplies(
                            comment: _comments[i],
                            onPressed: () => Navigator.of(context).push(
                              CustomPageRoute(
                                context: context,
                                builder: (c) => CommentPage(
                                  mangaId: widget.id,
                                  comment: _comments[i],
                                ),
                              ),
                            ),
                            onLongPressed: () => showCommentPopupMenuForListAndPage(
                              context: context,
                              mangaId: widget.id,
                              forCommentList: true,
                              comment: _comments[i],
                            ),
                          ),
                          if (i != _comments.length - 1)
                            Container(
                              color: Colors.white,
                              child: Divider(height: 0, thickness: 1, indent: 2.0 * 12 + 32),
                            ),
                        ],
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          color: Colors.white,
                          child: Divider(height: 0, thickness: 1),
                        ),
                        Material(
                          color: Colors.white,
                          child: InkWell(
                            onTap: () => Navigator.of(context).push(
                              CustomPageRoute(
                                context: context,
                                builder: (c) => CommentsPage(
                                  mangaId: _data!.mid,
                                  mangaTitle: _data!.title,
                                ),
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.width,
                              height: 42,
                              child: Center(
                                child: Text(
                                  '檢視更多評論...',
                                  style: Theme.of(context).textTheme.subtitle1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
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
