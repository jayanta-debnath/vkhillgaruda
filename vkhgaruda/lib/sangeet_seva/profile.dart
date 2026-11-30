import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:synchronized/synchronized.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';
import 'package:vkhgaruda/sangeet_seva/event_list.dart';
import 'package:vkhgaruda/sangeet_seva/profile_details.dart';
import 'package:vkhpackages/vkhpackages.dart';

class Profile extends StatefulWidget {
  final String title;
  final String? splashImage;
  final PerformerProfile
      profile; // this page is not expected to update profile info

  const Profile(
      {super.key,
      required this.title,
      this.splashImage,
      required this.profile});

  @override
  // ignore: library_private_types_in_public_api
  _ProfileState createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;
  final GlobalKey<EventListState> _keyEventList = GlobalKey<EventListState>();

  // lists

  // controllers, listeners and focus nodes
  List<StreamSubscription<DatabaseEvent>> _listeners = [];

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists and maps

    // dispose all controllers and focus nodes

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

    // access control

    await _lock.synchronized(() async {
      // your code here

      // read database and populate data
      String dbdate = DateFormat("yyyy-MM-dd").format(DateTime.now());
      String dbpath = "${Const().dbrootGaruda}/Deepotsava/Sales/$dbdate";

      // listen for database events
      _addListeners(dbpath);
    });

    setState(() {
      _isLoading = false;
    });

    // refresh all child widgets
    _keyEventList.currentState?.refresh();
  }

  void _addData(Map data) {
    setState(() {});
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
          _addData(data);
        },

        // edit
        edit: () {
          refresh();
        },

        // delete
        delete: (data) async {
          _deleteData(data);
        },

        // get listeners
        getListeners: (listeners) {
          _listeners = listeners;
        },
      ),
    );
  }

  void _deleteData(Map data) {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ResponsiveScaffold(
          // title
          title: widget.title,

          // toolbar icons
          toolbarActions: [
            // ResponsiveToolbarAction(
            //   icon: const Icon(Icons.playlist_add),
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => Placeholder()),
            //     );
            //   },
            // ),
          ],

          // body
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

                      // profile image
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Theme.of(context).primaryColor),
                          ),
                          child: (widget.profile.profilePicUrl == null ||
                                  widget.profile.profilePicUrl!.isEmpty)
                              ? Center(child: Text("Profile image not set"))
                              : ClipRRect(
                                  child: GestureDetector(
                                    child: Image.network(
                                      widget.profile.profilePicUrl!,
                                      fit: BoxFit.cover,
                                      width: 200,
                                      height: 200,
                                    ),
                                  ),
                                ),
                        ),
                      ),

                      // buttons below profile image
                      Container(
                        width: 200,
                        height: 50,
                        decoration: BoxDecoration(
                            border: Border(
                                bottom: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                ),
                                left: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                ),
                                right: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                ))),
                        child: Row(
                          children: [
                            // call button
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                height: 50,
                                child: Container(
                                  decoration: BoxDecoration(
                                      border: Border(
                                          right: BorderSide(
                                    color: Theme.of(context).primaryColor,
                                  ))),
                                  child: IconButton(
                                      onPressed: () {
                                        launchUrl(
                                          Uri(
                                              scheme: 'tel',
                                              path: widget.profile.mobile),
                                          mode: LaunchMode.externalApplication,
                                        );
                                      },
                                      icon: Icon(Icons.phone)),
                                ),
                              ),
                            ),

                            // message button
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                height: 50,
                                child: Container(
                                  decoration: BoxDecoration(
                                      border: Border(
                                          right: BorderSide(
                                    color: Theme.of(context).primaryColor,
                                  ))),
                                  child: IconButton(
                                      onPressed: () {
                                        Utils().sendWhatsAppOrMessage(
                                            widget.profile.mobile, "");
                                      },
                                      icon: Icon(Icons.message)),
                                ),
                              ),
                            ),

                            // info button
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                height: 50,
                                child: IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProfileDetails(
                                            title: widget.profile.name,
                                            oldUserDetails: widget.profile,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: Icon(Icons.info)),
                              ),
                            )
                          ],
                        ),
                      ),

                      // banner for list of events
                      SizedBox(
                        height: 20,
                      ),
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text("List of events",
                              style:
                                  Theme.of(context).textTheme.headlineMedium)),
                      Divider(),

                      // list of events
                      EventList(
                          key: _keyEventList,
                          profile: widget.profile,
                          eventLstType: "ByMobile",
                          startDate: DateTime.now()),

                      // leave some space at bottom
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_isLoading) LoadingOverlay(image: widget.splashImage),
      ],
    );
  }
}
