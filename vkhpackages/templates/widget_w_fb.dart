import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:firebase_database/firebase_database.dart';

class Summary extends StatefulWidget {
  const Summary({super.key});

  @override
  State<Summary> createState() => SummaryState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<SummaryState> _keySummary = GlobalKey<SummaryState>();

// make the class private if no GlobalKey is used
class SummaryState extends State<Summary> {
  final Lock _lock = Lock();
  List<StreamSubscription<DatabaseEvent>> _listeners = [];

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
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
