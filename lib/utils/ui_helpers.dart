import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/settings_service.dart';
import '../theme/app_colors.dart';

class UIHelpers {
  static void showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text(
          'Select Language',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _langOption(context, 'English', 'EN'),
            _langOption(context, 'Swahili', 'SW'),
            _langOption(context, 'French', 'FR'),
          ],
        ),
      ),
    );
  }

  static Widget _langOption(BuildContext context, String name, String code) {
    return ListTile(
      title: Text(name, style: GoogleFonts.outfit(color: Colors.white70)),
      onTap: () {
        SettingsService.setLanguage(code);
        Navigator.pop(context);
      },
    );
  }

  static Widget buildThemeToggle() {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsService.themeMode,
      builder: (context, mode, _) => IconButton(
        icon: Icon(
          mode == ThemeMode.dark
              ? Icons.light_mode_rounded
              : Icons.dark_mode_rounded,
          color: Colors.white,
          size: 20,
        ),
        onPressed: SettingsService.toggleTheme,
      ),
    );
  }

  static Widget buildLanguageToggle(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: SettingsService.language,
      builder: (context, lang, _) => TextButton(
        onPressed: () => showLanguageDialog(context),
        child: Text(
          lang,
          style: GoogleFonts.outfit(
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
