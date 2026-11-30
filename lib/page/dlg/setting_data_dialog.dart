import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manhuagui_flutter/page/view/common_widgets.dart';
import 'package:manhuagui_flutter/page/view/setting_dialog.dart';
import 'package:manhuagui_flutter/service/storage/download.dart';
import 'package:manhuagui_flutter/service/storage/export_import_data.dart';
import 'package:manhuagui_flutter/service/storage/storage.dart';

/// 设置页-导出数据 [showExportDataDialog], [ExportDataSubPage]
/// 设置页-导入数据 [showImportDataDialog]
/// 设置页-清除缓存 [showClearCacheDialog]
/// 设置页-清理下载 [showClearUnusedDlDialog]

class ExportDataSubPage extends StatefulWidget {
  const ExportDataSubPage({
    Key? key,
    required this.onTypesChanged,
  }) : super(key: key);

  final void Function(List<ExportDataType> types) onTypesChanged;

  @override
  State<ExportDataSubPage> createState() => _ExportDataSubPageState();
}

class _ExportDataSubPageState extends State<ExportDataSubPage> {
  var _readHistories = true;
  var _downloadRecords = true;
  var _favoriteMangas = true;
  var _favoriteAuthors = true;
  var _searchHistories = true;
  var _appSetting = true;

  List<ExportDataType> get _newestTypes => [
        if (_readHistories) ExportDataType.readHistories,
        if (_downloadRecords) ExportDataType.downloadRecords,
        if (_favoriteMangas) ExportDataType.favoriteMangas,
        if (_favoriteAuthors) ExportDataType.favoriteAuthors,
        if (_searchHistories) ExportDataType.searchHistories,
        if (_appSetting) ExportDataType.appSetting,
      ];

  @override
  Widget build(BuildContext context) {
    return SettingDialogView(
      children: [
        Text(
          '提醒：匯出的資料可供當前版本或更新版本的APP匯入使用，但無法匯入至更老版本的APP。',
          style: Theme.of(context).textTheme.bodyText1,
        ),
        SizedBox(height: 8),
        SettingSwitcherView(
          title: ExportDataType.readHistories.toTypeTitle(),
          value: _readHistories,
          onChanged: (b) {
            _readHistories = b;
            widget.onTypesChanged.call(_newestTypes);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: ExportDataType.downloadRecords.toTypeTitle(),
          value: _downloadRecords,
          onChanged: (b) {
            _downloadRecords = b;
            widget.onTypesChanged.call(_newestTypes);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: ExportDataType.favoriteMangas.toTypeTitle(),
          value: _favoriteMangas,
          onChanged: (b) {
            _favoriteMangas = b;
            widget.onTypesChanged.call(_newestTypes);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: ExportDataType.favoriteAuthors.toTypeTitle(),
          value: _favoriteAuthors,
          onChanged: (b) {
            _favoriteAuthors = b;
            widget.onTypesChanged.call(_newestTypes);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: ExportDataType.searchHistories.toTypeTitle(),
          value: _searchHistories,
          onChanged: (b) {
            _searchHistories = b;
            widget.onTypesChanged.call(_newestTypes);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: ExportDataType.appSetting.toTypeTitle(),
          value: _appSetting,
          onChanged: (b) {
            _appSetting = b;
            widget.onTypesChanged.call(_newestTypes);
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }
}

Future<void> showExportDataDialog({required BuildContext context}) async {
  var allTypes = ExportDataType.values.toList();
  var ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('匯出資料'),
      scrollable: true,
      content: ExportDataSubPage(
        onTypesChanged: (t) => allTypes = t,
      ),
      actions: [
        TextButton(
          child: Text('匯出'),
          onPressed: () {
            if (allTypes.isEmpty) {
              Fluttertoast.showToast(msg: '沒有指定需要匯出的資料');
            } else {
              Navigator.of(c).pop(true);
            }
          },
        ),
        TextButton(
          child: Text('取消'),
          onPressed: () => Navigator.of(c).pop(false),
        ),
      ],
    ),
  );
  if (ok != true) {
    return;
  }

  await _showFakeProgressDialog(context, '匯出資料中...');
  var nameAndCounter = await exportData(allTypes);
  Navigator.of(context).pop(); // dismiss progress dialog
  if (nameAndCounter == null) {
    Fluttertoast.showToast(msg: '匯出資料失敗');
    return;
  }

  var name = nameAndCounter.item1;
  var counter = nameAndCounter.item2;
  var resultString = counter.formatToString(includeZero: true, includeTypes: allTypes);
  showDialog(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('匯出資料'),
      content: Text('資料已匯出至 "$name"。\n\n資料內包括：\n$resultString。'),
      actions: [
        TextButton(child: Text('確定'), onPressed: () => Navigator.of(c).pop()),
      ],
    ),
  );
}

Future<void> showImportDataDialog({required BuildContext context}) async {
  var names = await getImportDataNames();
  if (names.isEmpty) {
    Fluttertoast.showToast(msg: '目前沒有能夠匯入的資料');
    return;
  }

  var mergeData = true; // default to merge
  var name = await showDialog<String>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (_, _setState) => SimpleDialog(
        title: Text('匯入資料'),
        children: [
          for (var name in names)
            TextDialogOption(
              text: Text(name),
              onPressed: () async {
                var ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text('匯入資料'),
                    content: Text('是否匯入資料 "$name"，並' + (mergeData ? '與現有資料合併？' : '覆蓋現有資料？')),
                    actions: [
                      TextButton(child: Text('匯入'), onPressed: () => Navigator.of(c).pop(true)),
                      TextButton(child: Text('取消'), onPressed: () => Navigator.of(c).pop(false)),
                    ],
                  ),
                );
                if (ok == true) {
                  Navigator.of(c).pop(name);
                }
              },
              onLongPressed: () async {
                var ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text('刪除資料'),
                    content: Text('是否刪除匯入資料 "$name"？'),
                    actions: [
                      TextButton(child: Text('刪除'), onPressed: () => Navigator.of(c).pop(true)),
                      TextButton(child: Text('取消'), onPressed: () => Navigator.of(c).pop(false)),
                    ],
                  ),
                );
                if (ok == true) {
                  ok = await deleteImportData(name);
                  if (ok) {
                    names.remove(name);
                    _setState(() {});
                    Fluttertoast.showToast(msg: '"$name" 已刪除');
                  } else {
                    Fluttertoast.showToast(msg: '"$name" 刪除失敗');
                  }
                }
              },
            ),
          Divider(thickness: 1),
          CheckBoxDialogOption(
            initialValue: mergeData,
            onChanged: (b) => mergeData = b,
            text: '與現有資料合併',
          ),
        ],
      ),
    ),
  );
  if (name == null || name.isEmpty) {
    return;
  }

  await _showFakeProgressDialog(context, '匯入資料中...');
  var counter = await importData(name, merge: mergeData);
  Navigator.of(context).pop(); // dismiss progress dialog
  if (counter == null) {
    Fluttertoast.showToast(msg: '匯入資料失敗');
    return;
  }

  if (counter.isEmpty) {
    Fluttertoast.showToast(msg: '"$name" 內不包括資料');
  } else {
    var resultString = counter.formatToString(includeZero: false, includeTypes: ExportDataType.values);
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('匯入資料'),
        content: Text('資料 "$name" 已匯入。\n\n資料內包括：$resultString。'),
        actions: [
          TextButton(child: Text('確定'), onPressed: () => Navigator.of(c).pop()),
        ],
      ),
    );
  }
}

Future<void> showClearCacheDialog({required BuildContext context}) async {
  await _showFakeProgressDialog(context, '檢查影象快取中...');
  var cachedBytes = await getDefaultCacheManagerDirectoryBytes();
  Navigator.of(context).pop(); // dismiss progress dialog
  if (cachedBytes < 2048) {
    Fluttertoast.showToast(msg: '當前不存在影象快取。'); // <2KB
    return;
  }

  var ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('清除影象快取'),
      content: Text('當前影象快取共佔用 ${filesize(cachedBytes)} 空間，是否清除？\n\n注意：該操作僅清除影象快取，不會對閱讀歷史、搜尋歷史等資料造成影響。'),
      actions: [
        TextButton(child: Text('清除'), onPressed: () => Navigator.of(c).pop(true)),
        TextButton(child: Text('取消'), onPressed: () => Navigator.of(c).pop(false)),
      ],
    ),
  );
  if (ok != true) {
    return;
  }

  await _showFakeProgressDialog(context, '清除影象快取...');
  await DefaultCacheManager().store.emptyCache();
  Navigator.of(context).pop(); // dismiss progress dialog
  Fluttertoast.showToast(msg: '已清除所有影象快取');
}

Future<void> showClearUnusedDlDialog({required BuildContext context}) async {
  var ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('清理無用的下載檔案'),
      content: Text('是否清理下載目錄中不需要的檔案？\n\n注意：該操作僅刪除不下載任務中的漫畫和章節檔案，不會對下載目錄中的其他檔案造成影響。'),
      actions: [
        TextButton(child: Text('清理'), onPressed: () => Navigator.of(c).pop(true)),
        TextButton(child: Text('取消'), onPressed: () => Navigator.of(c).pop(false)),
      ],
    ),
  );
  if (ok != true) {
    return;
  }

  await _showFakeProgressDialog(context, '清除影象快取...');
  var result = await deleteUnusedFilesInDownloadDirectory();
  Navigator.of(context).pop(); // dismiss progress dialog

  var successChapters = result.item1, failedChapters = result.item2, allChecked = result.item3;
  if (!allChecked) {
    Fluttertoast.showToast(msg: '清理檔案時出錯，已清理 $successChapters 個章節，剩餘部分章節未檢查');
  } else if (failedChapters == 0) {
    Fluttertoast.showToast(msg: '已成功清理 $successChapters 個章節');
  } else {
    Fluttertoast.showToast(msg: '已清理 $successChapters 個章節，有 $failedChapters 個章節清理失敗');
  }
}

Future<void> _showFakeProgressDialog(BuildContext context, String text) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (c) => WillPopScope(
      onWillPop: () async => false,
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: CircularProgressDialogOption(
          progress: CircularProgressIndicator(),
          child: Text(text),
        ),
      ),
    ),
  );
  await Future.delayed(Duration(milliseconds: 300)); // showing fake progress dialog
}
