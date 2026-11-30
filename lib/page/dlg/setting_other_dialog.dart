import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/app_setting.dart';
import 'package:manhuagui_flutter/config.dart';
import 'package:manhuagui_flutter/page/view/setting_dialog.dart';
import 'package:manhuagui_flutter/service/prefs/app_setting.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

/// 设置页-其他设置 [showOtherSettingDialog], [OtherSettingSubPage]

class OtherSettingSubPage extends StatefulWidget {
  const OtherSettingSubPage({
    Key? key,
    required this.action,
    required this.setting,
    required this.onSettingChanged,
  }) : super(key: key);

  final ActionController action;
  final OtherSetting setting;
  final void Function(OtherSetting) onSettingChanged;

  @override
  State<OtherSettingSubPage> createState() => _OtherSettingSubPageState();
}

class _OtherSettingSubPageState extends State<OtherSettingSubPage> {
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

  late var _timeoutBehavior = widget.setting.timeoutBehavior;
  late var _dlTimeoutBehavior = widget.setting.dlTimeoutBehavior;
  late var _imgTimeoutBehavior = widget.setting.imgTimeoutBehavior;
  late var _enableLogger = widget.setting.enableLogger;
  late var _showDebugErrorMsg = widget.setting.showDebugErrorMsg;
  late var _useNativeShareSheet = widget.setting.useNativeShareSheet;

  OtherSetting get _newestSetting => OtherSetting(
        timeoutBehavior: _timeoutBehavior,
        dlTimeoutBehavior: _dlTimeoutBehavior,
        imgTimeoutBehavior: _imgTimeoutBehavior,
        enableLogger: _enableLogger,
        showDebugErrorMsg: _showDebugErrorMsg,
        useNativeShareSheet: _useNativeShareSheet,
      );

  void _setToDefault() {
    var setting = OtherSetting.defaultSetting;
    _timeoutBehavior = setting.timeoutBehavior;
    _dlTimeoutBehavior = setting.dlTimeoutBehavior;
    _imgTimeoutBehavior = setting.imgTimeoutBehavior;
    _enableLogger = setting.enableLogger;
    _showDebugErrorMsg = setting.showDebugErrorMsg;
    _useNativeShareSheet = setting.useNativeShareSheet;
    widget.onSettingChanged.call(_newestSetting);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SettingDialogView(
      children: [
        SettingComboBoxView<TimeoutBehavior>(
          title: '網路請求超時時間',
          hint: '當前設定對應的網路連線、傳送請求、獲取響應的超時時間為：' + //
              (_timeoutBehavior.determineValue(
                    normal: [CONNECT_TIMEOUT, SEND_TIMEOUT, RECEIVE_TIMEOUT],
                    long: [CONNECT_LTIMEOUT, SEND_LTIMEOUT, RECEIVE_LTIMEOUT],
                    longLong: [CONNECT_LLTIMEOUT, SEND_LLTIMEOUT, RECEIVE_LLTIMEOUT],
                  )?.let((l) => '${l[0] / 1000}s + ${l[1] / 1000}s + ${l[2] / 1000}s') ??
                  '無超時時間設定'),
          width: 75,
          value: _timeoutBehavior,
          values: const [TimeoutBehavior.normal, TimeoutBehavior.long, TimeoutBehavior.longLong, TimeoutBehavior.disable],
          textBuilder: (s) => s.toOptionTitle(),
          onChanged: (s) {
            _timeoutBehavior = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<TimeoutBehavior>(
          title: '漫畫下載超時時間',
          hint: '當前設定對應的漫畫下載超時時間為：' + //
              (_dlTimeoutBehavior.determineValue(
                    normal: [DOWNLOAD_HEAD_TIMEOUT, DOWNLOAD_IMAGE_TIMEOUT],
                    long: [DOWNLOAD_HEAD_LTIMEOUT, DOWNLOAD_IMAGE_LTIMEOUT],
                    longLong: [DOWNLOAD_HEAD_LLTIMEOUT, DOWNLOAD_IMAGE_LLTIMEOUT],
                  )?.let((l) => '${l[0] / 1000}s + ${l[1] / 1000}s') ??
                  '無超時時間設定'),
          width: 75,
          value: _dlTimeoutBehavior,
          values: const [TimeoutBehavior.normal, TimeoutBehavior.long, TimeoutBehavior.longLong, TimeoutBehavior.disable],
          textBuilder: (s) => s.toOptionTitle(),
          onChanged: (s) {
            _dlTimeoutBehavior = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingComboBoxView<TimeoutBehavior>(
          title: '圖片瀏覽超時時間',
          hint: '當前設定對應的圖片瀏覽 (即瀏覽章節頁面) 超時時間為：' + //
              (_imgTimeoutBehavior
                      .determineValue(
                        normal: GALLERY_IMAGE_TIMEOUT,
                        long: GALLERY_IMAGE_LTIMEOUT,
                        longLong: GALLERY_IMAGE_LLTIMEOUT,
                      )
                      ?.let((l) => '${l / 1000}s') ??
                  '無超時時間設定'),
          width: 75,
          value: _imgTimeoutBehavior,
          values: const [TimeoutBehavior.normal, TimeoutBehavior.long, TimeoutBehavior.longLong, TimeoutBehavior.disable],
          textBuilder: (s) => s.toOptionTitle(),
          onChanged: (s) {
            _imgTimeoutBehavior = s;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '記錄除錯日誌',
          hint: '啟用該選項會在出現網路異常等錯誤時記錄日誌，可在【設定-檢視除錯日誌】檢視，目前應用最多僅保留 $LOG_CONSOLE_BUFFER 條除錯日誌。',
          value: _enableLogger,
          onChanged: (b) {
            _enableLogger = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '使用更詳細的錯誤資訊',
          hint: '該選項所指的更詳細的錯誤資訊包括 "未格式化的異常資訊" 以及 "出錯的原始碼資訊"。\n\n'
              '此外，一些 "伺服器錯誤" 會附帶錯誤細節，可以在除錯日誌中的 "WrapError" 塊內檢視。',
          value: _showDebugErrorMsg,
          onChanged: (b) {
            _showDebugErrorMsg = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
        SettingSwitcherView(
          title: '使用原生的分享選單',
          hint: '該選項僅針對第三方安卓ROM。由於部分安卓系統不支援手動啟用或禁用原生的分享選單，所以該選項在一些系統中可能不起作用。',
          value: _useNativeShareSheet,
          onChanged: (b) {
            _useNativeShareSheet = b;
            widget.onSettingChanged.call(_newestSetting);
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }
}

Future<bool> showOtherSettingDialog({required BuildContext context}) async {
  var action = ActionController();
  var setting = AppSetting.instance.other;
  var ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: IconText(
        icon: Icon(MdiIcons.cogs, size: 26),
        text: Text('其他設定'),
        space: 12,
      ),
      scrollable: true,
      content: OtherSettingSubPage(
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
                AppSetting.instance.update(other: setting, alsoFireEvent: true);
                await AppSettingPrefs.saveOtherSetting();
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
