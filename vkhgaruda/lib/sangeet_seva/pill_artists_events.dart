import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:vkhpackages/vkhpackages.dart';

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
  // scalars
  int? _numArtists;
  int? _numEvents;
  bool _isLoading = true;

  // controllers, listeners and focus nodes
  List<StreamSubscription<DatabaseEvent>> _listeners = [];

  @override
  void initState() {
    super.initState();

    // listen for database events
    String dbpath = "${Const().dbrootSangeetSeva}/Misc";
    _addListeners(dbpath);

    refresh();
  }

  @override
  dispose() {
    // clear all lists

    // dispose all controllers

    // listeners
    for (var listener in _listeners) {
      listener.cancel();
    }

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    String artpath = "${Const().dbrootSangeetSeva}/Misc/CntArtists";
    FB().getValue(path: artpath).then((value) {
      if (value != null && value is num) {
        _numArtists = value as int;
        setState(() {});
      }
    });

    String evtpath = "${Const().dbrootSangeetSeva}/Misc/CntEvents";
    FB().getValue(path: evtpath).then((value) {
      if (value != null && value is num) {
        _numEvents = value as int;
        setState(() {});
      }
    });

    setState(() {
      _isLoading = false;
    });
  }

  void _addListeners(String dbpath) {
    for (var listener in _listeners) {
      listener.cancel();
    }
    FB().listenForChange(
      dbpath,
      FBCallbacks(
        // add
        add: (data) {
          // _addData(data);
        },

        // edit
        edit: () {
          refresh();
        },

        // delete
        delete: (data) async {
          // _deleteData(data);
        },

        // get listeners
        getListeners: (listeners) {
          _listeners = listeners;
        },
      ),
    );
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.mic,
                          size: 16,
                          color: Color.fromARGB(255, 253, 248, 242),
                        ),
                        SizedBox(
                          width: 1,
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_month,
                          size: 16,
                          color: Color.fromARGB(255, 255, 251, 245),
                        ),
                        SizedBox(
                          width: 1,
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
