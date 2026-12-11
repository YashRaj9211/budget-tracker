import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/utils/json_reader.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.colorHex,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: JsonReader.id(json[_id]),
    name: JsonReader.string(json[_name]),
    colorHex: JsonReader.string(json[_color]),
  );

  static const String _id = 'id';
  static const String _name = 'name';
  static const String _color = 'color';

  final String id;
  final String name;
  final String colorHex;

  CategoriesCompanion toCompanion() =>
      CategoriesCompanion.insert(id: id, name: name, colorHex: Value(colorHex));
}
