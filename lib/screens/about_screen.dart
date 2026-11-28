import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../data/content.dart';
import '../widgets/widgets.dart';

/// About / settings: language, brand, address and contact.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const Key('about-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ScreenTitle(title: app.t('درباره و تنظیمات', 'About & settings')),
          Center(child: ClipOval(child: const Asset('emblem.jpg', width: 110, height: 110))),
          const SizedBox(height: 12),
          Text(app.t('رایان گاردن', 'Rayan Garden'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.forest)),
          const SizedBox(height: 4),
          Text(app.t('باغی میان جنگل، برای عکس‌هایی که می‌مانند', 'A garden in the forest, for photos that last'), textAlign: TextAlign.center, style: const TextStyle(color: C.muted, height: 1.6)),
          const SizedBox(height: 20),
          Text(app.t('زبان', 'Language'), style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(key: const Key('lang-fa'), label: const Text('فارسی'), selected: app.isFa, onSelected: (_) { if (!app.isFa) app.toggleLang(); }),
            ChoiceChip(key: const Key('lang-en'), label: const Text('English'), selected: !app.isFa, onSelected: (_) { if (app.isFa) app.toggleLang(); }),
          ]),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
            child: Column(children: [
              InfoRow(app.t('تلفن', 'Phone'), Contact.phone),
              InfoRow(app.t('اینستاگرام', 'Instagram'), Contact.instagramHandle),
              InfoRow(app.t('ایمیل', 'E-mail'), Contact.email),
              InfoRow(app.t('ساعت کاری', 'Hours'), app.t('هر روز ۶ صبح تا ۸ شب (جمعه‌ها هم)', 'Every day 6 am to 8 pm (Fridays too)')),
              InfoRow(app.t('نشانی', 'Address'), app.isFa ? Contact.addressFa : Contact.addressEn),
            ]),
          ),
          const SizedBox(height: 16),
          ContactButtons(app: app),
          const SizedBox(height: 16),
          FilledButton(key: const Key('about-book'), onPressed: () => app.startBooking(), child: Text(app.t('رزرو آنلاین', 'Book online'))),
          const SizedBox(height: 10),
          OutlinedButton(key: const Key('about-site'), onPressed: () => openUrl(context, app, Contact.website), child: Text(app.t('وب‌سایت رایان گاردن', 'Rayan Garden website'))),
          const SizedBox(height: 20),
          Text(app.t('نسخهٔ اپ ۱٫۳٫۰ (۱۳)', 'App version 1.3.0 (13)'), textAlign: TextAlign.center, style: const TextStyle(color: C.muted, fontSize: 12)),
        ]),
      ),
    );
  }
}
