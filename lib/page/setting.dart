import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/config.dart';
import 'package:manhuagui_flutter/page/dlg/setting_data_dialog.dart';
import 'package:manhuagui_flutter/page/dlg/setting_dl_dialog.dart';
import 'package:manhuagui_flutter/page/dlg/setting_other_dialog.dart';
import 'package:manhuagui_flutter/page/dlg/setting_ui_dialog.dart';
import 'package:manhuagui_flutter/page/dlg/setting_view_dialog.dart';
import 'package:manhuagui_flutter/page/log_console.dart';
import 'package:manhuagui_flutter/page/message.dart';
import 'package:manhuagui_flutter/page/resource_detail.dart';
import 'package:manhuagui_flutter/page/view/app_drawer.dart';
import 'package:manhuagui_flutter/page/view/custom_icons.dart';
import 'package:manhuagui_flutter/service/evb/evb_manager.dart';
import 'package:manhuagui_flutter/service/evb/events.dart';
import 'package:manhuagui_flutter/service/native/browser.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

/// 设置页
class SettingPage extends StatefulWidget {
  const SettingPage({Key? key}) : super(key: key);

  @override
  _SettingPageState createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final _cancelHandlers = <VoidCallback>[];

  @override
  void initState() {
    super.initState();
    _cancelHandlers.add(EventBusManager.instance.listen<AppSettingChangedEvent>((_) => mountedSetState(() {})));
  }

  @override
  void dispose() {
    _cancelHandlers.forEach((c) => c.call());
    super.dispose();
  }

  Widget _item({required String title, required IconData icon, required void Function() action}) {
    return Material(
      color: Colors.white,
      child: InkWell(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: IconText(
            icon: Icon(icon, color: Colors.black54),
            text: Text(title, style: Theme.of(context).textTheme.subtitle1),
            space: 14,
          ),
        ),
        onTap: action,
      ),
    );
  }

  Widget _divider() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Divider(height: 0, thickness: 1),
    );
  }

  Widget _spacer() {
    return SizedBox(height: 15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('設定'),
        leading: AppBarActionButton.leading(context: context, allowDrawerButton: false),
      ),
      drawer: AppDrawer(
        currentSelection: DrawerSelection.setting,
      ),
      drawerEdgeDragWidth: MediaQuery.of(context).size.width,
      body: ListView(
        padding: EdgeInsets.zero,
        physics: AlwaysScrollableScrollPhysics(),
        children: [
          // *******************************************************
          _spacer(),
          Align(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('${ASSETS_PREFIX}logo_xxhdpi.png', height: 60, width: 60),
                SizedBox(width: 15),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      APP_NAME,
                      style: Theme.of(context).textTheme.headline6?.copyWith(fontWeight: FontWeight.normal),
                    ),
                    Text(
                      APP_VERSION,
                      style: Theme.of(context).textTheme.subtitle2?.copyWith(fontWeight: FontWeight.normal),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // *******************************************************
          _spacer(),
          _item(
            icon: Icons.notifications,
            title: '檢視應用訊息',
            action: () => Navigator.of(context).push(
              CustomPageRoute(
                context: context,
                builder: (c) => MessagePage(),
              ),
            ),
          ),
          // *******************************************************
          _spacer(),
          _item(
            icon: CustomIcons.opened_book_cog,
            title: '漫畫閱讀設定',
            action: () => showViewSettingDialog(context: context),
          ),
          _divider(),
          _item(
            icon: CustomIcons.download_cog,
            title: '漫畫下載設定',
            action: () => showDlSettingDialog(context: context),
          ),
          _divider(),
          _item(
            title: '介面顯示設定',
            icon: CustomIcons.application_star_cog,
            action: () => showUiSettingDialog(context: context),
          ),
          _divider(),
          _item(
            title: '其他設定',
            icon: MdiIcons.cogs,
            action: () => showOtherSettingDialog(context: context),
          ),
          // *******************************************************
          _spacer(),
          _item(
            title: '匯出資料到外部儲存',
            icon: MdiIcons.databaseExport,
            action: () => showExportDataDialog(context: context),
          ),
          _divider(),
          _item(
            title: '從外部儲存匯入資料',
            icon: MdiIcons.databaseImport,
            action: () => showImportDataDialog(context: context),
          ),
          _divider(),
          _item(
            title: '清除影象快取',
            icon: MdiIcons.imageRemove,
            action: () => showClearCacheDialog(context: context),
          ),
          _divider(),
          _item(
            title: '清理無用的下載檔案',
            icon: MdiIcons.fileRemove,
            action: () => showClearUnusedDlDialog(context: context),
          ),
          if (LogConsolePage.initialized) ...[
            _divider(),
            _item(
              title: '檢視除錯日誌',
              icon: Icons.bug_report,
              action: () => Navigator.of(context).push(
                CustomPageRoute(
                  context: context,
                  builder: (c) => LogConsolePage(),
                ),
              ),
            ),
          ],
          // *******************************************************
          _spacer(),
          _item(
            title: '開啟漫畫櫃官網',
            icon: Icons.open_in_browser,
            action: () => launchInBrowser(context: context, url: WEB_HOMEPAGE_URL),
          ),
          _divider(),
          _item(
            title: '檢視客戶端/服務端原始碼',
            icon: Icons.code,
            action: () => launchInBrowser(context: context, url: SOURCE_CODE_URL),
          ),
          _divider(),
          _item(
            title: '檢視資源訪問詳情',
            icon: Icons.bar_chart,
            action: () => Navigator.of(context).push(
              CustomPageRoute(
                context: context,
                builder: (c) => ResourceDetailPage(),
              ),
            ),
          ),
          // *******************************************************
          _spacer(),
          _item(
            title: '檢查更新',
            icon: Icons.update,
            action: () => showDialog(
              context: context,
              builder: (c) => AlertDialog(
                title: Text('檢查更新'),
                content: Text('當前 $APP_NAME 版本為 $APP_VERSION。\n\n是否用瀏覽器開啟 GitHub Release 頁面手動檢查更新？'),
                actions: [
                  TextButton(
                    child: Text('開啟'),
                    onPressed: () {
                      Navigator.of(c).pop();
                      launchInBrowser(context: context, url: RELEASE_URL);
                    },
                  ),
                  TextButton(
                    child: Text('取消'),
                    onPressed: () => Navigator.of(c).pop(),
                  ),
                ],
              ),
            ),
          ),
          _divider(),
          _item(
            title: '反饋及聯絡作者',
            icon: Icons.feedback,
            action: () => launchInBrowser(context: context, url: FEEDBACK_URL),
          ),
          _divider(),
          _item(
            title: '檢視相關開源協議',
            icon: MdiIcons.packageCheck,
            action: () => Navigator.of(context).push(
              CustomPageRoute(
                context: context,
                builder: (c) => LicensePage(
                  applicationName: APP_NAME,
                  applicationVersion: APP_VERSION,
                  applicationLegalese: APP_LEGALESE,
                  applicationIcon: Image.asset('${ASSETS_PREFIX}logo_xxhdpi.png', height: 60, width: 60),
                ),
              ),
            ),
          ),
          _divider(),
          _item(
            title: '關於本應用',
            icon: Icons.info,
            action: () => showAboutDialog(
              context: context,
              useRootNavigator: false,
              applicationName: APP_NAME,
              applicationVersion: APP_VERSION,
              applicationLegalese: APP_LEGALESE,
              applicationIcon: Image.asset('${ASSETS_PREFIX}logo_xxhdpi.png', height: 60, width: 60),
              children: [
                SizedBox(height: 20),
                SelectableText(
                  APP_DESCRIPTION,
                  style: Theme.of(context).textTheme.subtitle1,
                ),
              ],
            ),
          ),
          // *******************************************************
          _spacer(),
          Align(
            alignment: Alignment.center,
            child: Text(
              APP_LEGALESE,
              style: TextStyle(color: Colors.grey),
            ),
          ),
          _spacer(),
        ],
      ),
    );
  }
}
