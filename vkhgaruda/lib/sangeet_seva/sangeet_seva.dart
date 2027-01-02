import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/data_cacher.dart';
import 'package:vkhgaruda/sangeet_seva/event_list_page.dart';
import 'package:vkhgaruda/sangeet_seva/profile_details.dart';
import 'package:vkhgaruda/sangeet_seva/profile_list.dart';
import 'package:vkhgaruda/sangeet_seva/welcome/sswelcome.dart';
import 'package:vkhpackages/vkhpackages.dart';

class SangeetSeva extends StatefulWidget {
  final String title;
  final String? splashImage;

  const SangeetSeva({super.key, required this.title, this.splashImage});

  @override
  // ignore: library_private_types_in_public_api
  _SangeetSevaState createState() => _SangeetSevaState();
}

class _SangeetSevaState extends State<SangeetSeva> {
  // global keys
  final GlobalKey<SSWelcomeState> _welcomeKey = GlobalKey<SSWelcomeState>();

  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;

  // lists

  // controllers, listeners and focus nodes
  final List<StreamSubscription<DatabaseEvent>> _listeners = [];
  final List<StreamSubscription<DatabaseEvent>> _listenersDataCacher = [];

  @override
  initState() {
    super.initState();

    // initialize some firebase elements
    String artpath = "${Const().dbrootSangeetSeva}/Misc/CntArtists";
    FB().getValue(path: artpath).then((value) {
      if (value == null || value is! num) {
        FB().setValue(path: artpath, value: 0);
      }
    });

    String evpath = "${Const().dbrootSangeetSeva}/Misc/CntEvents";
    FB().getValue(path: evpath).then((value) {
      if (value == null || value is! num) {
        FB().setValue(path: evpath, value: 0);
      }
    });

    // cache firebase data
    for (var element in _listenersDataCacher) {
      element.cancel();
    }
    _listenersDataCacher.clear();
    DataCacher().run().then((listeners) {
      _listenersDataCacher.addAll(listeners);
    });

    refresh();
  }

  @override
  dispose() {
    // clear all lists

    // clear all controllers and focus nodes
    for (var element in _listeners) {
      element.cancel();
    }
    for (var element in _listenersDataCacher) {
      element.cancel();
    }

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    // access control

    // perform async operations here

    await _lock.synchronized(() async {
      // fetch form values

      // refresh all child widgets

      // perform sync operations here
    });

    // perform any remaining async operations here

    setState(() {
      _isLoading = false;
    });

    _welcomeKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [],
          ),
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

                      Column(children: [
                        // your widgets here

                        // welcome banner
                        Widgets().createTopLevelCard(
                            context: context,
                            child: SSWelcome(key: _welcomeKey)),

                        Widgets().createTopLevelCard(
                            context: context,
                            child: Center(
                                child: Column(children: [
                              // new profile
                              Row(
                                mainAxisAlignment: MainAxisAlignment
                                    .spaceEvenly, // Uniform gaps everywhere
                                crossAxisAlignment: CrossAxisAlignment
                                    .center, // Aligns items vertically
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Stack(children: [
                                      Widgets().createImageButton(
                                          context: context,
                                          image:
                                              "assets/images/SangeetSeva/AddRequest.png",
                                          text: "Add new performer",
                                          halfWidth: true,
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ProfileDetails(
                                                  title: "Add new performer",
                                                ),
                                              ),
                                            );
                                          }),
                                    ]),
                                  ),

                                  // registered users
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Stack(children: [
                                      Widgets().createImageButton(
                                        context: context,
                                        image:
                                            "assets/images/SangeetSeva/ViewProfiles.png",
                                        text: "View all performers",
                                        halfWidth: true,
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => ProfileList(
                                                title: 'Performer Profiles',
                                                icon: widget.splashImage,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ]),
                                  ),
                                ],
                              ),

                              // add new event
                              Row(
                                mainAxisAlignment: MainAxisAlignment
                                    .spaceEvenly, // Uniform gaps everywhere
                                crossAxisAlignment: CrossAxisAlignment
                                    .center, // Aligns items vertically
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Stack(children: [
                                      Widgets().createImageButton(
                                        context: context,
                                        image:
                                            "assets/images/SangeetSeva/AddEvent.png",
                                        halfWidth: true,
                                        text: "Add new concert",
                                        onPressed: () async {
                                          if (context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ProfileList(
                                                  title: 'Select performer',
                                                  icon: widget.splashImage,
                                                  addEvent: true,
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ]),
                                  ),

                                  // view registered events
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Widgets().createImageButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => EventListPage(
                                              title: "List of concerts",
                                            ),
                                          ),
                                        );
                                      },
                                      text: "View all concerts",
                                      image:
                                          "assets/images/SangeetSeva/RegisteredEvents.png",
                                      context: context,
                                      halfWidth: true,
                                    ),
                                  ),
                                ],
                              ),
                            ])))
                      ]),

                      // leave some space at bottom
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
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
