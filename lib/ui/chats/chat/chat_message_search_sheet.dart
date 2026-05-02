import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vocechat_client/dao/init_dao/chat_msg.dart';
import 'package:vocechat_client/dao/init_dao/user_info.dart';
import 'package:vocechat_client/l10n/gen_l10n/app_localizations.dart';
import 'package:vocechat_client/ui/app_colors.dart';
import 'package:vocechat_client/ui/app_text_styles.dart';

/// In-chat text search (local DB), same scope as web [MessageSearch].
class ChatMessageSearchSheet extends StatefulWidget {
  final int? gid;
  final int? dmUid;
  final ValueChanged<int> onPickMid;

  const ChatMessageSearchSheet({
    super.key,
    required this.gid,
    required this.dmUid,
    required this.onPickMid,
  }) : assert((gid == null) != (dmUid == null));

  @override
  State<ChatMessageSearchSheet> createState() =>
      _ChatMessageSearchSheetState();
}

class _ChatMessageSearchSheetState extends State<ChatMessageSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<ChatMsgM> _results = [];
  bool _busy = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String raw) async {
    final q = raw.trim();
    if (q.isEmpty) {
      if (mounted) {
        setState(() {
          _results = [];
          _busy = false;
        });
      }
      return;
    }
    if (mounted) {
      setState(() => _busy = true);
    }
    final list = await ChatMsgDao().searchTextInChat(
      gid: widget.gid,
      dmUid: widget.dmUid,
      query: q,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _results = list;
      _busy = false;
    });
  }

  void _onQueryChanged(String s) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _runSearch(s));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: l10n.chatMessageSearchHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                      ),
                      onChanged: _onQueryChanged,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: AppColors.grey500),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_busy)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CupertinoActivityIndicator(),
                  ),
                )
              else if (_controller.text.trim().isEmpty)
                const SizedBox.shrink()
              else if (_results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.chatMessageSearchEmpty,
                    style: AppTextStyles.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: AppColors.grey200,
                    ),
                    itemBuilder: (context, index) {
                      final msg = _results[index];
                      return _SearchHitTile(
                        msg: msg,
                        onTap: () => widget.onPickMid(msg.mid),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchHitTile extends StatelessWidget {
  final ChatMsgM msg;
  final VoidCallback onTap;

  const _SearchHitTile({required this.msg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final snippet = _snippet(msg);
    final date = DateFormat.yMMMd()
        .add_Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(msg.createdAt));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: FutureBuilder<UserInfoM?>(
            future: UserInfoDao().getUserByUid(msg.fromUid),
            builder: (context, snap) {
              final name = snap.data?.displayName ?? '${msg.fromUid}';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: AppTextStyles.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    snippet,
                    style: AppTextStyles.labelMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static String _snippet(ChatMsgM m) {
    try {
      String s;
      if (m.isReplyMsg) {
        s = m.msgReply?.content ?? '';
      } else {
        s = m.msgNormal?.content ?? '';
      }
      if (s.length > 200) {
        return '${s.substring(0, 200)}…';
      }
      return s;
    } catch (_) {
      return '';
    }
  }
}
