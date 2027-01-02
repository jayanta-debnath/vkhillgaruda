import 'package:vkhpackages/vkhpackages.dart';
import 'package:vkhgaruda/sangeet_seva/datatypes.dart';

class SSUtils {
  static final SSUtils _instance = SSUtils._internal();

  factory SSUtils() {
    return _instance;
  }

  SSUtils._internal() {
    // init
  }

  Future<Map<String, dynamic>?> getEventDetails(String path) async {
    var eventDetailsRaw = await FB().getValue(
      path: path,
    );

    if (eventDetailsRaw == null || eventDetailsRaw.isEmpty) {
      return null;
    } else {
      return Map<String, dynamic>.from(eventDetailsRaw as Map);
    }
  }

  Future<PerformerProfile?> getPerformerProfile(String mobile) async {
    var userDetailsRaw = await FB().getValue(
      path: "${Const().dbrootSangeetSeva}/Users/$mobile",
    );

    if (userDetailsRaw == null || userDetailsRaw.isEmpty) {
      return null;
    }

    return Utils().convertRawToDatatype(
      userDetailsRaw,
      PerformerProfile.fromJson,
    );
  }

  Future<PerformerProfile?> getPerformerProfileById(int id) async {
    var usersJson = await FB().getJson(
      path: "${Const().dbrootSangeetSeva}/Users",
    );

    for (var userJson in usersJson.values) {
      PerformerProfile profile =
          Utils().convertRawToDatatype(userJson, PerformerProfile.fromJson);
      if (profile.id == id) return profile;
    }

    return null;
  }

  Future<int> getNextUserId() async {
    Map? users = await FB().getValue(
      path: "${Const().dbrootSangeetSeva}/Users",
    );

    if (users == null) {
      return 1;
    } else {
      return users.length + 1;
    }
  }

  Future<void> setUserDetails(PerformerProfile details) async {
    if (details.mobile.isNotEmpty) {
      String dbpath = "${Const().dbrootSangeetSeva}/Users/${details.mobile}";
      await FB().setJson(path: dbpath, json: details.toJson());
    }
  }
}
