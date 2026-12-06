import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';
import 'package:vkhpackages/vkhpackages.dart';
import 'package:package_info_plus/package_info_plus.dart';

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
  int? _numArtists;
  int? _numEvents;
  EventRecord? _nextEvent;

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
      _numArtists = null;
      _numEvents = null;
      _nextEvent = null;

      setState(() {
        _username = Utils().getUsername();
      });
    });
  }

  Widget _createPillNumArtistsEvents(BuildContext context) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceEvenly, // Uniform gaps everywhere
      crossAxisAlignment: CrossAxisAlignment.center, // Aligns items vertically
      children: [
        // number of artists
        Expanded(
          child: Container(
            decoration: BoxDecoration(
                color: Color.fromARGB(255, 19, 78, 82),
                border: Border(left: BorderSide.none, right: BorderSide.none),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12))),
            child: Center(
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.center, // Uniform gaps everywhere
                crossAxisAlignment:
                    CrossAxisAlignment.center, // Aligns items vertically
                children: [
                  Icon(
                    Icons.mic,
                    size: 16,
                    color: Color.fromARGB(255, 253, 248, 242),
                  ),
                  Text('Artists: $_numArtists',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(color: Color.fromARGB(255, 253, 248, 242))),
                ],
              ),
            ),
          ),
        ),

        // number of events
        Expanded(
          child: Container(
            decoration: BoxDecoration(
                color: Color.fromARGB(255, 166, 114, 14),
                border: Border(right: BorderSide.none, left: BorderSide.none),
                borderRadius: BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12))),
            child: Center(
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.center, // Uniform gaps everywhere
                crossAxisAlignment:
                    CrossAxisAlignment.center, // Aligns items vertically
                children: [
                  Icon(
                    Icons.calendar_month,
                    size: 16,
                    color: Color.fromARGB(255, 255, 251, 245),
                  ),
                  Text('Concerts: $_numEvents',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(color: Color.fromARGB(255, 255, 251, 245))),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _createTileNextEvent(BuildContext context) {
    return Container();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // image
          Container(
            height: 200,
            width: 200,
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

          // all text
          SizedBox(height: 16),
          Text('Welcome, ${_username.isEmpty ? 'Guest' : _username}',
              style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: 8),
          Text(
            'Govinda Sangeet Seva',
            style: TextStyle(
              fontFamily: 'Pacifico',
              fontSize: 24.0,
              letterSpacing: 2.0,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(
            'ISKCON Vaikuntha Hill',
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          // pill for number of artists and events
          SizedBox(
            height: 8,
          ),
          if (_numArtists != null && _numEvents != null)
            _createPillNumArtistsEvents(context),

          // next event
          SizedBox(
            height: 8,
          ),
          // if (_nextEvent != null)
          _createTileNextEvent(context),
        ],
      ),
    );
  }
}
