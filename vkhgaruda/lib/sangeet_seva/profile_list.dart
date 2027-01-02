import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vkhgaruda/sangeet_seva/profile.dart';
import 'package:vkhgaruda/sangeet_seva/profile_details.dart';
import 'package:vkhgaruda/sangeet_seva/ssconst.dart';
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
  String _filterVocalSkill = "All";
  String _filterInstrumentalSkill = "All";

  // lists
  List<PerformerProfileMini> _performers = [];
  final List<PerformerProfileMini> _performersAll = [];

  // controllers, listeners and focus nodes
  final GlobalKey<RadioRowState> _keyRadioRowPerformerType =
      GlobalKey<RadioRowState>();
  List<StreamSubscription<DatabaseEvent>> _listeners = [];

  @override
  initState() {
    super.initState();

    // listen for database events
    String dbpath = "${Const().dbrootSangeetSeva}/Cache/UsersMini";
    _addListeners(dbpath);

    refresh();
  }

  @override
  dispose() {
    // clear all lists
    _performers.clear();
    _performersAll.clear();

    // clear all controllers and focus nodes
    // dispose listeners
    for (var listener in _listeners) {
      listener.cancel();
    }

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
        path: "${Const().dbrootSangeetSeva}/Cache/UsersMini",
      );
      for (var userRaw in usersRawList) {
        Map<String, dynamic> userJson = Map<String, dynamic>.from(userRaw);
        PerformerProfileMini user = PerformerProfileMini.fromJson(userJson);

        _performersAll.add(user);

        // apply filters
        _applyFilters();
      }
    });

    setState(() {
      _isLoading = false;
    });
  }

  void _addData(Map data) {
    PerformerProfileMini user =
        Utils().convertRawToDatatype(data, PerformerProfileMini.fromJson);

    setState(() {
      _performersAll.add(user);

      // apply filters
      _applyFilters();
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

  void _applyFilters() {
    _performers.clear();
    _performers.addAll(_performersAll);

    // performer type - vocal or instruments
    if (_filterPerformerType != "All") {
      _performers = _performers.where((p) {
        // if (p.exps != null) {
        //   for (SangeetExp exp in p.exps!) {
        //     if (exp.category == _filterPerformerType) return true;
        //   }
        // }
        return false;
      }).toList();
    }

    // vocal skill
    if (_filterVocalSkill != "All") {
      _performers = _performers.where((p) {
        // if (p.exps != null) {
        //   for (SangeetExp exp in p.exps!) {
        //     if (exp.subcategory == _filterVocalSkill) return true;
        //   }
        // }
        return false;
      }).toList();
    }

    // instrument skill
    if (_filterInstrumentalSkill != "All") {
      _performers = _performers.where((p) {
        // if (p.exps != null) {
        //   for (SangeetExp exp in p.exps!) {
        //     if (exp.subcategory == _filterInstrumentalSkill) return true;
        //   }
        // }
        return false;
      }).toList();
    }

    setState(() {});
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
    List<String> vocalSkills = ["All"];
    vocalSkills.addAll(SSConst().vocalSkills);

    List<String> instrumentSkills = ["All"];
    instrumentSkills.addAll(SSConst().instrumentSkills);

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
            // collapsed filter view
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
                        ? Icons.filter_alt_off
                        : Icons.filter_alt)),
                subtitle: Widgets().createResponsiveRow(context, [
                  if (_filterPerformerType == "All" &&
                      _filterVocalSkill == "All" &&
                      _filterInstrumentalSkill == "All")
                    Text("None"),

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

                  // vocal skill
                  if (_filterVocalSkill != "All")
                    _createFilterChip(
                        context: context,
                        text: _filterVocalSkill,
                        onClose: () {
                          _filterVocalSkill = "All";
                          _applyFilters();
                        }),

                  // instrument skill
                  if (_filterInstrumentalSkill != "All")
                    _createFilterChip(
                        context: context,
                        text: _filterInstrumentalSkill,
                        onClose: () {
                          _filterInstrumentalSkill = "All";
                          _applyFilters();
                        }),
                ])),

            // expanded filters
            if (_expandFilters)
              Column(
                children: [
                  Divider(),

                  // Performer type - vocal or instrumental
                  SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text("Type: ")),
                      Expanded(
                        flex: 8,
                        child: RadioRow(
                            key: _keyRadioRowPerformerType,
                            items: ["All", "Vocal", "Instrumental"],
                            compact: true,
                            selectedIndex: _filterPerformerType == "All"
                                ? 0
                                : (_filterPerformerType == "Vocal" ? 1 : 2),
                            onChanged: (value) {
                              _filterPerformerType = value;
                              _applyFilters();
                            }),
                      ),
                    ],
                  ),

                  // vocal skills e.g. Hindustani, Carnatic
                  SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text("Vocal skill: ")),
                      Expanded(
                        flex: 8,
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _filterVocalSkill,
                          items: vocalSkills.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            _filterVocalSkill = value ?? "All";
                            _applyFilters();
                          },
                        ),
                      ),
                    ],
                  ),

                  // instrument skills e.g. Tabla, Sitar
                  SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text("Instrument skill: ")),
                      Expanded(
                        flex: 8,
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _filterInstrumentalSkill,
                          items: instrumentSkills.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            _filterInstrumentalSkill = value ?? "All";
                            _applyFilters();
                          },
                        ),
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
        // Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //         builder: (context) => Profile(
        //               title: "Performer profile",
        //               profile: _performers[index],
        //               addEvent: widget.addEvent,
        //             )));
      },
      leading: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: CircleAvatar(
            // backgroundImage:
            //     (member.profilePicUrl == null || member.profilePicUrl!.isEmpty
            //         ? null
            //         : NetworkImage(member.profilePicUrl!)),
            ),
      ),
      title: Text("${member.salutation} ${member.name}"),
      subtitle: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // exp
            // if (member.exps != null && member.exps!.isNotEmpty)
            //   Row(
            //     children: [
            //       Icon(
            //         Icons.phone,
            //         size: 16,
            //       ),
            //       SizedBox(width: 5),
            //       Text(member.exps![0].category),
            //     ],
            //   ),

            // credentials
            SizedBox(width: 10),
            // if (member.credentials.isNotEmpty)
            //   Row(
            //     children: [
            //       Icon(
            //         Icons.workspace_premium,
            //         size: 16,
            //       ),
            //       SizedBox(width: 5),
            //       Text(member.credentials),
            //     ],
            //   ),
          ],
        ),
      ),
    );
  }

  void _deleteData(Map data) {
    PerformerProfile user =
        Utils().convertRawToDatatype(data, PerformerProfile.fromJson);

    setState(() {
      // _performers.removeWhere((p) => user.id == p.id);
      // _performersAll.removeWhere((p) => user.id == p.id);
    });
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
