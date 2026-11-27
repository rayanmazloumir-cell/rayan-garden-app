import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.english, required this.onLanguageChanged});
  final bool english; final ValueChanged<bool> onLanguageChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 24, 18, 32), children: [
    Text(english ? 'About & settings' : 'درباره و تنظیمات', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.forest)),
    const SizedBox(height: 22),
    Card(child: SwitchListTile(value: english, onChanged: onLanguageChanged, activeColor: AppColors.gold, title: Text(english ? 'English language' : 'زبان انگلیسی'), subtitle: Text(english ? 'Switch to Persian RTL' : 'تغییر به فارسی و راست‌چین'))),
    const SizedBox(height: 14),
    const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('رایان گاردن\nباغی میان جنگل، برای عکس‌هایی که می‌مانند\n\nآمل، کیلومتر ۱۲ جاده هراز، رزکه\n۰۹۱۲۶۶۰۵۵۷۸', style: TextStyle(color: AppColors.forest, height: 1.9, fontSize: 16)))),
    const SizedBox(height: 30),
    Center(child: Text('v1.2.0+12', style: TextStyle(color: AppColors.muted))),
  ]);
}
