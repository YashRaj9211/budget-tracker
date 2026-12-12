import 'package:flutter_app/core/domain/entities/category_entity.dart';

/// The category list the user sees: server categories minus the ones
/// removed on this phone, plus the ones added on this phone.
abstract final class CategoryList {
  static const String customPrefix = 'custom:';

  static bool isCustomId(String? id) => id?.startsWith(customPrefix) ?? false;

  static String? customId(String? name) =>
      name == null ? null : '$customPrefix$name';

  static List<CategoryEntity> merge(
    List<CategoryEntity> server,
    List<String> custom,
    List<String> hidden,
  ) {
    final hiddenLower = {for (final name in hidden) name.toLowerCase()};
    final serverNames = {for (final c in server) c.name.toLowerCase()};
    return [
      for (final category in server)
        if (!hiddenLower.contains(category.name.toLowerCase())) category,
      for (final name in custom)
        if (!serverNames.contains(name.toLowerCase()))
          CategoryEntity(id: '$customPrefix$name', name: name, colorHex: ''),
    ];
  }
}
