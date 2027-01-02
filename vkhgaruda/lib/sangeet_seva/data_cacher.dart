import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';
import 'package:vkhpackages/common/fb.dart';
import 'package:vkhpackages/vkhpackages.dart';

class DataCacher {
  // Private named constructor
  DataCacher._internal() {
    // Initialization logic here
  }

  static final DataCacher _instance = DataCacher._internal();
  factory DataCacher() => _instance;

  List<StreamSubscription<DatabaseEvent>> _addListenersPerformer() {
    // for (var listener in _listeners) {
    //   listener.cancel();
    // }

    String dbpathInput = "${Const().dbrootSangeetSeva}/Users";
    String dbpathOutput = "${Const().dbrootSangeetSeva}/Cache/UsersMini";

    List<StreamSubscription<DatabaseEvent>> listeners = [];

    FB().listenForChange(
      dbpathInput,
      FBCallbacks(
        // add
        add: (data) {
          PerformerProfile profile =
              Utils().convertRawToDatatype(data, PerformerProfile.fromJson);

          PerformerProfileMini profileMini = PerformerProfileMini(
              id: profile.id,
              salutation: profile.salutation,
              name: profile.name,
              specialization: (profile.exps == null || profile.exps!.isEmpty)
                  ? ""
                  : profile.exps![0].category);

          FB().setJson(
              path: "$dbpathOutput/${profile.mobile}",
              json: profileMini.toJson());

          // increase count of users
          String dbpath = "${Const().dbrootSangeetSeva}/Cache/Misc/CntArtists";
          FB().getValue(path: dbpath).then(
            (value) {
              if (value == null) {
                // no users registered yet
                FB().setValue(path: dbpath, value: 1);
              } else {
                // increment the number
                value++;
                FB().setValue(path: dbpath, value: value);
              }
            },
          );
        },

        // edit
        edit: () {
          // nothing to do
        },

        // edit with data
        editWithData: (data) {
          PerformerProfile profile =
              Utils().convertRawToDatatype(data, PerformerProfile.fromJson);

          PerformerProfileMini profileMini = PerformerProfileMini(
              id: profile.id,
              salutation: profile.salutation,
              name: profile.name,
              specialization: (profile.exps == null || profile.exps!.isEmpty)
                  ? ""
                  : profile.exps![0].category);

          FB().setJson(
              path: "$dbpathOutput/${profile.mobile}",
              json: profileMini.toJson());
        },

        // delete
        delete: (data) async {
          PerformerProfile profile =
              Utils().convertRawToDatatype(data, PerformerProfile.fromJson);

          String dbpath =
              "${Const().dbrootSangeetSeva}/Cache/UsersMini/${profile.mobile}";

          FB().deleteValue(path: dbpath);
        },

        // get listeners
        getListeners: (l) {
          listeners = l;
        },
      ),
    );

    return listeners;
  }

  List<StreamSubscription<DatabaseEvent>> _addListenersEvent() {
    String dbpathInput = "${Const().dbrootSangeetSeva}/EventsByDate";
    String dbpathOutput = "${Const().dbrootSangeetSeva}/Cache/Misc/CntEvents";

    List<StreamSubscription<DatabaseEvent>> listeners = [];

    FB().listenForChange(
      dbpathInput,
      FBCallbacks(
        // add
        add: (data) {
          // increment count
          FB().getValue(path: dbpathOutput).then(
            (value) {
              if (value == null) {
                // no events yet
                FB().setValue(path: dbpathOutput, value: 1);
              } else {
                // increment
                FB().setValue(path: dbpathOutput, value: value + 1);
              }
            },
          );
        },

        // edit
        edit: () {
          // nothing to do
        },

        // edit with data
        editWithData: (data) {},

        // delete
        delete: (data) async {
          // decrement count
          FB().getValue(path: dbpathOutput).then(
            (value) {
              if (value == null) {
                // no events yet
                FB().setValue(path: dbpathOutput, value: 0);
              } else {
                // decrement
                int newval = value - 1;
                newval = newval < 0 ? 0 : newval;
                FB().setValue(path: dbpathOutput, value: newval);
              }
            },
          );
        },

        // get listeners
        getListeners: (l) {
          listeners = l;
        },
      ),
    );

    return listeners;
  }

  Future<List<StreamSubscription<DatabaseEvent>>> run() async {
    List<StreamSubscription<DatabaseEvent>> listeners = [];

    listeners.addAll(_addListenersPerformer());
    listeners.addAll(_addListenersEvent());

    return listeners;
  }
}
