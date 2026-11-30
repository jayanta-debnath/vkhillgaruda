import 'package:flutter/material.dart';

class TabSettings extends StatefulWidget {
  const TabSettings({super.key});

  @override
  State<TabSettings> createState() => TabSettingsState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<TabSettingsState> _keySummary = GlobalKey<TabSettingsState>();

class TabSettingsState extends State<TabSettings> {
  // scalers
  bool _isLoading = false;

  // lists
  final List<String> _events = [];

  // controllers, listeners and focus nodes

  @override
  void initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists
    _events.clear();

    // dispose all controllers

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    setState(() {
      _isLoading = false;
    });
  }

  Widget _createListTile(int index) {
    return Card();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: _isLoading
      ? const Center(child: CircularProgressIndicator())
      : RefreshIndicator(
        onRefresh: refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // leave some space on top
              const SizedBox(height: 10),

              // the actual list widgets
              ...List.generate(
                _events.length,
                (int index) => _createListTile(index),
              ),

              // leave some space at the bottom
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
