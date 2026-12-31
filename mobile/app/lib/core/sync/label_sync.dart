import 'dart:async';
import 'dart:convert';

import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/data/labels_remote_data_source.dart';
import 'package:flutter_app/core/sync/data_refresher.dart';
import 'package:flutter_app/core/utils/app_logger.dart';

/// Names of one kind by lower-cased name: each is in use or removed.
typedef _Names = Map<String, ({String name, bool deleted})>;

/// Keeps the payment methods and categories the user made the same on all
/// their devices (`labelSync.ts` on the web).
///
/// The names on the phone are compared with what phone and server last agreed
/// on (the snapshot): differences are sent and every name comes back. That
/// covers edits made offline, and a removed name is not uploaded again.
class LabelSync implements DataRefresher {
  LabelSync(this._store, this._remote);

  final EntryPreferencesStore _store;
  final LabelsRemoteDataSource _remote;

  static const Duration _debounce = Duration(seconds: 1);

  StreamSubscription<void>? _subscription;
  Timer? _timer;
  Future<void> _queue = Future<void>.value();

  /// Goes up on [stop], so an answer that arrives after log out is dropped.
  int _session = 0;

  /// Sends a change shortly after it is made.
  void start() {
    _subscription ??= _store.watchNameChanges().listen((_) {
      _timer?.cancel();
      _timer = Timer(_debounce, () => unawaited(_enqueue(pull: false)));
    });
  }

  Future<void> stop() async {
    _session++;
    _timer?.cancel();
    await _subscription?.cancel();
    _subscription = null;
  }

  @override
  Future<void> refreshFromServer() => _enqueue(pull: true);

  /// One sync at a time. A failure is only logged: the difference stays and
  /// goes with the next sync.
  Future<void> _enqueue({required bool pull}) {
    final session = _session;
    return _queue = _queue.then((_) async {
      try {
        await _sync(session, pull: pull);
      } on Object catch (error, stackTrace) {
        AppLogger.error('Syncing names failed', error, stackTrace);
      }
    });
  }

  static String _key(String name) => name.trim().toLowerCase();

  static Map<LabelKind, _Names> _namesOf(EntryLists lists) => {
    LabelKind.method: {
      for (final name in lists.methods)
        _key(name): (name: name, deleted: false),
    },
    LabelKind.category: {
      for (final name in lists.customCategories)
        _key(name): (name: name, deleted: false),
      for (final name in lists.hiddenCategories)
        _key(name): (name: name, deleted: true),
    },
  };

  /// With no [snapshot] (the first sync of this phone) only what differs from
  /// a fresh install is sent, and it never overrides the server.
  static List<LabelModel> _diff(
    LabelKind kind,
    _Names local,
    _Names? snapshot,
  ) {
    if (snapshot == null) {
      final defaults = {
        if (kind == LabelKind.method)
          for (final name in EntryPreferencesStore.defaultMethods)
            _key(name): name,
      };
      return [
        for (final MapEntry(:key, :value) in local.entries)
          if (!defaults.containsKey(key))
            LabelModel(
              kind: kind,
              name: value.name,
              deleted: value.deleted,
              ifAbsent: true,
            ),
        for (final MapEntry(:key, :value) in defaults.entries)
          if (!local.containsKey(key))
            LabelModel(kind: kind, name: value, deleted: true, ifAbsent: true),
      ];
    }
    return [
      for (final MapEntry(:key, :value) in local.entries)
        if (snapshot[key]?.deleted != value.deleted)
          LabelModel(kind: kind, name: value.name, deleted: value.deleted),
      for (final MapEntry(:key, :value) in snapshot.entries)
        if (!value.deleted && !local.containsKey(key))
          LabelModel(kind: kind, name: value.name, deleted: true),
    ];
  }

  Future<void> _sync(int session, {required bool pull}) async {
    if (session != _session) {
      return;
    }
    final sent = _namesOf(await _store.readLists());
    final snapshot = _decode(await _store.readNameSnapshot());
    final changes = [
      for (final kind in LabelKind.values)
        ..._diff(kind, sent[kind] ?? {}, snapshot?[kind]),
    ];
    if (!pull && changes.isEmpty) {
      return;
    }
    final rows = await _remote.sync(changes);
    if (session != _session) {
      return;
    }

    final lists = await _store.readLists();
    final now = _namesOf(lists);
    final methods = [...lists.methods];
    final custom = [...lists.customCategories];
    final hidden = [...lists.hiddenCategories];
    final agreed = {
      for (final kind in LabelKind.values) kind: {...?sent[kind]},
    };

    for (final row in rows) {
      final key = _key(row.name);
      // Edited here while the request was on its way: the next sync sends it.
      if (now[row.kind]?[key] != sent[row.kind]?[key]) {
        continue;
      }
      agreed[row.kind]?[key] = (name: row.name, deleted: row.deleted);
      bool same(String name) => _key(name) == key;
      switch (row.kind) {
        case LabelKind.method:
          if (row.deleted) {
            methods.removeWhere(same);
          } else if (!methods.any(same)) {
            methods.add(row.name);
          }
        case LabelKind.category:
          if (row.deleted) {
            custom.removeWhere(same);
            if (!hidden.any(same)) {
              hidden.add(row.name);
            }
          } else {
            hidden.removeWhere(same);
            if (!custom.any(same)) {
              custom.add(row.name);
            }
          }
      }
    }

    await _store.writeLists(
      EntryLists(
        // The form needs at least one method to offer.
        methods: methods.isEmpty ? lists.methods : methods,
        customCategories: custom,
        hiddenCategories: hidden,
      ),
      previous: lists,
    );
    await _store.writeNameSnapshot(_encode(agreed));
  }

  static String _encode(Map<LabelKind, _Names> names) => jsonEncode({
    for (final MapEntry(:key, :value) in names.entries)
      key.value: [
        for (final entry in value.values) [entry.name, entry.deleted],
      ],
  });

  static Map<LabelKind, _Names>? _decode(String? raw) {
    if (raw == null) {
      return null;
    }
    try {
      final map = jsonDecode(raw) as Map<String, Object?>;
      return {
        for (final kind in LabelKind.values)
          kind: {
            for (final item in map[kind.value] as List<Object?>? ?? const [])
              if (item case [final String name, final bool deleted])
                _key(name): (name: name, deleted: deleted),
          },
      };
    } on FormatException {
      return null;
    }
  }
}
