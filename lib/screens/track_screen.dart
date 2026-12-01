import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../core/jalali.dart';
import '../data/api.dart';
import '../data/content.dart';
import '../widgets/widgets.dart';

/// Look up one booking with its tracking code AND the phone number used (same rule as the website).
class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key, required this.app, required this.api});
  final AppController app;
  final Api api;

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  final _ref = TextEditingController();
  final _phone = TextEditingController();
  bool _loading = false;
  bool _showErrors = false;
  ApiErrorKind? _error;
  TrackResult? _result;
  int _seenNonce = 0;

  AppController get app => widget.app;

  @override
  void initState() {
    super.initState();
    _seenNonce = app.trackNonce;
    app.addListener(_onApp);
  }

  @override
  void dispose() {
    app.removeListener(_onApp);
    _ref.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _onApp() {
    if (!mounted || app.trackNonce == _seenNonce) return;
    _seenNonce = app.trackNonce;
    setState(() {
      _ref.text = app.trackRef ?? '';
      _phone.text = app.trackPhone ?? '';
      _result = null;
      _error = null;
    });
    if (app.trackRef != null && app.trackPhone != null) _search();
  }

  String get _cleanRef => toLatinDigits(_ref.text).replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();

  Future<void> _search() async {
    if (_loading) return;
    final phone = normalizePhone(_phone.text);
    if (_cleanRef.isEmpty || phone == null) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final r = await widget.api.track(_cleanRef, phone);
      if (!mounted) return;
      setState(() {
        _result = r;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.kind;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = ApiErrorKind.server;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final refBad = _showErrors && _cleanRef.isEmpty;
    final phoneBad = _showErrors && normalizePhone(_phone.text) == null;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const Key('track-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ScreenTitle(
            title: app.t('پیگیری رزرو', 'Track a booking'),
            subtitle: app.t('کد پیگیری و شمارهٔ موبایلی که با آن رزرو کرده‌اید را وارد کنید.', 'Enter your tracking code and the mobile number you booked with.'),
          ),
          TextField(
            key: const Key('track-ref'),
            controller: _ref,
            textCapitalization: TextCapitalization.characters,
            textDirection: TextDirection.ltr,
            textAlign: app.isFa ? TextAlign.right : TextAlign.left,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: app.t('کد پیگیری', 'Tracking code'), errorText: refBad ? app.t('کد پیگیری را وارد کنید.', 'Enter the tracking code.') : null),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('track-phone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textAlign: app.isFa ? TextAlign.right : TextAlign.left,
            decoration: InputDecoration(labelText: app.t('شمارهٔ موبایل', 'Mobile number'), hintText: '09123456789', errorText: phoneBad ? app.t('شمارهٔ موبایل معتبر وارد کنید.', 'Enter a valid mobile number.') : null),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('track-submit'),
            onPressed: _loading ? null : _search,
            child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: C.ivory)) : Text(app.t('پیگیری', 'Track')),
          ),
          const SizedBox(height: 16),
          if (_error != null) ErrorBox(message: errorText(app, _error!)),
          if (_result != null) _resultCard(_result!),
          const SizedBox(height: 16),
          OutlinedButton(key: const Key('track-call'), onPressed: () => openUrl(context, app, Contact.phoneUri), child: Text(app.t('تماس با ما', 'Call us'))),
        ]),
      ),
    );
  }

  Widget _resultCard(TrackResult r) {
    final name = app.isFa ? (r.serviceFa.isNotEmpty ? r.serviceFa : r.serviceEn) : (r.serviceEn.isNotEmpty ? r.serviceEn : r.serviceFa);
    final jd = r.jdate.isNotEmpty ? digits(r.jdate, app.isFa) : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.gold)),
      child: Column(children: [
        InfoRow(app.t('کد پیگیری', 'Code'), r.ref),
        InfoRow(app.t('خدمت', 'Service'), name),
        InfoRow(app.t('روز', 'Day'), jd.isEmpty ? r.date : '$jd  (${r.date})'),
        InfoRow(app.t('ساعت', 'Time'), digits('${r.start} – ${r.end}', app.isFa)),
        if (r.bookingType == 'vip') InfoRow(app.t('نوع رزرو', 'Booking type'), app.t('VIP', 'VIP')),
        InfoRow(app.t('وضعیت', 'Status'), statusText(app, r.status)),
        if (r.depositAmount > 0) InfoRow(app.t('بیعانه', 'Deposit'), digits('${r.depositAmount}', app.isFa)),
      ]),
    );
  }
}
