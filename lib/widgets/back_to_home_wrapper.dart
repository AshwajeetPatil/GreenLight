import 'package:flutter/material.dart';

import '../pages/home/home_page.dart';

/// Ensures pressing Android Back on non-Home top-level screens closes an open
/// Drawer first, pops normally when a route exists underneath, or smoothly
/// navigates back to [HomePage] instead of exiting the app.
class BackToHomeWrapper extends StatelessWidget {
  final Widget child;
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const BackToHomeWrapper({
    super.key,
    required this.child,
    this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final scaffoldState = scaffoldKey?.currentState;
        if (scaffoldState != null && scaffoldState.isDrawerOpen) {
          scaffoldState.closeDrawer();
          return;
        }

        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          navigator.pushReplacement(
            PageRouteBuilder(
              pageBuilder: (_, _, _) => const HomePage(),
              transitionDuration: Duration.zero,
            ),
          );
        }
      },
      child: child,
    );
  }
}
