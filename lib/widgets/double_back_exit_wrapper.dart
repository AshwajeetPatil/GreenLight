import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/localization/app_strings.dart';

/// Intercepts Android Back on root screens (such as HomePage or root Auth
/// screens): closes an open Drawer first, pops if another route is beneath,
/// otherwise requires a second back press within 2 seconds to exit.
class DoubleBackExitWrapper extends StatefulWidget {
  final Widget child;
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const DoubleBackExitWrapper({
    super.key,
    required this.child,
    this.scaffoldKey,
  });

  @override
  State<DoubleBackExitWrapper> createState() => _DoubleBackExitWrapperState();
}

class _DoubleBackExitWrapperState extends State<DoubleBackExitWrapper> {
  DateTime? _lastBackPressed;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final scaffoldState = widget.scaffoldKey?.currentState;
        if (scaffoldState != null && scaffoldState.isDrawerOpen) {
          scaffoldState.closeDrawer();
          return;
        }

        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
          return;
        }

        final now = DateTime.now();
        if (_lastBackPressed == null ||
            now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
          _lastBackPressed = now;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(AppStrings.tr('press_back_again_exit')),
                duration: const Duration(seconds: 2),
              ),
            );
          return;
        }

        SystemNavigator.pop();
      },
      child: widget.child,
    );
  }
}
