import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/dio_exception_mapper.dart';
import 'package:flutter_app/core/utils/json_reader.dart';

/// The `kind` of a name, as `label_handler.go` knows it. The web also syncs a
/// `METHOD_DETAIL` kind, which this app has no screen for.
enum LabelKind {
  method('METHOD'),
  category('CATEGORY');

  const LabelKind(this.value);

  final String value;
}

/// One name, as sent to or received from `POST /labels/sync`.
final class LabelModel extends Equatable {
  const LabelModel({
    required this.kind,
    required this.name,
    required this.deleted,
    this.ifAbsent = false,
  });

  final LabelKind kind;
  final String name;
  final bool deleted;

  /// Set on the first upload: it must not undo what other devices did.
  final bool ifAbsent;

  Map<String, Object?> toJson() => {
    'kind': kind.value,
    'name': name,
    'deleted': deleted,
    'ifAbsent': ifAbsent,
  };

  @override
  List<Object?> get props => [kind, name, deleted, ifAbsent];
}

abstract interface class LabelsRemoteDataSource {
  /// Stores [changes] and returns every name of the user.
  Future<List<LabelModel>> sync(List<LabelModel> changes);
}

class LabelsRemoteDataSourceImpl implements LabelsRemoteDataSource {
  const LabelsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<LabelModel>> sync(List<LabelModel> changes) => runApiCall(
    () async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.labelsSync,
        data: {
          'changes': [for (final change in changes) change.toJson()],
        },
      );
      final rows = JsonReader.mapList(JsonReader.map(response.data)['labels']);
      return [
        for (final row in rows)
          for (final kind in LabelKind.values)
            if (row['kind'] == kind.value)
              LabelModel(
                kind: kind,
                name: JsonReader.string(row['name']),
                deleted: JsonReader.boolean(row['deleted']),
              ),
      ];
    },
  );
}
