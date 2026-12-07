import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pulse_models.dart';

class LocalPulseStore {
  static const _statusesKey = 'pulse_sense.alert_statuses';
  static const _logsKey = 'pulse_sense.care_logs';

  Future<Map<String, AlertStatus>> loadStatuses() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_statusesKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (id, value) => MapEntry(
        id,
        AlertStatus.values.firstWhere(
          (status) => status.name == value,
          orElse: () => AlertStatus.active,
        ),
      ),
    );
  }

  Future<void> saveStatuses(Map<String, AlertStatus> statuses) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _statusesKey,
      jsonEncode(statuses.map((id, status) => MapEntry(id, status.name))),
    );
    if (!saved) throw StateError('Could not save alert statuses.');
  }

  Future<List<CareLog>> loadLogs() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_logsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<Object?>;
    return decoded
        .map((item) => CareLog.fromJson(item! as Map<String, Object?>))
        .toList();
  }

  Future<void> saveLogs(List<CareLog> logs) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _logsKey,
      jsonEncode(logs.map((log) => log.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save caregiver logs.');
  }
}
