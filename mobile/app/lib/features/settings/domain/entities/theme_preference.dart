/// Appearance chosen in Profile, remembered on the device.
enum ThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const ThemePreference(this.value);

  final String value;

  /// Unknown or missing values fall back to [system].
  static ThemePreference fromString(String? value) {
    for (final preference in values) {
      if (preference.value == value) {
        return preference;
      }
    }
    return system;
  }
}
