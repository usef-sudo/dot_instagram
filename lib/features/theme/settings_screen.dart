import 'package:dot_instagram/features/theme/theme_bloc.dart';
import 'package:dot_instagram/features/theme/theme_event.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  static bool isDark = false;

  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      SettingsPage.isDark = prefs.getBool("isDark") ?? false;
    });
  }

  Future<void> _toggleTheme(bool value, bloc) async {
    setState(() {
      SettingsPage.isDark = value;
    });

    bloc.add(ToggleThemeEvent());
  }

  void _toggleLanguage() {
    final current = context.locale.languageCode;

    if (current == 'en') {
      context.setLocale(const Locale('ar', 'AR'));
    } else {
      context.setLocale(const Locale('en', 'EN'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeBloc = context.read<ThemeBloc>();

    final isArabic = context.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text("settings".tr())),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🌙 Theme Toggle
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: Text("dark_mode".tr()),
              trailing: Switch(
                value: SettingsPage.isDark,
                onChanged: (val) {
                  _toggleTheme(val, themeBloc);
                },
              ),
            ),

            const Divider(),

            /// 🌍 Language Toggle
            ListTile(
              leading: const Icon(Icons.language),
              title: Text("language".tr()),
              subtitle: Text(isArabic ? "العربية" : "English"),
              trailing: ElevatedButton(
                onPressed: _toggleLanguage,
                child: Text(isArabic ? "EN" : "AR"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
