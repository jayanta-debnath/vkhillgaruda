import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';
import 'package:vkhpackages/vkhpackages.dart';

class NextEvent extends StatefulWidget {
  const NextEvent({super.key});

  @override
  State<NextEvent> createState() => NextEventState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<NextEventState> _keyNextEvent= GlobalKey<NextEventState>();

// make the class private if no GlobalKey is used
class NextEventState extends State<NextEvent> {
  // scalars
  bool _isLoading = true;
  EventRecord? _nextEvent;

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

    // your code here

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
    return (_nextEvent == null) ? Container() :
    (_isLoading ? CircularProgressIndicator() :
    // write your widget here
    Placeholder());
  }
}
