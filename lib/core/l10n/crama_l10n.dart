import 'package:flutter/material.dart';
import '../theme/crama_colors.dart';
import 'locale_controller.dart';
import 'translations_hi.dart';
import 'translations_kn.dart';
import 'translations_ml.dart';
import 'translations_ta.dart';
import 'translations_te.dart';

class CramaL10n {
  CramaL10n._();

  static const Map<String, Map<String, String>> dictionaries = {
    'hi': hiTranslations,
    'te': teTranslations,
    'ta': taTranslations,
    'kn': knTranslations,
    'ml': mlTranslations,
  };

  static String translate(
    String languageCode,
    String key, [
    Map<String, Object?> params = const {},
  ]) {
    var template = languageCode == 'en'
        ? key
        : (dictionaries[languageCode]?[key] ?? key);
    if (params.isNotEmpty) {
      params.forEach((name, value) {
        template = template.replaceAll('{$name}', '${value ?? ''}');
      });
    }
    return template;
  }
}

extension CramaL10nContext on BuildContext {
  String get cramaLanguageCode =>
      CramaLocale.maybeOf(this)?.locale.languageCode ??
      Localizations.maybeLocaleOf(this)?.languageCode ??
      'en';

  bool get isIndicLocale => cramaLanguageCode != 'en';

  String tr(String key, [Map<String, Object?> params = const {}]) =>
      CramaL10n.translate(cramaLanguageCode, key, params);
}

Future<void> showLanguageSelector(BuildContext context) {
  final controller = CramaLocale.maybeOf(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final current =
          controller?.locale.languageCode ?? context.cramaLanguageCode;
      return AlertDialog(
        title: Text(context.tr('Choose language')),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr(
                    'Display screens, buttons, and status labels in your preferred language.',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final lang in CramaLanguage.all)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    selected: lang.code == current,
                    selectedTileColor: CramaColors.primaryContainer,
                    title: Text(
                      lang.nativeName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(lang.englishName),
                    trailing: lang.code == current
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: CramaColors.primary,
                          )
                        : null,
                    onTap: () async {
                      await controller?.setLocale(lang.locale);
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('Close')),
          ),
        ],
      );
    },
  );
}
