import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:synchronized/synchronized.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';
import 'package:vkhgaruda/sangeet_seva/event_details.dart';
import 'package:vkhgaruda/sangeet_seva/event_list.dart';
import 'package:vkhgaruda/sangeet_seva/profile_details.dart';
import 'package:vkhgaruda/sangeet_seva/ssutils.dart';
import 'package:vkhpackages/vkhpackages.dart';

class Profile extends StatefulWidget {
  final String title;
  final String? splashImage;
  final PerformerProfileMini
      profile; // this page is not expected to update profile info
  final bool? addEvent;

  const Profile(
      {super.key,
      required this.title,
      this.splashImage,
      required this.profile,
      this.addEvent});

  @override
  // ignore: library_private_types_in_public_api
  _ProfileState createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;
  bool _isAdmin = false;
  PerformerProfile? _profile;

  // lists

  // controllers, listeners and focus nodes
  List<StreamSubscription<DatabaseEvent>> _listeners = [];
  final GlobalKey<EventListState> _keyEventList = GlobalKey<EventListState>();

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
    _isAdmin = await Utils().isAdmin();

    await _lock.synchronized(() async {
      // your code here
      _profile = await SSUtils().getPerformerProfileById(widget.profile.id);
    });

    if (widget.addEvent == true) {
      _onAddNewEvent();
    }

    setState(() {
      _isLoading = false;
    });

    // refresh all child widgets
    _keyEventList.currentState?.refresh();
  }

  Widget _createProfileHeader(BuildContext context) {
    return Widgets().createTopLevelCard(
      context: context,
      child: Column(
        children: [
          if (_profile != null)
            ListTileCompact(
              leading: (_profile!.profilePicUrl == null ||
                      _profile!.profilePicUrl!.isEmpty)
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(right: 4.0),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(_profile!.profilePicUrl!),
                        backgroundColor: Colors.grey[300],
                      ),
                    ),
              title: Text(widget.profile.name),
              subtitle:
                  Text("ID: ${widget.profile.id.toString().padLeft(4, '0')}"),
              infotext: _profile!.exps == null
                  ? null
                  : Widgets().createResponsiveRow(
                      context,
                      List.generate(_profile!.exps!.length, (i) {
                        bool putSeparator = (i < _profile!.exps!.length - 1);
                        return Text(
                            "${_profile!.exps![i].subcategory}: ${_profile!.exps![i].yrs} yrs${putSeparator ? ',' : ''}");
                      })),
              trailing: Row(
                children: [
                  // call button
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: InkWell(
                      onTap: () {
                        launchUrl(
                          Uri(scheme: 'tel', path: _profile!.mobile),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      child: Column(
                        children: [
                          Icon(Icons.phone),
                          Text(
                            "Call",
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(
                                    color: Theme.of(context).primaryColor),
                          )
                        ],
                      ),
                    ),
                  ),

                  // message button
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: InkWell(
                      onTap: () {
                        Utils().sendWhatsAppOrMessage(_profile!.mobile, "");
                      },
                      child: Column(
                        children: [
                          Icon(Icons.message),
                          Text(
                            "Message",
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(
                                    color: Theme.of(context).primaryColor),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // view details
          TextButton(
            child: Text("View full details"),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfileDetails(
                  title: widget.profile.name,
                  oldUserDetails: _profile,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _deleteUser(BuildContext context) async {
    if (_profile == null) return;

    await Widgets().showConfirmDialog(
        context, "Are you sure to delete ${widget.profile.name}", "Delete",
        () async {
      String dbpath = "${Const().dbrootSangeetSeva}/Users/${_profile!.mobile}";
      FB().deleteValue(path: dbpath);

      Navigator.pop(context);
    });
  }

  void _onAddNewEvent() {
    if (_profile == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetails(
          title: "Event registration",
          profile: _profile!,
        ),
      ),
    );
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
            ResponsiveToolbarAction(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteUser(context),
            ),
          ],

          // floating action button
          floatingActionButton: _isAdmin
              ? FloatingActionButton(
                  onPressed: _onAddNewEvent, child: Icon(Icons.add))
              : null,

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

                      // profile header
                      _createProfileHeader(context),

                      Divider(),

                      // list of events
                      Text(
                        "Concerts for ${widget.profile.name}",
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (_profile != null)
                        EventList(
                          key: _keyEventList,
                          profile: _profile,
                          eventLstType: "ByMobile",
                        ),

                      // leave some space at bottom
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_isLoading)
          LoadingOverlay(
              image:
                  widget.splashImage ?? 'assets/images/Logo/SangeetSeva.png'),
      ],
    );
  }
}
