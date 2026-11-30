import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manhuagui_flutter/model/comment.dart';
import 'package:manhuagui_flutter/page/comment.dart';
import 'package:manhuagui_flutter/page/image_viewer.dart';
import 'package:manhuagui_flutter/service/dio/dio_manager.dart';
import 'package:manhuagui_flutter/service/dio/retrofit.dart';
import 'package:manhuagui_flutter/service/dio/wrap_error.dart';
import 'package:manhuagui_flutter/service/native/clipboard.dart';

/// 漫画页/评论列表页/论详情页-漫画评论弹出对话框 [showCommentPopupMenuForListAndPage]

void showCommentPopupMenuForListAndPage({
  required BuildContext context,
  required int mangaId,
  required Comment comment,
  required bool forCommentList,
  void Function(Future<void> Function() navigate)? pushNavigateWrapper,
}) {
  showDialog(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(
        comment.content,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      children: [
        if (forCommentList)
          IconTextDialogOption(
            icon: Icon(Icons.comment_outlined),
            text: Text('檢視評論詳情'),
            onPressed: () {
              Navigator.of(c).pop();
              var f = () => Navigator.of(context).push(
                    CustomPageRoute(
                      context: context,
                      builder: (c) => CommentPage(
                        mangaId: mangaId,
                        comment: comment,
                      ),
                    ),
                  );
              if (pushNavigateWrapper == null) {
                f();
              } else {
                pushNavigateWrapper.call(f);
              }
            },
          ),
        IconTextDialogOption(
          icon: Icon(Icons.thumb_up_alt),
          text: Text('點贊評論'),
          onPressed: () async {
            Navigator.of(c).pop();
            final client = RestClient(DioManager.instance.dio);
            try {
              await client.likeComment(cid: comment.cid);
              Fluttertoast.showToast(msg: '點贊成功，點贊結果需要等待幾分鐘才會顯示');
            } catch (e, s) {
              var we = wrapError(e, s);
              Fluttertoast.showToast(msg: '點贊失敗：${we.text}');
            }
          },
        ),
        Divider(height: 16, thickness: 1),
        IconTextDialogOption(
          icon: Icon(Icons.copy),
          text: Text('複製評論內容'),
          onPressed: () {
            Navigator.of(c).pop();
            copyText(comment.content, showToast: true);
          },
        ),
        IconTextDialogOption(
          icon: Icon(Icons.copy),
          text: Text('複製使用者名稱'),
          onPressed: () {
            Navigator.of(c).pop();
            copyText(comment.username == '-' ? '匿名使用者' : comment.username, showToast: true);
          },
        ),
        IconTextDialogOption(
          icon: Icon(Icons.account_circle),
          text: Text('檢視使用者頭像'),
          onPressed: () {
            Navigator.of(c).pop();
            Navigator.of(context).push(
              CustomPageRoute(
                context: context,
                builder: (c) => ImageViewerPage(
                  url: comment.avatar,
                  title: '使用者頭像',
                  ignoreSystemUI: pushNavigateWrapper != null,
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}
