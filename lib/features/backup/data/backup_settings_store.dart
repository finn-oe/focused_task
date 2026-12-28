import 'package:shared_preferences/shared_preferences.dart';

import 'package:focused_task/features/backup/domain/i_backup_repository.dart';
import 'package:focused_task/features/settings/domain/settings_keys.dart';

/// Reads and writes the [SettingsKeys.portable] preferences.
class PreferencesBackupSettingsStore implements IBackupSettingsStore {
  PreferencesBackupSettingsStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  Map<String, Object> read() {
    return {
      for (final MapEntry(key: key, value: type) in SettingsKeys.portable.entries)
        if (_preferences.get(key) case final Object value)
          // The list of a preference is a `List<Object?>` on some platforms.
          if (type == SettingType.stringList) key: _preferences.getStringList(key)! else if (type.accepts(value)) key: value,
    };
  }

  @override
  Future<void> write(Map<String, Object> settings) async {
    for (final MapEntry(key: key, value: type) in SettingsKeys.portable.entries) {
      final value = settings[key];
      if (value == null || !type.accepts(value)) {
        await _preferences.remove(key);
      } else {
        await switch (value) {
          bool() => _preferences.setBool(key, value),
          int() => _preferences.setInt(key, value),
          String() => _preferences.setString(key, value),
          _ => _preferences.setStringList(key, (value as List<Object?>).cast<String>()),
        };
      }
    }
  }
}
