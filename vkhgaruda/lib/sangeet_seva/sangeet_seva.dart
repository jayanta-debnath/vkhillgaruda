import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/event_list_page.dart';
import 'package:vkhgaruda/sangeet_seva/profile_details.dart';
import 'package:vkhgaruda/sangeet_seva/profile_list.dart';
import 'package:vkhgaruda/sangeet_seva/sswelcome.dart';
import 'package:vkhpackages/vkhpackages.dart';

class SangeetSeva extends StatefulWidget {
  final String title;
  final String? splashImage;
  final ThemeData? theme;

  const SangeetSeva({
    super.key,
    required this.title,
    this.splashImage,
    this.theme,
  });

  @override
  // ignore: library_private_types_in_public_api
  _SangeetSevaState createState() => _SangeetSevaState();
}

class _SangeetSevaState extends State<SangeetSeva> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final rootContext = context;
    final canPopRoot = Navigator.of(rootContext).canPop();

    return Theme(
      data: widget.theme ?? themeSangeetSeva,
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
              builder: (context) => _SangeetSevaBody(
                title: widget.title,
                splashImage: widget.splashImage,
                onRootBack:
                    canPopRoot ? () => Navigator.of(rootContext).pop() : null,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SangeetSevaBody extends StatefulWidget {
  final String title;
  final String? splashImage;
  final VoidCallback? onRootBack;

  const _SangeetSevaBody({
    required this.title,
    this.splashImage,
    this.onRootBack,
  });

  @override
  _SangeetSevaBodyState createState() => _SangeetSevaBodyState();
}

class _SangeetSevaBodyState extends State<_SangeetSevaBody> {
  // global keys

  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;

  // lists

  // controllers, listeners and focus nodes
  List<StreamSubscription<DatabaseEvent>> _listeners = [];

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

    refresh();
  }

  @override
  dispose() {
    // clear all lists

    // clear all controllers and focus nodes
    for (var element in _listeners) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: widget.onRootBack != null
                ? BackButton(onPressed: widget.onRootBack)
                : null,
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
                            context: context, child: SSWelcome()),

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
                                          text: "Add new profile",
                                          halfWidth: true,
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ProfileDetails(
                                                  title: "Add new profile",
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
                                        text: "View all profiles",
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
                                        text: "Add new event",
                                        onPressed: () {
                                          // Navigator.push(
                                          //   context,
                                          //   MaterialPageRoute(
                                          //     builder: (context) => ProfileList(
                                          //       title: 'Performer Profiles',
                                          //       icon: widget.splashImage,
                                          //     ),
                                          //   ),
                                          // );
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
                                              title: "List of events",
                                            ),
                                          ),
                                        );
                                      },
                                      text: "View all events",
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
            image: widget.splashImage ??
                "assets/images/Logo/KrishnaLilaPark_circle.png",
          ),
      ],
    );
  }
}
