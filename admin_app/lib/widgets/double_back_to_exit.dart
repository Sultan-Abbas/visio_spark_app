import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'common.dart';

const _window = Duration(seconds: 2);

/// Closes the app only when Back is pressed twice in quick succession.
class DoubleBackToExit extends StatefulWidget {
  const DoubleBackToExit({super.key, required this.child});

  final Widget child;

  @override
  State<DoubleBackToExit> createState() => _DoubleBackToExitState();
}

class _DoubleBackToExitState extends State<DoubleBackToExit> {
  DateTime? _lastBack;

  void _onBack() {
    final now = DateTime.now();
    if (_lastBack != null && now.difference(_lastBack!) < _window) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    showMessage(context, 'Press back again to exit', duration: _window);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _onBack();
    },
    child: widget.child,
  );
}
