import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';

class PillArtistsEvents extends StatefulWidget {
  const PillArtistsEvents({super.key});

  @override
  State<PillArtistsEvents> createState() => _PillArtistsEventsState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<_PillArtistsEventsState> _keySummary = GlobalKey<_PillArtistsEventsState>();

// make the class private if no GlobalKey is used
class _PillArtistsEventsState extends State<PillArtistsEvents> {
  final Lock _lock = Lock();
  int? _numArtists;
  int? _numEvents;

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
    await _lock.synchronized(() async {
      // perform your work here
      _numArtists = null;
      _numEvents = null;

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return (_numArtists == null || _numEvents == null)
        ? Container()
        : Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceEvenly, // Uniform gaps everywhere
            crossAxisAlignment:
                CrossAxisAlignment.center, // Aligns items vertically
            children: [
              // number of artists
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                      color: Color.fromARGB(255, 19, 78, 82),
                      border:
                          Border(left: BorderSide.none, right: BorderSide.none),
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
                                .copyWith(
                                    color: Color.fromARGB(255, 253, 248, 242))),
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
                      border:
                          Border(right: BorderSide.none, left: BorderSide.none),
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
                                .copyWith(
                                    color: Color.fromARGB(255, 255, 251, 245))),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
  }
}
