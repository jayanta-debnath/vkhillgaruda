import 'dart:async';

import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/profile.dart';
import 'package:vkhgaruda/sangeet_seva/profile_details.dart';
import 'package:vkhpackages/vkhpackages.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';

class ProfileList extends StatefulWidget {
  final String title;
  final String? icon;
  final bool? addEvent;

  const ProfileList({super.key, required this.title, this.icon, this.addEvent});

  @override
  // ignore: library_private_types_in_public_api
  _ProfileListState createState() => _ProfileListState();
}

class _ProfileListState extends State<ProfileList> {
  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;
  bool _expandFilters = false;
  String _filterPerformerType = "All";

  // lists
  List<PerformerProfile> _performers = [];
  final List<PerformerProfile> _performersAll = [];

  // controllers, listeners and focus nodes
  final GlobalKey<RadioRowState> _keyRadioRowPerformerType =
      GlobalKey<RadioRowState>();

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists
    _performers.clear();
    _performersAll.clear();

    // clear all controllers and focus nodes

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    await _lock.synchronized(() async {
      // perform async operations here

      // performers
      _performers.clear();
      _performersAll.clear();
      List<dynamic> usersRawList = await FB().getList(
        path: "${Const().dbrootSangeetSeva}/Users",
      );
      for (var userRaw in usersRawList) {
        Map<String, dynamic> userJson = Map<String, dynamic>.from(userRaw);
        PerformerProfile user = PerformerProfile.fromJson(userJson);
        _performers.add(user);
      }
      _performersAll.addAll(_performers);
    });

    setState(() {
      _isLoading = false;
    });
  }

  Widget _createFilterChip(
      {required BuildContext context,
      required String text,
      required void Function() onClose}) {
    return InkWell(
      onTap: onClose,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).focusColor,
          border: Border.all(
            color: Theme.of(context).primaryColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 4.0, right: 2.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text),
              SizedBox(
                width: 4,
              ),
              Icon(
                Icons.close_outlined,
                size: 20,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _createFilterTile(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // color: Colors.blue.shade100,
        border: Border.all(
          // color: Colors.blue,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // visible filters
            ListTileCompact(
                tileColor: Colors.transparent,
                title: Text(
                  "Filters",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                trailing: IconButton(
                    onPressed: () {
                      setState(() {
                        _expandFilters = !_expandFilters;
                      });
                    },
                    icon: Icon(_expandFilters
                        ? Icons.filter_alt_outlined
                        : Icons.filter_alt)),
                subtitle: Widgets().createResponsiveRow(context, [
                  // performer type
                  if (_filterPerformerType != "All")
                    _createFilterChip(
                        context: context,
                        text: _filterPerformerType,
                        onClose: () {
                          _keyRadioRowPerformerType.currentState
                              ?.setSelection("All");
                          setState(() {
                            _filterPerformerType = "All";
                            _performers = _performersAll;
                          });
                        }),
                ])),

            // expanded filters
            if (_expandFilters)
              Column(
                children: [
                  Divider(),

                  // status
                  SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text("Status: ")),
                      Expanded(
                        flex: 8,
                        child: RadioRow(
                            key: _keyRadioRowPerformerType,
                            items: ["All", "Vocal", "Intrument"],
                            compact: true,
                            selectedIndex: _filterPerformerType == "All"
                                ? 0
                                : (_filterPerformerType == "Vocal" ? 1 : 2),
                            onChanged: (value) {
                              if (value == "All") {
                                // restore from backup
                                setState(() {
                                  _filterPerformerType = "All";
                                  _performers.clear();
                                  _performers.addAll(_performersAll);
                                });
                              } else if (value == "Vocal") {
                                // filter the list
                                setState(() {
                                  _filterPerformerType = "Vocal";
                                  _performers = _performersAll.where((p) {
                                    for (SangeetExp exp in p.exps) {
                                      if (exp.category == "Vocal") return true;
                                    }
                                    return false;
                                  }).toList();
                                });
                              } else if (value == "Instrumental") {
                                // filter the list
                                setState(() {
                                  _filterPerformerType = "Instrumental";
                                  _performers = _performersAll.where((p) {
                                    for (SangeetExp exp in p.exps) {
                                      if (exp.category == "Instrumental") {
                                        return true;
                                      }
                                    }
                                    return false;
                                  }).toList();
                                });
                              }
                            }),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _createPerformerCard(int index) {
    var member = _performers[index];
    return ListTile(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => Profile(
                      title: "Performer profile",
                      profile: _performers[index],
                      addEvent: widget.addEvent,
                    )));
      },
      leading: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: CircleAvatar(
          backgroundImage:
              (member.profilePicUrl == null || member.profilePicUrl!.isEmpty
                  ? null
                  : NetworkImage(member.profilePicUrl!)),
        ),
      ),
      title: Text("${member.salutation} ${member.name}"),
      subtitle: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Row(
              children: [
                Icon(
                  Icons.phone,
                  size: 16,
                ),
                SizedBox(width: 5),
                Text(member.mobile),
              ],
            ),
            SizedBox(width: 10),
            Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  size: 16,
                ),
                SizedBox(width: 5),
                Text(member.credentials),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [],
          ),
          body: RefreshIndicator(
              onRefresh: refresh,
              child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(children: [
                        // leave some space at top
                        SizedBox(height: 10),

                        // filters
                        _createFilterTile(context),

                        // existing profiles
                        SizedBox(height: 10),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _performers.length,
                          itemBuilder: (context, index) {
                            return Card(child: _createPerformerCard(index));
                          },
                        ),

                        // empty message
                        if (_performers.isEmpty)
                          Center(
                            child: Text("No performers found"),
                          ),

                        // leave some space at bottom
                        SizedBox(height: 100),
                      ])))),
          floatingActionButton: FloatingActionButton(
            child: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfileDetails(
                  title: "Add new performer",
                ),
              ),
            ),
          ),
        ),

        // circular progress indicator
        if (_isLoading) LoadingOverlay(image: widget.icon)
      ],
    );
  }
}
