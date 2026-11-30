import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manhuagui_flutter/app_setting.dart';
import 'package:manhuagui_flutter/page/view/custom_icons.dart';
import 'package:manhuagui_flutter/page/view/setting_dialog.dart';
import 'package:manhuagui_flutter/service/native/android.dart';
import 'package:manhuagui_flutter/service/native/clipboard.dart';
import 'package:manhuagui_flutter/service/prefs/app_setting.dart';
import 'package:manhuagui_flutter/service/storage/download.dart';

/// 设置页-下载设置 [showDlSettingDialog], [DlSettingSubPage]

class DlSettingSubPage extends StatefulWidget {
  const DlSettingSubPage({
    Key? key,
    required this.action,
    required this.setting,
    required this.onSettingChanged,
  }) : super(key: key);

  final ActionController action;
  final DlSetting setting;
  final void Function(DlSetting) onSettingChanged;

  @override
  State<DlSettingSubPage> createState() => _DlSettingSubPageState();
}

class _DlSettingSubPageState extends State<DlSettingSubPage> {
  bool? _lowerThanAndroidR;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance?.addPostFrameCallback((_) async {
      _lowerThanAndroidR = await lowerThanAndroidR();
      if (mounted) setState(() {});
    });
    widget.action.addAction(_setToDefault);
  }

  @override
  void dispose() {
    widget.action.removeAction();
    super.dispose();
  }

  late var _invertDownloadOrder = widget.setting.invertDownloadOrder;
  late var _defaultToDeleteFiles = widget.setting.defaultToDeleteFiles;
  late var _downloadPagesTogether = widget.setting.downloadPagesTogether;
  late var _defaultToOnlineMode = widget.setting.defaultToOnlineMode;
  late var _usingDownloadedPage = widget.setting.usingDownloadedPage;

  DlSetting get _newestSetting => DlSetting(
        invertDownloadOrder: _invertDownloadOrder,
        defaultToDeleteFiles: _defaultToDeleteFiles,
        downloadPagesTogether: _downloadPagesTogether,
        defaultToOnlineMode: _defaultToOnlineMode,
        usingDownloadedPage: _usingDownloadedPage,
      );

  void _setToDefault() {
    var setting = DlSetting.defaultSetting;
    _invertDownloadOrder = setting.invertDownloadOrder;
    _defaultToDeleteFiles = setting.defaultToDeleteFiles;
    _downloadPagesTogether = setting.downloadPagesTogether;
    _defaultToOnlineMode = setting.defaultToOnlineMode;
    _usingDownloadedPage = setting.usingDownloadedPage;
    widget.onSettingChanged.call(_newestSetting);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SettingDialogView(
      children: [
        SettingComboBoxView<bool>(
          title: '漫畫章節下載順序',
          value: _invertDownloadOrder,
          values: const [false, true],
          textBuilder: (s) => !s ? '正序 (舊到新)' : '逆序 (新到舊)',
          onChanged: (c) {
            _invertDownloadOrder = c;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '預設刪除已下載的檔案',
          value: _defaultToDeleteFiles,
          onChanged: (b) {
            _defaultToDeleteFiles = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<int>(
          title: '同時下載的頁面數量',
          hint: '本應用為第三方漫畫櫃客戶端，請不要同時下載過多頁面，避免因短時間內的頻繁訪問而導致當前IP被漫畫櫃封禁。',
          width: 75,
          value: _downloadPagesTogether.clamp(1, 6),
          values: const [1, 2, 3, 4, 5, 6],
          textBuilder: (s) => '$s頁',
          onChanged: (c) {
            _downloadPagesTogether = c.clamp(1, 6);
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '預設以線上模式閱讀',
          hint: '從下載列表中閱讀章節時，若使用"線上模式"則會透過網路線上獲取最新的章節資料，若使用"離線模式"則會使用下載時儲存的章節資料。',
          value: _defaultToOnlineMode,
          onChanged: (b) {
            _defaultToOnlineMode = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '線上閱讀載入已下載頁面',
          hint: '處於線上模式閱讀已下載的章節時，部分安卓系統可能會因沒有檔案訪問許可權而出現無法閱讀漫畫的問題。\n\n若存在該問題，請將此選項關閉，從而在閱讀漫畫時禁止載入已下載的頁面檔案。',
          value: _usingDownloadedPage,
          onChanged: (b) {
            _usingDownloadedPage = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingButtonView(
          title: '漫畫下載儲存路徑',
          hint: _lowerThanAndroidR == null || _lowerThanAndroidR == true
              ? null //
              : '當前裝置搭載著 Android 11 或以上版本的系統。\n\n由於 Android 系統限制，漫畫將被下載至應用私有沙盒儲存中。若需要在解除安裝本應用時保留已下載的漫畫，請選擇保留本應用的資料。',
          buttonChild: Text('檢視'),
          onPressed: () async {
            var directoryPath = await getDownloadedMangaDirectoryPath();
            if (directoryPath == null) {
              Fluttertoast.showToast(msg: '無法開啟漫畫下載的儲存路徑');
            } else {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text('漫畫下載儲存路徑'),
                  content: SelectableText(directoryPath),
                  actions: [
                    TextButton(
                      child: Text('複製'),
                      onPressed: () => copyText(directoryPath, showToast: true),
                    ),
                    TextButton(
                      child: Text('關閉'),
                      onPressed: () => Navigator.of(c).pop(),
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ],
    );
  }
}

Future<bool> showDlSettingDialog({required BuildContext context}) async {
  var action = ActionController();
  var setting = AppSetting.instance.dl;
  var ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: IconText(
        icon: Icon(CustomIcons.download_cog, size: 26),
        text: Text('漫畫下載設定'),
        space: 12,
      ),
      scrollable: true,
      content: DlSettingSubPage(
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
                AppSetting.instance.update(dl: setting, alsoFireEvent: true);
                await AppSettingPrefs.saveDlSetting();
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

Future<void> updateDlSettingDefaultToDeleteFiles(bool alsoDeleteFile) async {
  var setting = AppSetting.instance.dl;
  var newSetting = setting.copyWith(defaultToDeleteFiles: alsoDeleteFile);
  AppSetting.instance.update(dl: newSetting, alsoFireEvent: true);
  await AppSettingPrefs.saveDlSetting();
}

Future<void> updateDlSettingDefaultToOnlineMode(bool onlineMode) async {
  var setting = AppSetting.instance.dl;
  var newSetting = setting.copyWith(defaultToOnlineMode: onlineMode);
  AppSetting.instance.update(dl: newSetting, alsoFireEvent: true);
  await AppSettingPrefs.saveDlSetting();
}
