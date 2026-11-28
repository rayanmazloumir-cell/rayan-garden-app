import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/api.dart';

abstract class PrefsStore {
  Future<bool?> loadFa();
  Future<void> saveFa(bool fa);
}

class SharedPrefsStore implements PrefsStore {
  @override
  Future<bool?> loadFa() async => (await SharedPreferences.getInstance()).getBool('fa');
  @override
  Future<void> saveFa(bool fa) async => (await SharedPreferences.getInstance()).setBool('fa', fa);
}

class MemoryStore implements PrefsStore {
  bool? value;
  @override
  Future<bool?> loadFa() async => value;
  @override
  Future<void> saveFa(bool fa) async => value = fa;
}

/// Language, selected tab and "hand-over" requests between screens.
class AppController extends ChangeNotifier {
  AppController({PrefsStore? store}) : _store = store;
  final PrefsStore? _store;

  bool _fa = true;
  bool get isFa => _fa;
  String t(String fa, String en) => _fa ? fa : en;

  Future<void> load() async {
    final v = await _store?.loadFa();
    if (v != null && v != _fa) {
      _fa = v;
      notifyListeners();
    }
  }

  void toggleLang() {
    _fa = !_fa;
    _store?.saveFa(_fa);
    notifyListeners();
  }

  int tab = 0;
  void goTab(int i) {
    if (i == tab) return;
    tab = i;
    notifyListeners();
  }

  // ---- start a booking (optionally with a service already chosen / VIP request)
  int bookingNonce = 0;
  String? pendingService;
  bool pendingVip = false;
  void startBooking({String? serviceId, bool vip = false}) {
    pendingService = serviceId;
    pendingVip = vip;
    bookingNonce++;
    tab = 2;
    notifyListeners();
  }

  // ---- open tracking with the code/phone just received
  int trackNonce = 0;
  String? trackRef;
  String? trackPhone;
  void openTrack({String? ref, String? phone}) {
    trackRef = ref;
    trackPhone = phone;
    trackNonce++;
    tab = 3;
    notifyListeners();
  }
}

/// Shared list of services (one API call used by the Services and Booking tabs).
class ServicesModel extends ChangeNotifier {
  ServicesModel(this.api);
  final Api api;
  List<Service>? items;
  ApiErrorKind? error;
  bool loading = false;
  int _token = 0;

  Future<void> load() async {
    final token = ++_token;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final list = await api.services();
      if (token != _token) return;
      items = list;
    } on ApiException catch (e) {
      if (token != _token) return;
      error = e.kind;
    } catch (_) {
      if (token != _token) return;
      error = ApiErrorKind.server;
    }
    loading = false;
    notifyListeners();
  }
}
