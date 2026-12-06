import 'package:flutter/material.dart';
import 'package:vkhgaruda/sangeet_seva/event_list.dart';
import 'package:vkhpackages/vkhpackages.dart';

class EventListPage extends StatelessWidget {
  final String title;

  const EventListPage({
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

            // event list
            EventList(eventLstType: "ByDate"),

            SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
