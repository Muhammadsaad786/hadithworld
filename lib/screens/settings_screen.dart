import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'home_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _SectionHeader('Appearance'),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'system',
                  groupValue: appState.themeMode,
                  onChanged: (v) => appState.themeMode = v!,
                  title: const Text('System default'),
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  value: 'light',
                  groupValue: appState.themeMode,
                  onChanged: (v) => appState.themeMode = v!,
                  title: const Text('Light'),
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  value: 'dark',
                  groupValue: appState.themeMode,
                  onChanged: (v) => appState.themeMode = v!,
                  title: const Text('Dark'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionHeader('Display'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Show Arabic text'),
                  value: appState.showArabic,
                  onChanged: (v) => appState.showArabic = v,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Show English translation'),
                  value: appState.showEnglish,
                  onChanged: (v) => appState.showEnglish = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionHeader('Typography'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SliderRow(
                    label: 'Arabic font size',
                    value: appState.arabicFontSize,
                    min: 16,
                    max: 34,
                    onChanged: (v) => appState.arabicFontSize = v,
                  ),
                  const SizedBox(height: 12),
                  _SliderRow(
                    label: 'English font size',
                    value: appState.englishFontSize,
                    min: 12,
                    max: 22,
                    onChanged: (v) => appState.englishFontSize = v,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionHeader('About'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Hadiths World'),
                  subtitle: Text('Version 1.0.0', style: TextStyle(color: muted)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Visit hadithsworld.com'),
                  onTap: () => launchUrl(
                    Uri.parse('https://hadithsworld.com'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_outlined),
                  title: const Text('Data source'),
                  subtitle: Text(
                    'Hadith text from the open fawazahmed0/hadith-api dataset — shipped offline.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '"Whoever takes a path upon which to seek\nknowledge, Allah makes the path to\nParadise easy for him."',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8, top: 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkMuted
              : AppColors.textMuted,
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text('${value.toStringAsFixed(0)} pt',
                style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: ((max - min) / 1).round(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
