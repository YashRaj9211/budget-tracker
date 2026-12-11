part 'category_rules.dart';

/// Icon shown for a transaction, chosen from its description and category.
enum CategoryIcon {
  coffee,
  utensils,
  shoppingCart,
  car,
  train,
  plane,
  fuel,
  wrench,
  heartPulse,
  zap,
  smartphone,
  receipt,
  home,
  shoppingBag,
  sparkles,
  film,
  flame,
  bookOpen,
  landmark,
  gift,
  wine,
  pawPrint,
  users,
  income,
  tag,
}

/// Tint of the icon tile (the web's Tailwind `bg-<tone>-100` classes), plus
/// the special income, split and neutral tiles.
enum CategoryTone {
  amber,
  orange,
  emerald,
  sky,
  blue,
  stone,
  rose,
  cyan,
  violet,
  pink,
  teal,
  purple,
  indigo,
  yellow,
  fuchsia,
  mint,
  lavender,
  neutral,
}

final class CategoryRule {
  const CategoryRule({
    required this.pattern,
    required this.icon,
    required this.tone,
    required this.category,
  });

  final String pattern;
  final CategoryIcon icon;
  final CategoryTone tone;

  /// One of the server's default category names.
  final String category;
}

final class CategoryVisual {
  const CategoryVisual({
    required this.icon,
    required this.tone,
    required this.category,
  });

  final CategoryIcon icon;
  final CategoryTone tone;
  final String category;
}

/// Port of `web/src/utils/indianCategoryIcons.tsx`: keyword groups in the
/// same order (first match wins), whole words, case-insensitive.
abstract final class CategorySuggestion {
  static const String income = 'Income';
  static const String split = 'Split';
  static const String other = 'Other';

  static final List<(RegExp, CategoryRule)> _compiled = [
    for (final rule in _rules)
      (RegExp(rule.pattern, caseSensitive: false), rule),
  ];

  static CategoryVisual visualFor({
    String? category,
    String? description,
    bool isIncome = false,
    bool isSplit = false,
  }) {
    if (isIncome) {
      return const CategoryVisual(
        icon: CategoryIcon.income,
        tone: CategoryTone.mint,
        category: income,
      );
    }
    final categoryName = category?.trim() ?? '';
    final text = '$categoryName ${description?.trim() ?? ''}'
        .trim()
        .toLowerCase();
    const splitVisual = CategoryVisual(
      icon: CategoryIcon.users,
      tone: CategoryTone.lavender,
      category: split,
    );
    if (text.isEmpty && isSplit) {
      return splitVisual;
    }
    for (final (pattern, rule) in _compiled) {
      if (pattern.hasMatch(text)) {
        return CategoryVisual(
          icon: rule.icon,
          tone: rule.tone,
          category: rule.category,
        );
      }
    }
    if (isSplit) {
      return splitVisual;
    }
    return CategoryVisual(
      icon: CategoryIcon.tag,
      tone: CategoryTone.neutral,
      category: categoryName.isEmpty ? other : categoryName,
    );
  }

  /// Category name suggested by a description, or null when no keyword
  /// matches.
  static String? suggest(String text) {
    if (text.trim().isEmpty) {
      return null;
    }
    final visual = visualFor(description: text);
    return visual.icon == CategoryIcon.tag ? null : visual.category;
  }
}
