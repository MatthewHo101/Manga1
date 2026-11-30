import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

Future<void> copyText(
  String text, {
  bool showToast = true,
}) async {
  var data = ClipboardData(text: text);
  try {
    await Clipboard.setData(data);
    if (showToast) {
      await Fluttertoast.cancel();
      Fluttertoast.showToast(msg: '"$text" 已經複製到剪貼簿');
    }
  } catch (_) {}
}
