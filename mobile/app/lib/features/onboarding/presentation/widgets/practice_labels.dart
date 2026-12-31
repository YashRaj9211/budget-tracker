import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

extension PracticePurchaseLabel on PracticePurchase {
  String label(AppLocalizations l10n) => switch (this) {
    PracticePurchase.chai => l10n.introItemChai,
    PracticePurchase.auto => l10n.introItemAuto,
    PracticePurchase.lunch => l10n.introItemLunch,
    PracticePurchase.movie => l10n.introItemMovie,
    PracticePurchase.shoes => l10n.introItemShoes,
  };
}

extension DinnerFriendLabel on DinnerFriend {
  String label(AppLocalizations l10n) => switch (this) {
    DinnerFriend.meera => l10n.introFriendMeera,
    DinnerFriend.kabir => l10n.introFriendKabir,
    DinnerFriend.zoya => l10n.introFriendZoya,
  };
}
