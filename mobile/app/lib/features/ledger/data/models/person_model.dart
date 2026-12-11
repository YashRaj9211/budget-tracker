import 'package:flutter_app/core/utils/json_reader.dart';

/// The `user` object embedded in expenses, splits and group members.
class PersonModel {
  const PersonModel({
    required this.id,
    required this.name,
    required this.username,
  });

  factory PersonModel.fromJson(Map<String, dynamic>? json, String fallbackId) =>
      PersonModel(
        id: JsonReader.optionalString(json?[_id]) ?? fallbackId,
        name: JsonReader.string(json?[_name]),
        username: JsonReader.string(json?[_username]),
      );

  static const String _id = 'id';
  static const String _name = 'name';
  static const String _username = 'username';

  final String id;
  final String name;
  final String username;
}
