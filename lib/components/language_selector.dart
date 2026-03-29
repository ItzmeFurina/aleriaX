import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageSelector extends StatefulWidget {
  const LanguageSelector({super.key});

  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  Future<void> _changeLanguage(Locale locale) async {
    await context.setLocale(locale);
    await _saveLocale(locale);
    if (!mounted) return;

    setState(() {});
    final languageName = locale.languageCode == 'tl' ? tr('tagalog') : tr('english');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(tr('language_changed_to', namedArgs: {'language': languageName})),
            behavior: SnackBarBehavior.floating,
          ),
        );
    });
  }

  Future<void> _saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_locale', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale.languageCode;
    return PopupMenuButton<Locale>(
      tooltip: tr('language'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (locale) async {
        await _changeLanguage(locale);
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: const Locale('en'), child: Text(tr('english'))),
        PopupMenuItem(value: const Locale('tl'), child: Text(tr('tagalog'))),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Color(0xFF006400), size: 20),
            const SizedBox(width: 8),
            Text(
              currentLocale == 'tl' ? tr('tagalog') : tr('english'),
              style: const TextStyle(
                color: Color(0xFF006400),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
