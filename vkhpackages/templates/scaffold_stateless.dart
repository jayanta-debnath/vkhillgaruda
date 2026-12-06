import 'package:flutter/material.dart';
import 'package:vkhpackages/vkhpackages.dart';

class TemplateStatelessPage extends StatelessWidget {
  final String title;
  // In a StatefulWidget (e.g. SangeetSeva), keep _navigatorKey in the State class.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  TemplateStatelessPage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final rootContext = context;

    return Theme(
      data: themeSangeetSeva,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          final nav = _navigatorKey.currentState;
          if (nav != null && nav.canPop()) {
            nav.pop();
          } else if (Navigator.of(rootContext).canPop()) {
            Navigator.of(rootContext).pop();
          }
        },
        child: Navigator(
          key: _navigatorKey,
          onGenerateRoute: (settings) {
            return MaterialPageRoute(
              builder: (context) => ResponsiveScaffold(
                title: title,
                leading: Navigator.of(rootContext).canPop()
                    ? BackButton(
                        onPressed: () => Navigator.of(rootContext).pop(),
                      )
                    : null,
                toolbarActions: [
                  // Add toolbar actions here when needed, e.g.:
                  // ResponsiveToolbarAction(
                  //   icon: const Icon(Icons.info_outline),
                  //   onPressed: () {},
                  // ),
                ],
                body: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      // Any sub-page pushed with Navigator.push(context, ...)
                      // uses the nested Navigator and inherits themeSangeetSeva.
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ResponsiveScaffold(
                                title: 'Sub Page',
                                body: const Center(
                                  child: Text('Inherits themeSangeetSeva'),
                                ),
                              ),
                            ),
                          );
                        },
                        child: const Text('Open Sub Page'),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
