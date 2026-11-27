import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/network/api_client.dart';
import 'screens/home/home_screen.dart';
import 'screens/services/services_screen.dart';
import 'screens/booking/booking_screen.dart';
import 'screens/track/track_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/vip/vip_screen.dart';

class RayanGardenApp extends StatefulWidget {
  const RayanGardenApp({super.key, this.api});
  final RgApiClient? api;
  @override
  State<RayanGardenApp> createState() => _RayanGardenAppState();
}

class _RayanGardenAppState extends State<RayanGardenApp> {
  int index = 0;
  bool english = false;
  final navigatorKey = GlobalKey<NavigatorState>();
  late final RgApiClient api = widget.api ?? RgApiClient();

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        api: api,
        english: english,
        onBook: () => setState(() => index = 2),
        onServices: () => setState(() => index = 1),
        onVip: () => navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => VipScreen(english: english, onBook: () { navigatorKey.currentState!.pop(); setState(() => index = 2); }))),
      ),
      ServicesScreen(api: api, english: english, onBook: () => setState(() => index = 2)),
      BookingScreen(api: api, english: english),
      TrackScreen(api: api, english: english),
      SettingsScreen(english: english, onLanguageChanged: (value) => setState(() => english = value)),
    ];
    return MaterialApp(
      title: 'Rayan Garden',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: Locale(english ? 'en' : 'fa'),
      home: Directionality(
        textDirection: english ? TextDirection.ltr : TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(child: IndexedStack(index: index, children: pages)),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            backgroundColor: Colors.white.withAlpha(245),
            indicatorColor: const Color(0x22A38746),
            onDestinationSelected: (value) => setState(() => index = value),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: english ? 'Home' : 'خانه'),
              NavigationDestination(icon: const Icon(Icons.auto_awesome_mosaic_outlined), selectedIcon: const Icon(Icons.auto_awesome_mosaic), label: english ? 'Services' : 'خدمات'),
              NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: english ? 'Booking' : 'رزرو'),
              NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long), label: english ? 'Tracking' : 'پیگیری'),
              NavigationDestination(icon: const Icon(Icons.info_outline), selectedIcon: const Icon(Icons.info), label: english ? 'More' : 'بیشتر'),
            ],
          ),
        ),
      ),
    );
  }
}
