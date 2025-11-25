import 'package:flutter/material.dart';

/// Universal SafeArea wrapper for all pages
class SafeAreaWrapper extends StatelessWidget {
  final Widget child;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;

  const SafeAreaWrapper({
    Key? key,
    required this.child,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: child,
    );
  }
}

/// Mixin to easily add SafeArea to any page
mixin SafeAreaMixin<T extends StatefulWidget> on State<T> {
  Widget wrapWithSafeArea(Widget child) {
    return SafeArea(child: child);
  }
}