import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';
import 'package:vkhgaruda/sangeet_seva/event_details.dart';
import 'package:vkhgaruda/sangeet_seva/ssutils.dart';
import 'package:vkhpackages/vkhpackages.dart';

class NextEvent extends StatefulWidget {
  const NextEvent({super.key});

  @override
  State<NextEvent> createState() => NextEventState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<NextEventState> _keyNextEvent = GlobalKey<NextEventState>();

// make the class private if no GlobalKey is used
class NextEventState extends State<NextEvent> {
  // scalars
  String? _eventDate;
  String? _eventTime;
  String? _eventPath;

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
    // read db and update state
    String dbpath = "${Const().dbrootSangeetSeva}/EventsByDate";
    FB()
        .getDataForFirstDateInRange(
            path: dbpath,
            startDate: DateTime.now(),
            endDate: DateTime(DateTime.now().year, DateTime.now().month + 2, 0))
        .then(
      (value) {
        if (value != null) {
          List listRaw = value as List;
          if (listRaw.isNotEmpty) {
            Map elem = listRaw[0] as Map;
            _eventPath = elem['path'];

            List<String> strings = _eventPath!.split('/');
            String timStr = strings.last;
            String datStr =
                strings.length >= 2 ? strings[strings.length - 2] : '';

            setState(() {
              _eventDate =
                  DateFormat("EEE, d MMM, yyyy").format(DateTime.parse(datStr));
              _eventTime = timStr.replaceFirst('_', ":");
            });
          }
        }
      },
    );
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

  Future<void> _gotoEventDetails() async {
    if (_eventPath != null) {
      Map<String, dynamic>? event =
          await SSUtils().getEventDetails(_eventPath!);

      if (event != null) {
        PerformerProfile? profile =
            await SSUtils().getPerformerProfile(event['mainPerformer']);

        if (profile != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EventDetails(
                title: "Event details",
                profile: profile,
                eventStart: DateTime.parse(event['eventStart']),
                eventEnd: DateTime.parse(event['eventEnd']),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return (_eventDate == null || _eventTime == null)
        ? Container()
        : TextButton(
            onPressed: () => _gotoEventDetails(),
            child: Text("Next concert: $_eventDate - $_eventTime"));
  }
}
