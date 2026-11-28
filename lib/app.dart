import 'package:flutter/material.dart';
import 'core/app_controller.dart';
import 'core/theme.dart';
import 'data/api.dart';
import 'screens/about_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/home_screen.dart';
import 'screens/services_screen.dart';
import 'screens/track_screen.dart';

class RayanApp extends StatefulWidget {
  const RayanApp({super.key, required this.api, this.controller, this.store});
  final Api api;
  final AppController? controller;
  final PrefsStore? store;

  @override
  State<RayanApp> createState() => _RayanAppState();
}

class _RayanAppState extends State<RayanApp> {
  late final AppController _app;
  late final ServicesModel _services;

  @override
  void initState() {
    super.initState();
    _app = widget.controller ?? AppController(store: widget.store);
    _app.load();
    _services = ServicesModel(widget.api)..load();
  }

  @override
  void dispose() {
    _services.dispose();
    if (widget.controller == null) _app.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) => MaterialApp(
        title: 'Rayan Garden',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => Directionality(
          textDirection: _app.isFa ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        ),
        home: _Shell(app: _app, api: widget.api, services: _services),
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.app, required this.api, required this.services});
  final AppController app;
  final Api api;
  final ServicesModel services;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: app.tab,
        children: [
          HomeScreen(app: app, services: services),
          ServicesScreen(app: app, services: services),
          BookingScreen(app: app, api: api, services: services),
          TrackScreen(app: app, api: api),
          AboutScreen(app: app),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.tab,
        onDestinationSelected: app.goTab,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: app.t('خانه', 'Home')),
          NavigationDestination(icon: const Icon(Icons.photo_camera_outlined), selectedIcon: const Icon(Icons.photo_camera), label: app.t('خدمات', 'Services')),
          NavigationDestination(icon: const Icon(Icons.event_available_outlined), selectedIcon: const Icon(Icons.event_available), label: app.t('رزرو', 'Book')),
          NavigationDestination(icon: const Icon(Icons.search), selectedIcon: const Icon(Icons.manage_search), label: app.t('پیگیری', 'Track')),
          NavigationDestination(icon: const Icon(Icons.info_outline), selectedIcon: const Icon(Icons.info), label: app.t('درباره', 'About')),
        ],
      ),
    );
  }
}
