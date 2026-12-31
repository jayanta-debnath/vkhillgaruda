import 'dart:async';

import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/event_list.dart';
import 'package:vkhgaruda/sangeet_seva/profile_list.dart';
import 'package:vkhpackages/vkhpackages.dart';

class EventListPage extends StatefulWidget {
  final String title;
  final String? splashImage;

  const EventListPage({super.key, required this.title, this.splashImage});

  @override
  // ignore: library_private_types_in_public_api
  _EventListPageState createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  // global keys
  final GlobalKey<EventListState> _keyEventList = GlobalKey<EventListState>();

  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;

  // lists

  // controllers, listeners and focus nodes

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists and maps

    // dispose all controllers and focus nodes

    // listeners

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    // access control

    await _lock.synchronized(() async {
      // your code here
    });

    setState(() {
      _isLoading = false;
    });

    // refresh all child widgets
    _keyEventList.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ResponsiveScaffold(
          // title
          title: widget.title,

          // toolbar icons
          toolbarActions: [
            // ResponsiveToolbarAction(
            //   icon: Icon(Icons.refresh),
            // ),
          ],

          // body
          body: RefreshIndicator(
            onRefresh: refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Column(
                    children: [
                      // leave some space at top
                      SizedBox(height: 10),

                      // your widgets here
                      EventList(key: _keyEventList, eventLstType: "ByDate"),

                      // leave some space at bottom
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // add button
          floatingActionButton: FloatingActionButton(
              child: Icon(Icons.add),
              onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileList(
                        title: 'Select performer',
                        icon: widget.splashImage,
                        addEvent: true,
                      ),
                    ),
                  )),
        ),

        // circular progress indicator
        if (_isLoading)
          LoadingOverlay(
              image:
                  widget.splashImage ?? 'assets/images/Logo/SangeetSeva.png'),
      ],
    );
  }
}
