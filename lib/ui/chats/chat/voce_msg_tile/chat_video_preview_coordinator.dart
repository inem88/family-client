import 'package:flutter/foundation.dart';

abstract class ChatVideoPreviewTarget {
  String get localMid;

  /// Returns distance to viewport center for visible targets only.
  double? distanceToViewportCenter({
    required double viewportTop,
    required double viewportBottom,
    required double viewportCenter,
  });
}

class ChatVideoPreviewCoordinator {
  final ValueNotifier<String?> activeLocalMid = ValueNotifier(null);
  final Set<ChatVideoPreviewTarget> _targets = <ChatVideoPreviewTarget>{};

  void registerTarget(ChatVideoPreviewTarget target) {
    _targets.add(target);
  }

  void unregisterTarget(ChatVideoPreviewTarget target) {
    _targets.remove(target);
    if (activeLocalMid.value == target.localMid) {
      activeLocalMid.value = null;
    }
  }

  void recomputeActive({
    required double viewportTop,
    required double viewportBottom,
  }) {
    final viewportCenter = (viewportTop + viewportBottom) / 2;
    ChatVideoPreviewTarget? bestTarget;
    double? bestDistance;

    for (final target in _targets) {
      final distance = target.distanceToViewportCenter(
        viewportTop: viewportTop,
        viewportBottom: viewportBottom,
        viewportCenter: viewportCenter,
      );
      if (distance == null) {
        continue;
      }
      if (bestDistance == null || distance < bestDistance) {
        bestDistance = distance;
        bestTarget = target;
      }
    }

    final next = bestTarget?.localMid;
    if (activeLocalMid.value != next) {
      activeLocalMid.value = next;
    }
  }

  void dispose() {
    _targets.clear();
    activeLocalMid.dispose();
  }
}
