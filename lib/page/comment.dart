import 'package:flutter/material.dart';
import 'package:flutter_ahlib/flutter_ahlib.dart';
import 'package:manhuagui_flutter/model/comment.dart';
import 'package:manhuagui_flutter/page/dlg/comment_dialog.dart';
import 'package:manhuagui_flutter/page/view/app_drawer.dart';
import 'package:manhuagui_flutter/page/view/comment_line.dart';

/// 漫画评论详情页，展示所给 [Comment] 信息
class CommentPage extends StatefulWidget {
  const CommentPage({
    Key? key,
    required this.mangaId,
    required this.comment,
  }) : super(key: key);

  final int mangaId;
  final Comment comment;

  @override
  _CommentPageState createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {
  final _controller = ScrollController();
  final _fabController = AnimatedFabController();

  List<RepliedComment> get _replied => widget.comment.replyTimeline;

  void _showPopupMenu(Comment comment) {
    showCommentPopupMenuForListAndPage(
      context: context,
      mangaId: widget.mangaId,
      forCommentList: false,
      comment: comment,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('評論詳情'),
        leading: AppBarActionButton.leading(context: context),
      ),
      drawer: AppDrawer(
        currentSelection: DrawerSelection.none,
      ),
      drawerEdgeDragWidth: MediaQuery.of(context).size.width,
      body: ExtendedScrollbar(
        controller: _controller,
        interactive: true,
        mainAxisMargin: 2,
        crossAxisMargin: 2,
        child: ListView(
          controller: _controller,
          padding: EdgeInsets.zero,
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            CommentLineView.largeWithoutReplies(
              comment: widget.comment,
              onPressed: () => _showPopupMenu(widget.comment),
              onLongPressed: () => _showPopupMenu(widget.comment),
            ),
            if (_replied.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    '該評論暫無回覆',
                    style: Theme.of(context).textTheme.bodyText1?.copyWith(color: Colors.grey[600]),
                  ),
                ),
              ),
            if (_replied.isNotEmpty) ...[
              Container(height: 12),
              for (var i = 0; i < _replied.length; i++) ...[
                CommentLineView.largeForReply(
                  comment: _replied[i].toComment(),
                  index: i + 1,
                  onPressed: () => _showPopupMenu(_replied[i].toComment()),
                  onLongPressed: () => _showPopupMenu(_replied[i].toComment()),
                ),
                if (i != _replied.length - 1)
                  Container(
                    color: Colors.white,
                    child: Divider(height: 0, thickness: 1, indent: 40 + 2.0 * 15),
                  ),
              ],
            ],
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
