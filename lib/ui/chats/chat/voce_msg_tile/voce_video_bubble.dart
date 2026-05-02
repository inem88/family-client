import 'dart:io';
import 'dart:ui';

import 'package:chewie/chewie.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:vocechat_client/app.dart';
import 'package:vocechat_client/globals.dart' as globals;
import 'package:vocechat_client/dao/init_dao/chat_msg.dart';
import 'package:vocechat_client/services/file_handler.dart';
import 'package:vocechat_client/services/file_handler/video_thumb_handler.dart';
import 'package:vocechat_client/ui/app_colors.dart';
import 'package:vocechat_client/ui/chats/chat/message_tile/tile_pages/video_page.dart';
import 'package:vocechat_client/ui/chats/chat/voce_msg_tile/chat_video_preview_coordinator.dart';

class VoceVideoBubble extends StatefulWidget {
  final ChatMsgM chatMsgM;
  final ChatVideoPreviewCoordinator? previewCoordinator;

  const VoceVideoBubble(
      {required this.chatMsgM, this.previewCoordinator, super.key});

  @override
  State<VoceVideoBubble> createState() => _VoceVideoBubbleState();
}

class _VoceVideoBubbleState extends State<VoceVideoBubble>
    implements ChatVideoPreviewTarget {
  File? _thumbFile;
  File? _videoFile;
  VideoPlayerController? _previewController;
  bool _isPreviewLoading = false;
  bool _isPreviewReady = false;

  final ValueNotifier<VideoBubbleStatus> status =
      ValueNotifier(VideoBubbleStatus.ready);
  final ValueNotifier<double> progress = ValueNotifier(0);

  @override
  void initState() {
    super.initState();

    _fetchThumb();
    widget.previewCoordinator?.registerTarget(this);
    widget.previewCoordinator?.activeLocalMid.addListener(_onActiveChanged);
    globals.chatVideoAutoplay.addListener(_onChatVideoAutoplayChanged);
    _onActiveChanged();
  }

  @override
  void dispose() {
    widget.previewCoordinator?.activeLocalMid.removeListener(_onActiveChanged);
    globals.chatVideoAutoplay.removeListener(_onChatVideoAutoplayChanged);
    widget.previewCoordinator?.unregisterTarget(this);
    _previewController?.dispose();
    status.dispose();
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LayoutBuilder(
        builder: (context, constrain) {
          final width = constrain.maxWidth * 0.8;
          final height = width * 2 / 3;
          final buttonSize = width * 0.2;

          return SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [_buildThumb(), _buildButton(buttonSize)],
            ),
          );
        },
      ),
    );
  }

  Widget _buildThumb() {
    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: _isPreviewReady && _previewController != null
          ? VideoPlayer(_previewController!)
          : _thumbFile != null
          ? ValueListenableBuilder<VideoBubbleStatus>(
              valueListenable: status,
              builder: (context, status, child) {
                if (status == VideoBubbleStatus.loading) {
                  return Stack(
                    children: [
                      ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: child,
                      ),
                      Container(color: Colors.white.withOpacity(0.6))
                    ],
                  );
                } else {
                  return child!;
                }
              },
              child: Container(
                color: Colors.black,
                child: Image.file(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  _thumbFile!,
                  fit: BoxFit.contain,
                ),
              ),
            )
          : Container(
              color: Colors.grey,
            ),
    );
  }

  Widget _buildButton(double buttonSize) {
    if (_isPreviewReady) {
      return const SizedBox.shrink();
    }
    return Center(
      child: ValueListenableBuilder<VideoBubbleStatus>(
        valueListenable: status,
        builder: (context, status, child) {
          switch (status) {
            case VideoBubbleStatus.ready:
              return CupertinoButton(
                padding: EdgeInsets.zero,
                color: Colors.white,
                borderRadius: BorderRadius.circular(buttonSize),
                onPressed: _fetchFile,
                child: Icon(Icons.play_arrow,
                    color: Colors.grey, size: buttonSize),
              );
            case VideoBubbleStatus.loading:
              return ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (context, p, _) {
                  final progress = p < 0.1 ? 0.1 : p;
                  return Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: CircularProgressIndicator(
                      value: progress,
                    ),
                  );
                },
              );
            case VideoBubbleStatus.error:
              return Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(buttonSize / 2),
                    color: Colors.white),
                child: Icon(Icons.error_outline,
                    size: buttonSize / 1.2, color: AppColors.errorRed),
              );
          }
        },
      ),
    );
  }

  void _fetchThumb() async {
    final thumb = await VideoThumbHandler().readOrFetch(widget.chatMsgM);
    if (thumb != null) {
      setState(() {
        _thumbFile = thumb;
      });
    }
  }

  void _fetchFile() async {
    try {
      File? file = await FileHandler.singleton.getLocalFile(widget.chatMsgM);

      if (file == null) {
        status.value = VideoBubbleStatus.loading;
        progress.value = 0;
        file = await FileHandler.singleton.getFile(widget.chatMsgM,
            (progress, total) {
          this.progress.value = progress / total;
        });
      }

      if (file == null) {
        status.value = VideoBubbleStatus.error;
        return;
      }

      _videoFile = file;
      _pushToVideoPage(file);
    } catch (e) {
      App.logger.severe(e);
    }
    status.value = VideoBubbleStatus.ready;
  }

  void _onActiveChanged() {
    if (!mounted) {
      return;
    }
    final isActive = widget.previewCoordinator?.activeLocalMid.value == localMid;
    if (isActive) {
      _startPreview();
    } else {
      _pausePreview();
    }
  }

  void _onChatVideoAutoplayChanged() {
    if (!globals.chatVideoAutoplay.value) {
      _disposeInlinePreview();
    }
  }

  Future<void> _disposeInlinePreview() async {
    await _previewController?.pause();
    await _previewController?.dispose();
    _previewController = null;
    _isPreviewReady = false;
    _isPreviewLoading = false;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _startPreview() async {
    if (!globals.chatVideoAutoplay.value) {
      return;
    }
    if (_isPreviewLoading) {
      return;
    }
    if (_previewController != null) {
      await _previewController!.play();
      return;
    }
    _isPreviewLoading = true;
    try {
      File? file = _videoFile;
      file ??= await FileHandler.singleton.getLocalFile(widget.chatMsgM);
      if (file == null) {
        file = await FileHandler.singleton.getFile(widget.chatMsgM, (_, __) {});
      }
      if (!mounted || file == null) {
        return;
      }
      _videoFile = file;
      final controller = VideoPlayerController.file(file);
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _previewController = controller;
      _isPreviewReady = true;
      setState(() {});
      await _previewController?.play();
    } catch (e) {
      App.logger.severe(e);
    } finally {
      _isPreviewLoading = false;
    }
  }

  Future<void> _pausePreview() async {
    if (_previewController == null) {
      return;
    }
    await _previewController?.pause();
  }

  void _pushToVideoPage(File? file) async {
    if (file == null) {
      return;
    }

    final VideoPlayerController videoPlayerController =
        VideoPlayerController.file(file);
    final autoPlay = globals.chatVideoAutoplay.value;
    await videoPlayerController.initialize().then((value) {
      final ChewieController chewieController = ChewieController(
          videoPlayerController: videoPlayerController,
          autoPlay: autoPlay,
          looping: false);

      Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => VideoPage(chewieController, file)));
    });
  }

  @override
  String get localMid => widget.chatMsgM.localMid;

  @override
  double? distanceToViewportCenter({
    required double viewportTop,
    required double viewportBottom,
    required double viewportCenter,
  }) {
    final render = context.findRenderObject();
    if (render is! RenderBox || !render.hasSize) {
      return null;
    }
    final topLeft = render.localToGlobal(Offset.zero);
    final itemTop = topLeft.dy;
    final itemBottom = itemTop + render.size.height;
    if (itemBottom <= viewportTop || itemTop >= viewportBottom) {
      return null;
    }
    final itemCenter = itemTop + render.size.height / 2;
    return (itemCenter - viewportCenter).abs();
  }
}

enum VideoBubbleStatus {
  /// initial status, file needs to be fetched or has been fetched and is ready
  /// to be played.
  ready,
  loading,
  error
}
