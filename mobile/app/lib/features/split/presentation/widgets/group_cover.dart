import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_art_band.dart';
import 'package:flutter_app/core/constants/app_assets.dart';

/// Picture band of a group, e.g. a camper van for "Goa trip". Groups have no
/// type, so the picture comes from a word in the name.
class GroupCover extends StatelessWidget {
  const GroupCover({super.key, required this.name, required this.height});

  final String name;
  final double height;

  /// First match wins.
  static final List<(String, RegExp)> _covers = [
    (
      AppAssets.groupTrip,
      RegExp(
        r'\b(trip|travel|tour|vacation|holiday|roadtrip|'
        r'trek|camping|picnic|safari|beach|flight|'
        r'hotel|goa|manali|shimla|kashmir|ladakh|'
        r'kerala|jaipur)s?\b',
        caseSensitive: false,
      ),
    ),
    (
      AppAssets.groupHome,
      RegExp(
        r'\b(home|house|flat|flatmate|apartment|room|'
        r'roommate|roomie|rent|pg|hostel|family|'
        r'ghar)s?\b',
        caseSensitive: false,
      ),
    ),
    (
      AppAssets.groupFood,
      RegExp(
        r'\b(food|lunch|dinner|breakfast|brunch|restaurant|'
        r'cafe|coffee|chai|pizza|biryani|snack|'
        r'tiffin|mess|canteen)s?\b',
        caseSensitive: false,
      ),
    ),
    (
      AppAssets.groupParty,
      RegExp(
        r'\b(party|parties|birthday|bday|wedding|shaadi|'
        r'anniversary|celebration|festival|diwali|holi|christmas|'
        r'farewell|reunion)s?\b',
        caseSensitive: false,
      ),
    ),
  ];

  String get _asset {
    for (final (asset, words) in _covers) {
      if (words.hasMatch(name)) {
        return asset;
      }
    }
    return AppAssets.groupFriends;
  }

  @override
  Widget build(BuildContext context) =>
      CommonArtBand(asset: _asset, height: height);
}
