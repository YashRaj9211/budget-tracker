import 'package:flutter_app/core/database/daos/app_settings_dao.dart';
import 'package:flutter_app/core/error/exceptions.dart';

abstract interface class OnboardingLocalDataSource {
  Future<bool> isIntroSeen();

  Future<void> markIntroSeen();

  Future<int?> readStarterAmount();

  Future<void> writeStarterAmount(int amountMinor);

  Future<void> deleteStarterAmount();
}

/// Kept in the device settings, without the `user.` prefix: they exist
/// before there is a user and are not cleared on log out.
class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  const OnboardingLocalDataSourceImpl(this._dao);

  static const String _seenKey = 'intro_seen';
  static const String _seenValue = 'true';
  static const String _amountKey = 'intro_starter_amount';

  final AppSettingsDao _dao;

  @override
  Future<bool> isIntroSeen() =>
      _guard(() async => await _dao.readValue(_seenKey) == _seenValue);

  @override
  Future<void> markIntroSeen() =>
      _guard(() => _dao.writeValue(_seenKey, _seenValue));

  @override
  Future<int?> readStarterAmount() => _guard(() async {
    final amount = int.tryParse(await _dao.readValue(_amountKey) ?? '');
    return amount == null || amount <= 0 ? null : amount;
  });

  @override
  Future<void> writeStarterAmount(int amountMinor) =>
      _guard(() => _dao.writeValue(_amountKey, '$amountMinor'));

  @override
  Future<void> deleteStarterAmount() =>
      _guard(() => _dao.deleteValue(_amountKey));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception {
      throw const CacheException();
    }
  }
}
