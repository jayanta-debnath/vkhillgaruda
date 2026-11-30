import 'package:flutter/material.dart';
import 'package:vkhpackages/vkhpackages.dart';

class TemplateStatelessPage extends StatelessWidget {
  final String title;

  const TemplateStatelessPage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: title,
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
          children: const [
            SizedBox(height: 10),
            // Place page content here
            SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
