import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unomiru/models/sync_model.dart';


class SyncPreferences {
  static const String key = 'sync_preferences';

  static Future<void> saveInSingleSync({required SyncModel model}) async {
    final pref = await SharedPreferences.getInstance();
    final jsonString = pref.getString(key);
    if (jsonString == null) {
      final list = [model];
      final List listIntoJson = list.map((e) => e.toJson()).toList();
      await pref.setString(key, jsonEncode(listIntoJson));
    } else {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      jsonList.add(model.toJson());
      await pref.setString(key, jsonEncode(jsonList));
    }
  }

  static Future<void> deleteSingleSync({required int index}) async {
    final pref = await SharedPreferences.getInstance();
    final jsonString = pref.getString(key);
    if (jsonString == null) return;
    List<dynamic> jsonList = jsonDecode(jsonString);
    jsonList = jsonList.reversed.toList();
    jsonList.removeAt(index);
    jsonList = jsonList.reversed.toList();
    await pref.setString(key, jsonEncode(jsonList));
  }

  static Future<void> storeSyncList({required List<SyncModel> list}) async {
    final pref = await SharedPreferences.getInstance();
    final List listIntoJson = list.map((e) => e.toJson()).toList();
    await pref.setString(key, jsonEncode(listIntoJson));
  }

  static Future<List<SyncModel>> getSyncList() async {
    final pref = await SharedPreferences.getInstance();
    final jsonString = pref.getString(key);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => SyncModel.fromJson(e)).toList().reversed.toList();
  }
}
