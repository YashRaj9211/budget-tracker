import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/app_settings_dao.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';

/// Device-only details of one record: the payment method and, for a
/// category the user added on this phone, its name (the server only knows
/// its own categories).
final class EntryMeta extends Equatable {
  const EntryMeta({this.account, this.category});

  final String? account;
  final String? category;

  @override
  List<Object?> get props => [account, category];
}

/// The lists of names the user edits, which `LabelSync` shares between devices.
final class EntryLists extends Equatable {
  const EntryLists({
    required this.methods,
    required this.customCategories,
    required this.hiddenCategories,
  });

  final List<String> methods;
  final List<String> customCategories;
  final List<String> hiddenCategories;

  @override
  List<Object?> get props => [methods, customCategories, hiddenCategories];
}

/// What the web keeps in the browser: payment methods, categories the user
/// added or removed, and each record's payment method. Stored as settings
/// under the `user.` prefix, so it is cleared on log out.
class EntryPreferencesStore {
  const EntryPreferencesStore(this._dao);

  final AppSettingsDao _dao;

  static const List<String> defaultMethods = ['GPay', 'Cash', 'Card'];
  static const String _methodsKey = '${AppDatabase.userSettingPrefix}methods';
  static const String _customKey =
      '${AppDatabase.userSettingPrefix}customCategories';
  static const String _hiddenKey =
      '${AppDatabase.userSettingPrefix}hiddenCategories';
  static const String _metaKey = '${AppDatabase.userSettingPrefix}entryMeta';
  static const String _lastMethodKey =
      '${AppDatabase.userSettingPrefix}lastMethod';
  static const String _snapshotKey =
      '${AppDatabase.userSettingPrefix}labelSnapshot';

  static List<String> _decodeList(String? raw) {
    if (raw == null) {
      return const [];
    }
    try {
      return [for (final item in jsonDecode(raw) as List<Object?>) '$item'];
    } on FormatException {
      return const [];
    }
  }

  Stream<List<String>> watchMethods() => _dao
      .watchValue(_methodsKey)
      .map((raw) => raw == null ? defaultMethods : _decodeList(raw));

  Stream<List<String>> watchCustomCategories() =>
      _dao.watchValue(_customKey).map(_decodeList);

  Stream<List<String>> watchHiddenCategories() =>
      _dao.watchValue(_hiddenKey).map(_decodeList);

  Stream<Map<String, EntryMeta>> watchMeta() =>
      _dao.watchValue(_metaKey).map(_decodeMeta);

  static Map<String, EntryMeta> _decodeMeta(String? raw) {
    if (raw == null) {
      return const {};
    }
    try {
      final map = jsonDecode(raw) as Map<String, Object?>;
      return {
        for (final entry in map.entries)
          entry.key: EntryMeta(
            account: (entry.value as Map<String, Object?>)['a'] as String?,
            category: (entry.value as Map<String, Object?>)['c'] as String?,
          ),
      };
    } on FormatException {
      return const {};
    }
  }

  Future<List<String>> _methods() async {
    final raw = await _dao.readValue(_methodsKey);
    return raw == null ? defaultMethods : _decodeList(raw);
  }

  Future<EntryLists> readLists() async => EntryLists(
    methods: await _methods(),
    customCategories: _decodeList(await _dao.readValue(_customKey)),
    hiddenCategories: _decodeList(await _dao.readValue(_hiddenKey)),
  );

  /// Writes the lists that differ from [previous].
  Future<void> writeLists(
    EntryLists lists, {
    required EntryLists previous,
  }) async {
    for (final (key, value, old) in [
      (_methodsKey, lists.methods, previous.methods),
      (_customKey, lists.customCategories, previous.customCategories),
      (_hiddenKey, lists.hiddenCategories, previous.hiddenCategories),
    ]) {
      final encoded = jsonEncode(value);
      if (encoded != jsonEncode(old)) {
        await _dao.writeValue(key, encoded);
      }
    }
  }

  /// Emits when one of the lists may have changed.
  Stream<void> watchNameChanges() => combineLatest3(
    watchMethods(),
    watchCustomCategories(),
    watchHiddenCategories(),
  );

  Future<String?> readNameSnapshot() => _dao.readValue(_snapshotKey);

  Future<void> writeNameSnapshot(String value) =>
      _dao.writeValue(_snapshotKey, value);

  Future<void> addMethod(String name) async {
    final trimmed = name.trim();
    final methods = await _methods();
    if (trimmed.isEmpty || methods.contains(trimmed)) {
      return;
    }
    await _dao.writeValue(_methodsKey, jsonEncode([...methods, trimmed]));
  }

  Future<void> deleteMethod(String name) async {
    final methods = await _methods();
    if (methods.length <= 1) {
      return;
    }
    await _dao.writeValue(
      _methodsKey,
      jsonEncode(methods.where((m) => m != name).toList()),
    );
  }

  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    final custom = _decodeList(await _dao.readValue(_customKey));
    final hidden = _decodeList(await _dao.readValue(_hiddenKey));
    if (trimmed.isEmpty) {
      return;
    }
    // Adding a removed category brings it back.
    final restored = hidden.where(
      (n) => n.toLowerCase() != trimmed.toLowerCase(),
    );
    if (restored.length != hidden.length) {
      await _dao.writeValue(_hiddenKey, jsonEncode(restored.toList()));
    }
    if (custom.any((n) => n.toLowerCase() == trimmed.toLowerCase())) {
      return;
    }
    await _dao.writeValue(_customKey, jsonEncode([...custom, trimmed]));
  }

  /// Removes a category from the form: a phone-made one is deleted, a
  /// server one is hidden.
  Future<void> deleteCategory(String name, {required bool isCustom}) async {
    if (isCustom) {
      final custom = _decodeList(await _dao.readValue(_customKey));
      await _dao.writeValue(
        _customKey,
        jsonEncode(custom.where((n) => n != name).toList()),
      );
      return;
    }
    final hidden = _decodeList(await _dao.readValue(_hiddenKey));
    if (!hidden.contains(name)) {
      await _dao.writeValue(_hiddenKey, jsonEncode([...hidden, name]));
    }
  }

  Future<String?> lastMethod() => _dao.readValue(_lastMethodKey);

  /// Remembers the choice for [id]. A null [category] means the server's own.
  Future<void> saveEntry(
    String id, {
    required String? account,
    required String? category,
  }) async {
    final raw = await _dao.readValue(_metaKey);
    final map = raw == null
        ? <String, Object?>{}
        : Map<String, Object?>.of(jsonDecode(raw) as Map<String, Object?>);
    map[id] = {'a': ?account, 'c': ?category};
    await _dao.writeValue(_metaKey, jsonEncode(map));
    if (account != null) {
      await _dao.writeValue(_lastMethodKey, account);
    }
  }
}
