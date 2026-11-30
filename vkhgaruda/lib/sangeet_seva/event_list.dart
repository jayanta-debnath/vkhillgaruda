import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:vkhgaruda/sangeet_seva/event_details.dart';
import 'package:vkhgaruda/sangeet_seva/ssconst.dart';
import 'package:vkhgaruda/sangeet_seva/ssutils.dart';
import 'package:vkhpackages/vkhpackages.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';

class EventList extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final PerformerProfile profile;
  const EventList(
      {super.key, this.startDate, this.endDate, required this.profile});

  @override
  State<EventList> createState() => _EventListState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<_EventListState> _keySummary = GlobalKey<_EventListState>();

class _EventListState extends State<EventList> {
  // scalars
  bool _isSecondaryLoading = false;
  DateTime _lastCallbackInvoked = DateTime.now();
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  late DateTime _endDate;
  bool _hidePastEvents = true;

  // lists
  final List<EventRecord> _events = [];
  final Map<String, PerformerProfile> _mainPerformers = {};
  List<StreamSubscription<DatabaseEvent>> _listeners = [];

  // controllers, listeners and focus nodes

  @override
  void initState() {
    super.initState();

    // set initial values of start and end date
    _startDate = widget.startDate ?? _startDate;
    _endDate =
        widget.endDate ?? DateTime(_startDate.year, _startDate.month + 1, 0);

    FB().listenForChange(
        "${Const().dbrootSangeetSeva}/EventsByDate",
        FBCallbacks(
          // add
          add: (data) async {
            if (_lastCallbackInvoked.isBefore(DateTime.now()
                .subtract(Duration(seconds: Const().fbListenerDelay)))) {
              _lastCallbackInvoked = DateTime.now();
            }

            // process the received data
            // assuming only one data is received
            String eventPath = data[0]['path'];
            var eventRaw = await FB().getJson(path: eventPath);
            EventRecord event =
                Utils().convertRawToDatatype(eventRaw, EventRecord.fromJson);
            PerformerProfile? mainPerformer =
                await SSUtils().getPerformerProfile(event.eventRequesterMobile);

            setState(() {
              _events.add(event);

              if (mainPerformer != null) {
                _mainPerformers[mainPerformer.mobile] = mainPerformer;
              }
            });
          },

          // edit
          edit: () {
            if (_lastCallbackInvoked.isBefore(DateTime.now()
                .subtract(Duration(seconds: Const().fbListenerDelay)))) {
              _lastCallbackInvoked = DateTime.now();

              refresh();
            }
          },

          // delete
          delete: (data) async {
            if (_lastCallbackInvoked.isBefore(DateTime.now()
                .subtract(Duration(seconds: Const().fbListenerDelay)))) {
              _lastCallbackInvoked = DateTime.now();

              // process the received data
              // assuming only one data is received

              setState(() {});
            }
          },

          // get listeners
          getListeners: (listeners) {
            _listeners = listeners;
          },
        ));

    refresh();
  }

  @override
  dispose() {
    // clear all lists
    _events.clear();
    _mainPerformers.clear();

    // dispose all controllers
    for (var element in _listeners) {
      element.cancel();
    }

    super.dispose();
  }

  Future<void> refresh() async {
    // prevent multiple refresh
    if (_isSecondaryLoading) {
      return;
    }

    // populate events list
    _events.clear();
    _mainPerformers.clear();
    String dbpath = "${Const().dbrootSangeetSeva}/EventsByDate";
    Map<String, dynamic> kvs = await FB().getValuesByDateRange(
        path: dbpath, startDate: _startDate, endDate: _endDate);
    int count = 0;
    int totalEvents = 0;
    if (kvs.isNotEmpty) {
      setState(() {
        _isSecondaryLoading = true;
      });

      for (var kv in kvs.entries) {
        List eventLinksRaw = kv.value;
        totalEvents += eventLinksRaw.length;

        for (var eventLinkRaw in eventLinksRaw) {
          FB().getValue(path: eventLinkRaw['path']).then(
            (eventRaw) {
              if (eventRaw != null) {
                EventRecord event = Utils()
                    .convertRawToDatatype(eventRaw, EventRecord.fromJson);
                setState(() {
                  _events.add(event);
                  // sort events by date
                  _events.sort((a, b) {
                    if (a.date.isBefore(b.date)) {
                      return -1;
                    } else if (a.date.isAfter(b.date)) {
                      return 1;
                    } else {
                      return 0;
                    }
                  });
                });

                SSUtils().getPerformerProfile(event.eventRequesterMobile).then(
                  (mainPerformer) {
                    if (mainPerformer != null) {
                      setState(() {
                        _mainPerformers[mainPerformer.mobile] = mainPerformer;
                      });
                    }
                  },
                );
              }

              // check if all the events are fetched
              count++;
              if (count >= totalEvents) {
                setState(() {
                  _isSecondaryLoading = false;
                });
              }
            },
          );
        }
      }
    }

    setState(() {});
  }

  void setDates(DateTime? startDate, DateTime? endDate) {
    _startDate = startDate ?? _startDate;
    _endDate = endDate ?? _endDate;

    refresh();
  }

  Widget _createEventCard(index) {
    String title = DateFormat("dd MMM, yyyy").format(_events[index].date);
    title +=
        " (${Time().convertDateTimeTo12hrFormat(_events[index].eventStart)} - ${Time().convertDateTimeTo12hrFormat(_events[index].eventEnd)})";
    String mobile = _events[index].eventRequesterMobile;
    if (_mainPerformers[mobile] == null) {
      return const SizedBox();
    }
    String performer = _mainPerformers[mobile]!.name;
    String profilePicUrl = _mainPerformers[mobile]!.profilePicUrl ?? "";

    // set the text color to gray if event is in the past
    Color textColor = Colors.black;
    if (_events[index].eventEnd.isBefore(DateTime.now())) {
      textColor = Colors.grey;
    }

    return Card(
        child: ListTile(
      title: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .headlineSmall!
            .copyWith(color: textColor),
      ),
      leading: Padding(
        padding: const EdgeInsets.only(left: 4.0),
        child: CircleAvatar(
            backgroundImage:
                (profilePicUrl.isEmpty ? null : NetworkImage(profilePicUrl))),
      ),
      subtitle: Row(
        children: [
          Icon(Icons.person, size: 16, color: textColor),
          Text(
            performer,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: textColor),
          ),
          SizedBox(width: 10),
          Icon(Icons.phone, size: 16, color: textColor),
          Text(
            mobile,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: textColor),
          ),
        ],
      ),
      trailing: Padding(
        padding: const EdgeInsets.only(right: 4.0),
        child: SSConst().statusIcon[_events[index].status],
      ),
    ));
  }

  void _onAddNewEvent() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetails(
          title: "Event registration",
          profile: widget.profile,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: RefreshIndicator(
        onRefresh: refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Column(
              children: [
                // button to add event
                TextButton(
                  onPressed: _onAddNewEvent,
                  child: Text("+ Add new event"),
                ),

                // filters
                CheckboxListTile(
                  title: Text(
                    "Hide past events",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  value: _hidePastEvents,
                  onChanged: (value) {
                    setState(() {
                      _hidePastEvents = value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                // list of events
                Widgets().createTopLevelResponsiveContainer(context, [
                  // your widgets here
                  ...List.generate(_events.length, (index) {
                    return GestureDetector(
                      onTap: () async {
                        PerformerProfile? profile = await SSUtils()
                            .getPerformerProfile(
                                _events[index].eventRequesterMobile);

                        if (profile != null) {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return EventDetails(
                              title: "Concert details",
                              eventStart: _events[index].eventStart,
                              eventEnd: _events[index].eventEnd,
                              profile: profile,
                              doubleBack: false,
                            );
                          }));
                        }
                      },
                      child: _createEventCard(index),
                    );
                  }),
                ]),

                // secondary loading
                if (_isSecondaryLoading)
                  Center(child: CircularProgressIndicator()),

                // empty message
                if (_events.isEmpty)
                  Center(
                    child: Text("No events found"),
                  ),

                // leave some space at bottom
                SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
