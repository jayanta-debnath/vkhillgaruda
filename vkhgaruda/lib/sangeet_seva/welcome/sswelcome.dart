import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/welcome/next_event.dart';
import 'package:vkhgaruda/sangeet_seva/welcome/pill_artists_events.dart';
import 'package:vkhpackages/vkhpackages.dart';

class SSWelcome extends StatefulWidget {
  final Function? onAuthComplete;

  const SSWelcome({super.key, this.onAuthComplete});

  @override
  State<SSWelcome> createState() => SSWelcomeState();
}

// hint: put the global key as a member of the calling class
// instantiate the class with a global key
// final GlobalKey<SSWelcomeState> _welcomeKey = GlobalKey<SSWelcomeState>();

class SSWelcomeState extends State<SSWelcome> {
  final Lock _lock = Lock();
  String _username = "";

  final GlobalKey<PillArtistsEventsState> _keyPillArtistsEvents =
      GlobalKey<PillArtistsEventsState>();
  final GlobalKey<NextEventState> _keyNextEvent = GlobalKey<NextEventState>();

  @override
  void initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists

    // dispose all controllers

    super.dispose();
  }

  Future<void> refresh() async {
    // perform async work here

    // get username from local storage
    await Utils().fetchUserBasics();

    await _lock.synchronized(() async {
      // perform sync work here

      setState(() {
        _username = Utils().getUsername();
      });
    });

    _keyPillArtistsEvents.currentState?.refresh();
    _keyNextEvent.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              // image
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/Logo/SangeetSeva.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Column(
                    children: [
                      // welcome text
                      Text(
                        'Welcome, ${_username.isEmpty ? 'Guest' : _username}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),

                      // app name
                      SizedBox(height: 8),
                      Text(
                        'Govinda Sangeet Seva',
                        style: TextStyle(
                          fontFamily: 'Pacifico',
                          fontSize: 18.0,
                          letterSpacing: 1.0,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),

                      // 'ISKCON Vaikuntha Hill'
                      Text(
                        'ISKCON Vaikuntha Hill',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // pill for number of artists and events
          SizedBox(
            height: 16,
          ),
          PillArtistsEvents(key: _keyPillArtistsEvents),

          // next event
          SizedBox(
            height: 8,
          ),
          // if (_nextEvent != null)
          NextEvent(key: _keyNextEvent),
        ],
      ),
    );
  }
}
