import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/app_setting.dart';
import 'package:manhuagui_flutter/model/order.dart';
import 'package:manhuagui_flutter/page/view/custom_icons.dart';
import 'package:manhuagui_flutter/page/view/setting_dialog.dart';
import 'package:manhuagui_flutter/service/prefs/app_setting.dart';

/// 设置页-界面显示设置 [showUiSettingDialog], [UiSettingSubPage]

class UiSettingSubPage extends StatefulWidget {
  const UiSettingSubPage({
    Key? key,
    required this.action,
    required this.setting,
    required this.onSettingChanged,
  }) : super(key: key);

  final ActionController action;
  final UiSetting setting;
  final void Function(UiSetting) onSettingChanged;

  @override
  State<UiSettingSubPage> createState() => _UiSettingSubPageState();
}

class _UiSettingSubPageState extends State<UiSettingSubPage> {
  @override
  void initState() {
    super.initState();
    widget.action.addAction(_setToDefault);
  }

  @override
  void dispose() {
    widget.action.removeAction();
    super.dispose();
  }

  late var _showTwoColumns = widget.setting.showTwoColumns;
  late var _defaultMangaOrder = widget.setting.defaultMangaOrder;
  late var _defaultAuthorOrder = widget.setting.defaultAuthorOrder;
  late var _enableCornerIcons = widget.setting.enableCornerIcons;
  late var _showMangaReadIcon = widget.setting.showMangaReadIcon;
  late var _regularGroupRows = widget.setting.regularGroupRows;
  late var _otherGroupRows = widget.setting.otherGroupRows;
  late var _allowErrorToast = widget.setting.allowErrorToast;
  late var _overviewLoadAll = widget.setting.overviewLoadAll;
  late var _includeUnreadInHome = widget.setting.includeUnreadInHome;
  late var _audienceMangaRows = widget.setting.audienceRankingRows;
  late var _homepageFavorite = widget.setting.homepageFavorite;
  late var _homepageRefreshData = widget.setting.homepageRefreshData;
  late var _clickToSearch = widget.setting.clickToSearch;
  late var _alwaysOpenNewListPage = widget.setting.alwaysOpenNewListPage;

  UiSetting get _newestSetting => UiSetting(
        showTwoColumns: _showTwoColumns,
        defaultMangaOrder: _defaultMangaOrder,
        defaultAuthorOrder: _defaultAuthorOrder,
        enableCornerIcons: _enableCornerIcons,
        showMangaReadIcon: _showMangaReadIcon,
        regularGroupRows: _regularGroupRows,
        otherGroupRows: _otherGroupRows,
        allowErrorToast: _allowErrorToast,
        overviewLoadAll: _overviewLoadAll,
        includeUnreadInHome: _includeUnreadInHome,
        audienceRankingRows: _audienceMangaRows,
        homepageFavorite: _homepageFavorite,
        homepageRefreshData: _homepageRefreshData,
        clickToSearch: _clickToSearch,
        alwaysOpenNewListPage: _alwaysOpenNewListPage,
      );

  void _setToDefault() {
    var setting = UiSetting.defaultSetting;
    _showTwoColumns = setting.showTwoColumns;
    _defaultMangaOrder = setting.defaultMangaOrder;
    _defaultAuthorOrder = setting.defaultAuthorOrder;
    _enableCornerIcons = setting.enableCornerIcons;
    _showMangaReadIcon = setting.showMangaReadIcon;
    _regularGroupRows = setting.regularGroupRows;
    _otherGroupRows = setting.otherGroupRows;
    _allowErrorToast = setting.allowErrorToast;
    _overviewLoadAll = setting.overviewLoadAll;
    _includeUnreadInHome = setting.includeUnreadInHome;
    _audienceMangaRows = setting.audienceRankingRows;
    _homepageFavorite = setting.homepageFavorite;
    _homepageRefreshData = setting.homepageRefreshData;
    _clickToSearch = setting.clickToSearch;
    _alwaysOpenNewListPage = setting.alwaysOpenNewListPage;
    widget.onSettingChanged.call(_newestSetting);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SettingDialogView(
      children: [
        SettingGroupTitleView(
          title: '列表顯示設定',
        ),
        SettingSwitcherView(
          title: '以雙列風格顯示列表',
          value: _showTwoColumns,
          onChanged: (b) {
            _showTwoColumns = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<MangaOrder>(
          title: '漫畫列表預設排序方式',
          value: _defaultMangaOrder,
          values: const [MangaOrder.byPopular, MangaOrder.byNew, MangaOrder.byUpdate],
          textBuilder: (s) => s.toTitle(),
          onChanged: (s) {
            _defaultMangaOrder = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<AuthorOrder>(
          title: '作者列表預設排序方式',
          value: _defaultAuthorOrder,
          values: const [AuthorOrder.byPopular, AuthorOrder.byComic, AuthorOrder.byNew],
          textBuilder: (s) => s.toTitle(),
          onChanged: (s) {
            _defaultAuthorOrder = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '列表內顯示右下角圖示',
          hint: '該選項影響漫畫列表與漫畫作者列表，其中：\n\n'
              '1. 漫畫列表右下角圖示含義為："在下載列表中"、"在我的書架上"、"在本地收藏中"、"已被閱讀或瀏覽"；\n'
              '2. 漫畫作者列表右下角圖示含義為："在本地收藏中"。\n\n'
              '提示：上述資訊都來源於本地記錄或同步的資料，顯示這些圖示並不會增加網路請求次數。',
          value: _enableCornerIcons,
          onChanged: (b) {
            _enableCornerIcons = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '漫畫列表內顯示閱讀圖示',
          value: _showMangaReadIcon,
          enable: _enableCornerIcons,
          onChanged: (b) {
            _showMangaReadIcon = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingGroupTitleView(
          title: '漫畫顯示設定',
        ),
        SettingComboBoxView<int>(
          title: '單話章節分組顯示行數',
          width: 75,
          value: _regularGroupRows.clamp(1, 8),
          values: const [1, 2, 3, 4, 5, 6, 7, 8],
          textBuilder: (s) => '$s行',
          onChanged: (c) {
            _regularGroupRows = c.clamp(1, 8);
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<int>(
          title: '其他章節分組顯示行數',
          width: 75,
          value: _otherGroupRows.clamp(1, 5),
          values: const [1, 2, 3, 4, 5],
          textBuilder: (s) => '$s行',
          onChanged: (c) {
            _otherGroupRows = c.clamp(1, 5);
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '允許彈出漫畫錯誤提示',
          hint: '漫畫錯誤資訊包括："無法獲取書架訂閱情況"、"無法獲取漫畫章節列表"。',
          value: _allowErrorToast,
          onChanged: (b) {
            _allowErrorToast = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '章節一覽頁載入所有圖片',
          hint: !_overviewLoadAll //
              ? '章節頁面一覽頁將僅載入本地已快取或已下載的圖片，不會額外訪問網路。'
              : ('章節頁面一覽頁將載入所有頁面圖片，本地未快取或未下載的圖片會透過網路線上載入。\n\n'
                  '提示：如果載入所有圖片，可能會讓本應用在短時間內發出大量請求，有較低機率會導致當前IP被漫畫櫃封禁。'),
          value: _overviewLoadAll,
          onChanged: (b) {
            _overviewLoadAll = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingGroupTitleView(
          title: '首頁顯示設定',
        ),
        SettingSwitcherView(
          title: '首頁顯示未閱讀漫畫歷史',
          value: _includeUnreadInHome,
          onChanged: (b) {
            _includeUnreadInHome = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<int>(
          title: '首頁受眾排行榜顯示行數',
          width: 75,
          value: _audienceMangaRows.clamp(4, 10),
          values: const [4, 5, 6, 7, 8, 9, 10],
          textBuilder: (s) => '$s行',
          onChanged: (c) {
            _audienceMangaRows = c.clamp(4, 10);
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<HomepageFavorite>(
          title: '首頁收藏列表顯示內容',
          width: 175,
          value: _homepageFavorite,
          values: HomepageFavorite.values,
          textBuilder: (s) => s.toOptionTitle(),
          onChanged: (s) {
            _homepageFavorite = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<HomepageRefreshData>(
          title: '首頁需重新整理的資料',
          width: 175,
          value: _homepageRefreshData,
          values: HomepageRefreshData.values,
          textBuilder: (s) => s.toOptionTitle(),
          onChanged: (s) {
            _homepageRefreshData = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingGroupTitleView(
          title: '其他介面顯示/互動設定',
        ),
        SettingSwitcherView(
          title: '點選搜尋歷史立即搜尋',
          value: _clickToSearch,
          onChanged: (b) {
            _clickToSearch = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '始終在新頁面開啟列表',
          hint: '該選項預設關閉，啟用該選項後，當在 "推薦頁"、"使用者頁"、"左側選單" 等地方點選檢視各種漫畫列表時，始終開啟新頁面顯示。',
          value: _alwaysOpenNewListPage,
          onChanged: (b) {
            _alwaysOpenNewListPage = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }
}

Future<bool> showUiSettingDialog({required BuildContext context}) async {
  var action = ActionController();
  var setting = AppSetting.instance.ui;
  var ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: IconText(
        icon: Icon(CustomIcons.application_star_cog, size: 26),
        text: Text('介面顯示設定'),
        space: 12,
      ),
      scrollable: true,
      content: UiSettingSubPage(
        action: action,
        setting: setting,
        onSettingChanged: (s) => setting = s,
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          child: Text('恢復預設'),
          onPressed: () => action.invoke(),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              child: Text('確定'),
              onPressed: () async {
                AppSetting.instance.update(ui: setting, alsoFireEvent: true);
                await AppSettingPrefs.saveUiSetting();
                Navigator.of(c).pop(true);
              },
            ),
            TextButton(
              child: Text('取消'),
              onPressed: () => Navigator.of(c).pop(false),
            ),
          ],
        ),
      ],
    ),
  );
  return ok ?? false;
}
