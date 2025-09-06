import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(children: [
        ListTile(
          title: const Text('Theme'),
          subtitle: Text(themeProvider.themeMode.toString().split('.').last),
          trailing: DropdownButton<AppThemeMode>(
            value: themeProvider.themeMode,
            onChanged: (v) {
              if (v != null) themeProvider.setTheme(v);
            },
            items: const [
              DropdownMenuItem(
                  value: AppThemeMode.system, child: Text('System')),
              DropdownMenuItem(value: AppThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: AppThemeMode.dark, child: Text('Dark')),
            ],
          ),
        ),
        ListTile(
            title: const Text('Clear cached tokens'),
            onTap: () async {
              // clear shared prefs cached tokens
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('cached_tokens');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cache cleared')));
              }
            }),
      ]),
    );
  }
}
