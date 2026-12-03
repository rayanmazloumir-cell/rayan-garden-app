import 'package:flutter/material.dart';

import 'data/api/api_client.dart';
import 'data/repositories/booking_repository.dart';
import 'screens/diagnostics/diagnostics_screen.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient();
  final state = AppState(repository: ApiBookingRepository(api));
  runApp(DiagnosticsApp(api: api, state: state));
}

class DiagnosticsApp extends StatefulWidget {
  const DiagnosticsApp({super.key, required this.api, required this.state});

  final ApiClient api;
  final AppState state;

  @override
  State<DiagnosticsApp> createState() => _DiagnosticsAppState();
}

class _DiagnosticsAppState extends State<DiagnosticsApp> {
  @override
  void dispose() {
    widget.api.close();
    widget.state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rayan Garden Diagnostics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F5C45)),
        useMaterial3: true,
      ),
      home: DiagnosticsScreen(state: widget.state),
    );
  }
}
