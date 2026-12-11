import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

/// `user` object of the auth responses.
class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.username,
    this.tag,
    this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final id = json[_id];
    if (id is! String || id.isEmpty) {
      throw const ParsingException();
    }
    return UserModel(
      id: id,
      email: _string(json[_email]),
      name: _string(json[_name]),
      username: _string(json[_username]),
      tag: _optionalString(json[_tag]),
      phone: _optionalString(json[_phone]),
    );
  }

  static const String _id = 'id';
  static const String _email = 'email';
  static const String _name = 'name';
  static const String _username = 'username';
  static const String _tag = 'tag';
  static const String _phone = 'phone';

  final String id;
  final String email;
  final String name;
  final String username;
  final String? tag;
  final String? phone;

  Map<String, dynamic> toJson() => {
    _id: id,
    _email: email,
    _name: name,
    _username: username,
    _tag: tag,
    _phone: phone,
  };

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    name: name,
    username: username,
    tag: tag,
    phone: phone,
  );

  static String _string(Object? value) => value is String ? value : '';

  static String? _optionalString(Object? value) {
    final text = value is String ? value.trim() : '';
    return text.isEmpty ? null : text;
  }
}
