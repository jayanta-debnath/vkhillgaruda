import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vkhgaruda/sangeet_seva/event_details.dart';
import 'package:vkhgaruda/sangeet_seva/ssconst.dart';
import 'package:vkhgaruda/sangeet_seva/ssutils.dart';
import 'package:vkhpackages/vkhpackages.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';

class EventList extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final PerformerProfile? profile;
  final String eventLstType; // values: ByDate, ByMobile
  const EventList(
      {super.key,
      this.startDate,
      this.endDate,
      this.profile,
      required this.eventLstType});

  @override
  State<EventList> createState() => EventListState();
}

// hint: put the global key as a member of the calling class
// instantiate this class with a global key
// final GlobalKey<EventListState> _keyEventList = GlobalKey<EventListState>();

class EventListState extends State<EventList> {
  // scalars
  bool _isLoading = false;
  DateTime _lastCallbackInvoked = DateTime.now();
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  late DateTime _endDate;
  bool _hidePastEvents = true;
  int _cntEvents = 0;
  bool _expandFilters = false;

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
    if (_isLoading) {
      return;
    }

    // validation
    if (widget.eventLstType == "ByMobile" && widget.profile == null) {
      Toaster().error("Profile not set");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // populate events list
    _events.clear();
    _mainPerformers.clear();
    if (widget.eventLstType == "ByMobile") {
      String dbpath =
          "${Const().dbrootSangeetSeva}/EventsByMobile/${widget.profile!.mobile}";

      Map<String, dynamic> json = {};

      if (_hidePastEvents) {
        json = await FB()
            .getJsonByDateRange(path: dbpath, startDate: DateTime.now());
      } else {
        json = await FB().getJson(path: dbpath);
      }

      // loop through dates
      for (Map json2Raw in json.values) {
        Map<String, dynamic> json2 = Map<String, dynamic>.from(json2Raw);

        // loop through time
        for (var json3Raw in json2.values) {
          Map<String, dynamic> json3 = Map<String, dynamic>.from(json3Raw);
          _events.add(EventRecord.fromJson(json3));
        }
      }

      // sort the events
      _events.sort((a, b) {
        if (a.date.isBefore(b.date)) {
          return -1;
        } else if (a.date.isAfter(b.date)) {
          return 1;
        } else {
          return 0;
        }
      });
    } else if (widget.eventLstType == "ByDate") {
      String dbpath = "${Const().dbrootSangeetSeva}/EventsByDate";
      Map<String, dynamic> kvs = {};

      if (_hidePastEvents) {
        kvs = await FB()
            .getValuesByDateRange(path: dbpath, startDate: DateTime.now());
      } else {
        kvs = await FB().getJsonByDateRange(
            path: dbpath, startDate: _startDate, endDate: _endDate);
      }

      setState(() {
        _cntEvents = kvs.length;
      });

      if (kvs.isNotEmpty) {
        for (var kv in kvs.entries) {
          List eventLinksRaw = kv.value;

          for (var eventLinkRaw in eventLinksRaw) {
            FB().getValue(path: eventLinkRaw['path']).then(
              (eventRaw) {
                if (eventRaw != null) {
                  EventRecord event = Utils()
                      .convertRawToDatatype(eventRaw, EventRecord.fromJson);
                  setState(() {
                    _cntEvents--;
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

                  SSUtils()
                      .getPerformerProfile(event.eventRequesterMobile)
                      .then(
                    (mainPerformer) {
                      if (mainPerformer != null) {
                        setState(() {
                          _mainPerformers[mainPerformer.mobile] = mainPerformer;
                        });
                      }
                    },
                  );
                }
              },
            );
          }
        }
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void setDates(DateTime? startDate, DateTime? endDate) {
    _startDate = startDate ?? _startDate;
    _endDate = endDate ?? _endDate;

    refresh();
  }

  Widget _createEventCard(index) {
    EventRecord event = _events[index];

    Icon icon = SSConst().statusIcon[_events[index].status]!;

    // set concert type
    // "vocal and instruments", "vocal only", "instruments only"
    String concertType;
    bool hasVocal = false;
    bool hasInstruments = false;
    event.performers.forEach((PerformerProfileMini performer) {
      if (performer.specialization == "Vocalist") {
        hasVocal = true;
      } else {
        hasInstruments = true;
      }
    });
    if (hasVocal && hasInstruments) {
      concertType = "vocal and instruments";
    } else if (hasVocal) {
      concertType = "vocal only";
    } else if (hasInstruments) {
      concertType = "instruments only";
    } else {
      concertType = "unknown";
    }

    return Widgets().createTopLevelCard(
      context: context,
      child: ListTileCompact(
          // title
          title: widget.profile == null
              ? Text(_events[index].eventRequesterName)
              : null,

          // subtitle
          subtitle: Text(
            "${DateFormat("EEE, dd MMM yyyy").format(_events[index].date)} - ${DateFormat("HH:mm").format(_events[index].eventStart)} to ${DateFormat("HH:mm").format(_events[index].eventEnd)}",
          ),

          // info text
          infotext: Text("Concert with $concertType"),

          // status
          trailing: Column(
            children: [
              icon,
              Text(
                _events[index].status,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall!
                    .copyWith(color: icon.color),
              )
            ],
          ),

          // actions
          onTap: () async {
            PerformerProfile? profileLocal;
            if (widget.profile == null) {
              String mobile = _events[index].eventRequesterMobile;
              String dbpath = "${Const().dbrootSangeetSeva}/Users/$mobile";
              var profileRaw = await FB().getValue(path: dbpath);
              profileLocal = Utils()
                  .convertRawToDatatype(profileRaw, PerformerProfile.fromJson);
            }

            if (mounted) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => EventDetails(
                          title: "Concert Details",
                          eventStart: _events[index].eventStart,
                          eventEnd: _events[index].eventEnd,
                          doubleBack: false,
                          profile: widget.profile ?? profileLocal!)));
            }
          }),
    );
  }

  Widget _createFilterChip(
      {required BuildContext context,
      required String text,
      required void Function() onClose}) {
    return Container(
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
    );
  }

  Widget _createFilterTile(BuildContext context) {
    return ListTileCompact(
        title: Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
          child: Text(
            "Filters",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        trailing: IconButton(
            onPressed: () {
              setState(() {
                _expandFilters = !_expandFilters;
              });
            },
            icon: Icon(Icons.filter_alt_rounded)),
        subtitle: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Widgets().createResponsiveRow(context, [
            _createFilterChip(
                context: context, text: "Upcoming", onClose: () {})
          ]),
        ),
        infotext: _expandFilters
            ? Column(
                children: [Divider()],
              )
            : null);
  }

  Future<void> _onMonthChange(DateTime month) async {
    _startDate = Utils().getBeginOfMonth(month);
    _endDate = Utils().getEndOfMonth(month);
    await refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Center(
        child: Column(
          children: [
            // filters
            _createFilterTile(context),

            // month scroller
            if (!_hidePastEvents && widget.eventLstType == "ByDate")
              SizedBox(
                height: 8,
              ),
            if (!_hidePastEvents && widget.eventLstType == "ByDate")
              DateHeaderMonth(onMonthChanged: _onMonthChange),

            // list of events
            SizedBox(
              height: 8,
            ),
            Widgets().createTopLevelResponsiveContainer(context, [
              // your widgets here
              ...List.generate(_events.length, (index) {
                return GestureDetector(
                  onTap: () async {
                    PerformerProfile? profile = await SSUtils()
                        .getPerformerProfile(
                            _events[index].eventRequesterMobile);

                    if (profile != null && context.mounted) {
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

            // loading
            if (_cntEvents > 0) Center(child: CircularProgressIndicator()),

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
    );
  }
}
