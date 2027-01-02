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

  Future<List<StreamSubscription<DatabaseEvent>>> run() async {
    List<StreamSubscription<DatabaseEvent>> listeners = [];

    listeners.addAll(_addListenersPerformer());

    return listeners;
  }
}
