import 'package:material_ui/material_ui.dart';

/// Fires [onEndReached] once each time the vertical list enters the tail zone.
///
/// Scroll notifications are delivered many times per frame. Loading from every
/// notification duplicates page requests, so this arms again only after the
/// item count changes or the user scrolls away from the tail.
class EndOfListListener extends StatefulWidget {
  const EndOfListListener({
    super.key,
    required this.itemCount,
    required this.onEndReached,
    required this.child,
  });

  final int itemCount;
  final VoidCallback? onEndReached;
  final Widget child;

  @override
  State<EndOfListListener> createState() => _EndOfListListenerState();
}

class _EndOfListListenerState extends State<EndOfListListener> {
  var _armed = true;

  @override
  void didUpdateWidget(EndOfListListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemCount != oldWidget.itemCount) {
      _armed = true;
    }
  }

  bool _onNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }

    final metrics = notification.metrics;
    final nearEnd =
        metrics.maxScrollExtent > 0 && metrics.extentAfter < 480;
    if (!nearEnd) {
      _armed = true;
      return false;
    }

    final callback = widget.onEndReached;
    if (!_armed || callback == null) return false;
    if (notification is! ScrollUpdateNotification &&
        notification is! ScrollMetricsNotification) {
      return false;
    }

    _armed = false;
    // Notifications can arrive during layout. Defer so the page load does not
    // mark the tree dirty mid-frame, and so a burst of notifications collapses
    // into a single request.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onEndReached?.call();
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: widget.child,
    );
  }
}
