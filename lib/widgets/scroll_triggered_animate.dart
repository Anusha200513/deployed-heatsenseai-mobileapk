import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Widget that triggers animations when it becomes visible during scroll
/// 
/// Uses a GlobalKey to detect when the widget enters the viewport
/// and triggers animations only at that point
class ScrollTriggeredAnimate extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double slideYBegin;
  final double slideYEnd;

  const ScrollTriggeredAnimate({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.slideYBegin = 0.2,
    this.slideYEnd = 0,
  });

  @override
  State<ScrollTriggeredAnimate> createState() => _ScrollTriggeredAnimateState();
}

class _ScrollTriggeredAnimateState extends State<ScrollTriggeredAnimate> {
  final GlobalKey _key = GlobalKey();
  bool _hasAnimated = false;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    // Use a post-frame callback to check initial visibility
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    if (_hasAnimated || !mounted) return;

    final RenderObject? renderObject = _key.currentContext?.findRenderObject();
    if (renderObject == null || !renderObject.attached) return;

    final RenderBox? renderBox = renderObject as RenderBox?;
    if (renderBox == null) return;

    try {
      final position = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;
      final screenHeight = MediaQuery.of(context).size.height;

      // Check if widget is in viewport (with some margin for early trigger)
      final isInViewport = position.dy < screenHeight + 200 && 
                          position.dy + size.height > -200;

      if (isInViewport && !_isVisible) {
        if (mounted) {
          setState(() {
            _isVisible = true;
            _hasAnimated = true;
          });
        }
      }
    } catch (e) {
      // If there's an error checking visibility, just show the widget
      if (mounted && !_isVisible) {
        setState(() {
          _isVisible = true;
          _hasAnimated = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (!_hasAnimated) {
          _checkVisibility();
        }
        return false;
      },
      child: Container(
        key: _key,
        child: _isVisible
            ? widget.child
                .animate()
                .fadeIn(
                  duration: widget.duration,
                  delay: widget.delay,
                )
                .slideY(
                  begin: widget.slideYBegin,
                  end: widget.slideYEnd,
                  duration: widget.duration,
                  delay: widget.delay,
                )
            : Opacity(
                opacity: 0,
                child: widget.child,
              ),
      ),
    );
  }
}

