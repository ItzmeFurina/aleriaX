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
    final String langCode = currentLocale == 'tl' ? 'TL' : 'EN';
    
    return PopupMenuButton<Locale>(
      tooltip: tr('language'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (locale) async {
        await _changeLanguage(locale);
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: const Locale('en'),
          child: Row(
            children: [
              const Icon(Icons.language, size: 18, color: Color(0xFF006400)),
              const SizedBox(width: 10),
              Text(tr('english')),
            ],
          ),
        ),
        PopupMenuItem(
          value: const Locale('tl'),
          child: Row(
            children: [
              const Icon(Icons.language, size: 18, color: Color(0xFF006400)),
              const SizedBox(width: 10),
              Text(tr('tagalog')),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color.fromARGB(255, 255, 255, 255), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Color(0xFF006400), size: 16),
            const SizedBox(width: 6),
            Text(
              langCode,
              style: const TextStyle(
                color: Color(0xFF006400),
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
