import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CramaLanguage {
  final String code;
  final String nativeName;
  final String englishName;
  const CramaLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  Locale get locale => Locale(code);

  static const english = CramaLanguage(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
  );
  static const hindi = CramaLanguage(
    code: 'hi',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
  );
  static const telugu = CramaLanguage(
    code: 'te',
    nativeName: 'తెలుగు',
    englishName: 'Telugu',
  );
  static const tamil = CramaLanguage(
    code: 'ta',
    nativeName: 'தமிழ்',
    englishName: 'Tamil',
  );
  static const kannada = CramaLanguage(
    code: 'kn',
    nativeName: 'ಕನ್ನಡ',
    englishName: 'Kannada',
  );
  static const malayalam = CramaLanguage(
    code: 'ml',
    nativeName: 'മലയാളം',
    englishName: 'Malayalam',
  );

  static const List<CramaLanguage> all = [
    english,
    hindi,
    telugu,
    tamil,
    kannada,
    malayalam,
  ];

  static List<Locale> get supportedLocales => [
    for (final lang in all) lang.locale,
  ];

  static CramaLanguage byCode(String code) =>
      all.firstWhere((l) => l.code == code, orElse: () => english);
}

abstract class LocaleStore {
  Future<String?> readLocaleCode();
  Future<void> writeLocaleCode(String code);
}

class MemoryLocaleStore implements LocaleStore {
  String? _code;
  MemoryLocaleStore([this._code]);

  @override
  Future<String?> readLocaleCode() async => _code;

  @override
  Future<void> writeLocaleCode(String code) async {
    _code = code;
  }
}

class SecureLocaleStore implements LocaleStore {
  static const _key = 'crama.locale.v1';
  final FlutterSecureStorage _storage;

  SecureLocaleStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
            mOptions: MacOsOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
              usesDataProtectionKeychain: false,
            ),
          );

  @override
  Future<String?> readLocaleCode() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeLocaleCode(String code) async {
    try {
      await _storage.write(key: _key, value: code);
    } catch (_) {
      // Non-fatal fallback if secure storage is unavailable on a device.
    }
  }
}

class LocaleController extends ChangeNotifier {
  final LocaleStore _store;
  Locale _locale;

  LocaleController({LocaleStore? store, Locale? initialLocale})
    : _store = store ?? MemoryLocaleStore(),
      _locale = _normalize(initialLocale ?? const Locale('en'));

  Locale get locale => _locale;
  CramaLanguage get currentLanguage =>
      CramaLanguage.byCode(_locale.languageCode);

  static Locale _normalize(Locale candidate) {
    final supported = CramaLanguage.all.any(
      (l) => l.code == candidate.languageCode,
    );
    return supported ? Locale(candidate.languageCode) : const Locale('en');
  }

  Future<void> load() async {
    final saved = await _store.readLocaleCode();
    if (saved == null || saved.isEmpty) return;
    final next = _normalize(Locale(saved));
    if (next != _locale) {
      _locale = next;
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale next) async {
    final normalized = _normalize(next);
    if (normalized == _locale) return;
    _locale = normalized;
    notifyListeners();
    await _store.writeLocaleCode(normalized.languageCode);
  }
}

class CramaLocale extends InheritedNotifier<LocaleController> {
  const CramaLocale({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CramaLocale>()?.notifier;
}
