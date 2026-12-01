import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../core/jalali.dart';
import '../data/api.dart';
import '../data/content.dart';
import '../widgets/widgets.dart';

/// Four steps: service -> day & time -> your details -> review & send.
/// Free times come only from the website API; one tap sends exactly one request (button locks while sending).
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.app, required this.api, required this.services});
  final AppController app;
  final Api api;
  final ServicesModel services;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> with WidgetsBindingObserver {
  int _step = 0;
  Service? _service;
  String? _wantedId;
  // Always "now": the app can stay open across midnight, so these are not frozen at start-up.
  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime get _lastDay {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 120);
  }

  late DateTime _dayStamp;
  late int _y;
  late int _m;
  DateTime? _date;
  String? _time;
  List<Slot>? _slots;
  ApiErrorKind? _slotsError;
  bool _slotsLoading = false;
  int _slotToken = 0;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  bool _showErrors = false;
  bool _vip = false;
  DateTime? _formOpened;
  bool _submitting = false;
  String? _idempotencyKey;
  ApiErrorKind? _submitError;
  BookingResult? _result;
  int _seenNonce = 0;

  AppController get app => widget.app;

  @override
  void initState() {
    super.initState();
    _dayStamp = _today;
    final j = gToJ(_dayStamp.year, _dayStamp.month, _dayStamp.day);
    _y = j[0];
    _m = j[1];
    _seenNonce = app.bookingNonce;
    WidgetsBinding.instance.addObserver(this);
    app.addListener(_onApp);
    widget.services.addListener(_onServices);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDay();
  }

  /// After the day changed (app left open overnight): show the current month again and drop a chosen day that is now in the past.
  void _refreshDay() {
    if (!mounted) return;
    final t = _today;
    if (sameDay(t, _dayStamp)) return;
    _dayStamp = t;
    setState(() {
      final j = gToJ(t.year, t.month, t.day);
      _y = j[0];
      _m = j[1];
      final d = _date;
      if (d != null && d.isBefore(t)) {
        _date = null;
        _time = null;
        _slots = null;
        _slotsError = null;
        _slotsLoading = false;
        _slotToken++;
        if (_result == null && _step > 1) _step = 1;
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    app.removeListener(_onApp);
    widget.services.removeListener(_onServices);
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _onApp() {
    if (!mounted) return;
    if (app.bookingNonce != _seenNonce) {
      _seenNonce = app.bookingNonce;
      _begin(app.pendingService, app.pendingVip);
    }
  }

  void _onServices() {
    if (!mounted) return;
    setState(_applyWanted);
  }

  void _applyWanted() {
    final id = _wantedId;
    final list = widget.services.items;
    if (id == null || list == null) return;
    _wantedId = null;
    for (final s in list) {
      if (s.id == id) {
        _service = s;
        _step = 1;
        return;
      }
    }
  }

  void _begin(String? serviceId, bool vip) {
    setState(() {
      _step = 0;
      _service = null;
      _date = null;
      _time = null;
      _slots = null;
      _slotsError = null;
      _slotsLoading = false;
      _slotToken++;
      _result = null;
      _submitError = null;
      _submitting = false;
      _idempotencyKey = null;
      _showErrors = false;
      _formOpened = null;
      _vip = vip;
      _notes.text = vip ? app.t('درخواست VIP — ', 'VIP request — ') : '';
      _wantedId = serviceId;
      _applyWanted();
    });
  }

  void _selectService(Service s) {
    setState(() {
      if (_service?.id != s.id) {
        _date = null;
        _time = null;
        _slots = null;
        _slotsError = null;
        _slotToken++;
      }
      _service = s;
      _idempotencyKey = null;
      _submitError = null;
    });
  }

  Future<void> _selectDate(DateTime d) async {
    setState(() {
      _date = d;
      _time = null;
      _idempotencyKey = null;
      _submitError = null;
    });
    await _loadSlots();
  }

  Future<void> _loadSlots() async {
    final svc = _service;
    final date = _date;
    if (svc == null || date == null) return;
    final token = ++_slotToken;
    setState(() {
      _slotsLoading = true;
      _slotsError = null;
      _slots = null;
    });
    try {
      final list = await widget.api.slots(isoDate(date), svc.id);
      if (!mounted || token != _slotToken) return;
      setState(() {
        _slots = list;
        _slotsLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || token != _slotToken) return;
      setState(() {
        _slotsError = e.kind;
        _slotsLoading = false;
      });
    } catch (_) {
      if (!mounted || token != _slotToken) return;
      setState(() {
        _slotsError = ApiErrorKind.server;
        _slotsLoading = false;
      });
    }
  }

  void _prevMonth() => setState(() {
        if (_m == 1) {
          _y--;
          _m = 12;
        } else {
          _m--;
        }
      });

  void _nextMonth() => setState(() {
        if (_m == 12) {
          _y++;
          _m = 1;
        } else {
          _m++;
        }
      });

  bool get _detailsValid => _name.text.trim().length >= 2 && normalizePhone(_phone.text) != null;

  void _next() {
    if (_step == 2) {
      setState(() => _showErrors = true);
      if (!_detailsValid) return;
    }
    setState(() {
      _step++;
      _submitError = null;
      if (_step == 2) _formOpened ??= DateTime.now();
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final svc = _service;
    final date = _date;
    final time = _time;
    final phone = normalizePhone(_phone.text);
    if (svc == null || date == null || time == null || phone == null) return;
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    final opened = _formOpened ?? DateTime.now();
    final elapsed = DateTime.now().difference(opened).inMilliseconds;
    final now = DateTime.now();
    _idempotencyKey ??= 'rg-${now.microsecondsSinceEpoch.toRadixString(36)}-${now.millisecondsSinceEpoch.toRadixString(36)}';
    try {
      final r = await widget.api.book(
        service: svc.id,
        date: isoDate(date),
        time: time,
        name: _name.text.trim(),
        phone: phone,
        notes: _notes.text.trim(),
        lang: app.isFa ? 'fa' : 'en',
        elapsedMs: elapsed,
        idempotencyKey: _idempotencyKey,
        bookingType: _vip ? 'vip' : 'standard',
        vipDetails: _vip ? {'notes': _notes.text.trim()} : null,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _result = r;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = e.kind;
        if (e.kind == ApiErrorKind.taken) {
          _step = 1;
          _time = null;
        }
      });
      if (e.kind == ApiErrorKind.taken) await _loadSlots();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = ApiErrorKind.server;
      });
    }
  }

  String _serviceName(Service s) {
    final info = infoFor(s.id);
    return app.isFa ? (s.fa.isNotEmpty ? s.fa : info.nameFa) : (s.en.isNotEmpty ? s.en : info.nameEn);
  }

  String _dateText(DateTime d) => '${digits(jalaliText(d), app.isFa)}  (${isoDate(d)})';

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const Key('booking-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ScreenTitle(
            title: app.t('رزرو آنلاین', 'Book online'),
            subtitle: app.t('خدمت، روز و ساعت را انتخاب کنید. ساعت‌های پر نمایش داده نمی‌شوند و دو نفر نمی‌توانند یک زمان را رزرو کنند.', 'Choose a service, day and time. Taken times are not shown and two people cannot book the same time.'),
          ),
          if (_result != null) _done(_result!) else ...[_progress(), const SizedBox(height: 16), _stepBody(), const SizedBox(height: 16), _navRow()],
        ]),
      ),
    );
  }

  Widget _progress() {
    final titles = [
      app.t('خدمت', 'Service'),
      app.t('روز و ساعت', 'Day & time'),
      app.t('اطلاعات', 'Details'),
      app.t('تأیید', 'Review'),
    ];
    return Row(children: [
      for (var i = 0; i < titles.length; i++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(children: [
              Container(height: 4, decoration: BoxDecoration(color: i <= _step ? C.gold : C.line, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 4),
              Text(titles[i], style: TextStyle(fontSize: 11.5, fontWeight: i == _step ? FontWeight.w800 : FontWeight.w500, color: i == _step ? C.forest : C.muted)),
            ]),
          ),
        ),
    ]);
  }

  Widget _stepTitle(String fa, String en) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(app.t(fa, en), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.forest)),
      );

  Widget _stepBody() {
    switch (_step) {
      case 0:
        return _serviceStep();
      case 1:
        return _dateStep();
      case 2:
        return _detailsStep();
      default:
        return _reviewStep();
    }
  }

  Widget _serviceStep() {
    final sv = widget.services;
    final items = sv.items;
    Widget body;
    if (items == null && sv.loading) {
      body = const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
    } else if (items == null) {
      body = ErrorBox(message: errorText(app, sv.error ?? ApiErrorKind.server), onRetry: sv.load, retryLabel: app.t('تلاش دوباره', 'Try again'));
    } else if (items.isEmpty) {
      body = Text(app.t('در حال حاضر خدمتی برای رزرو آنلاین موجود نیست. لطفاً تماس بگیرید.', 'No services are available for online booking right now. Please call us.'));
    } else {
      body = Column(children: [for (final s in items) _serviceTile(s)]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_stepTitle('انتخاب خدمت', 'Choose a service'), body]);
  }

  Widget _serviceTile(Service s) {
    final sel = _service?.id == s.id;
    return InkWell(
      key: Key('svc-pick-${s.id}'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => _selectService(s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: sel ? C.gold : C.line, width: sel ? 2 : 1)),
        child: Row(children: [
          Asset(infoFor(s.id).image, width: 84, height: 84),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_serviceName(s), style: const TextStyle(fontWeight: FontWeight.w800, color: C.forest)),
                const SizedBox(height: 4),
                Text(durationText(app, s.dur), style: const TextStyle(fontSize: 12.5, color: C.muted)),
              ]),
            ),
          ),
          if (sel) const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.check_circle, color: C.gold)),
        ]),
      ),
    );
  }

  Widget _dateStep() {
    final last = gToJ(_lastDay.year, _lastDay.month, _lastDay.day);
    final today = gToJ(_today.year, _today.month, _today.day);
    final cur = _y * 12 + _m;
    final canPrev = cur > today[0] * 12 + today[1];
    final canNext = cur < last[0] * 12 + last[1];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _stepTitle('انتخاب روز و ساعت', 'Choose day and time'),
      if (_service != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_serviceName(_service!), style: const TextStyle(color: C.goldDark, fontWeight: FontWeight.w700))),
      JalaliCalendar(
        year: _y,
        month: _m,
        today: _today,
        lastDay: _lastDay,
        selected: _date,
        isFa: app.isFa,
        onSelect: _selectDate,
        onPrev: canPrev ? _prevMonth : null,
        onNext: canNext ? _nextMonth : null,
      ),
      const SizedBox(height: 16),
      Text(app.t('ساعت شروع', 'Start time'), style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      _slotsView(),
      if (_submitError != null) ...[const SizedBox(height: 12), ErrorBox(message: errorText(app, _submitError!))],
    ]);
  }

  Widget _slotsView() {
    if (_date == null) return Text(app.t('ابتدا روز را انتخاب کنید.', 'Choose a day first.'), style: const TextStyle(color: C.muted));
    if (_slotsLoading) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    if (_slotsError != null) return ErrorBox(message: errorText(app, _slotsError!), onRetry: _loadSlots, retryLabel: app.t('تلاش دوباره', 'Try again'));
    final free = (_slots ?? const <Slot>[]).where((s) => s.free).toList();
    if (free.isEmpty) return Text(app.t('برای این روز ساعت آزادی نیست. روز دیگری را انتخاب کنید.', 'No free times on this day. Choose another day.'), style: const TextStyle(color: C.muted));
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final s in free)
        ChoiceChip(
          key: Key('slot-${s.time}'),
          label: Text(digits(s.time, app.isFa)),
          selected: _time == s.time,
          showCheckmark: false,
          selectedColor: C.forest,
          labelStyle: TextStyle(color: _time == s.time ? C.ivory : C.ink, fontWeight: FontWeight.w700),
          onSelected: (_) => setState(() {
            _time = s.time;
            _idempotencyKey = null;
            _submitError = null;
          }),
        ),
    ]);
  }

  Widget _detailsStep() {
    final nameBad = _showErrors && _name.text.trim().length < 2;
    final phoneBad = _showErrors && normalizePhone(_phone.text) == null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _stepTitle('اطلاعات شما', 'Your details'),
      if (_vip)
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(10), border: Border.all(color: C.gold)),
          child: Text(app.t('درخواست VIP: تیم باغ پس از ثبت با شما هماهنگ می‌کند.', 'VIP request: the garden team will coordinate with you after you submit.'), style: const TextStyle(height: 1.6)),
        ),
      TextField(
        key: const Key('name'),
        controller: _name,
        textInputAction: TextInputAction.next,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: app.t('نام و نام خانوادگی', 'Full name'), errorText: nameBad ? app.t('نام را وارد کنید.', 'Please enter your name.') : null),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('phone'),
        controller: _phone,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        textAlign: app.isFa ? TextAlign.right : TextAlign.left,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: app.t('شمارهٔ موبایل', 'Mobile number'), hintText: '09123456789', errorText: phoneBad ? app.t('شمارهٔ موبایل معتبر وارد کنید (مثلاً ۰۹۱۲۳۴۵۶۷۸۹).', 'Enter a valid Iranian mobile number (e.g. 09123456789).') : null),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('notes'),
        controller: _notes,
        maxLines: 3,
        maxLength: 500,
        decoration: InputDecoration(labelText: app.t('توضیحات (اختیاری)', 'Notes (optional)')),
      ),
    ]);
  }

  Widget _reviewStep() {
    final s = _service;
    final d = _date;
    final t = _time;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _stepTitle('بررسی و ثبت', 'Review and send'),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
        child: Column(children: [
          InfoRow(app.t('خدمت', 'Service'), s == null ? '—' : _serviceName(s)),
          InfoRow(app.t('روز', 'Day'), d == null ? '—' : _dateText(d)),
          InfoRow(app.t('ساعت', 'Time'), t == null ? '—' : digits(t, app.isFa)),
          InfoRow(app.t('مدت', 'Duration'), s == null ? '—' : durationText(app, s.dur)),
          InfoRow(app.t('نام', 'Name'), _name.text.trim()),
          InfoRow(app.t('موبایل', 'Mobile'), digits(normalizePhone(_phone.text) ?? _phone.text, app.isFa)),
          if (_notes.text.trim().isNotEmpty) InfoRow(app.t('توضیحات', 'Notes'), _notes.text.trim()),
        ]),
      ),
      const SizedBox(height: 12),
      Text(
        app.t('با ثبت، این زمان تا ۲۴ ساعت برای شما نگه داشته می‌شود. رزرو پس از تماس ما و پرداخت بیعانه قطعی می‌شود.', 'Once sent, this time is held for you for 24 hours. The booking is confirmed after we contact you and the deposit is paid.'),
        style: const TextStyle(color: C.muted, height: 1.7, fontSize: 13.5),
      ),
      if (_submitError != null) ...[const SizedBox(height: 12), ErrorBox(message: _submitErrorText())],
    ]);
  }

  /// A lost connection or timeout while sending may still have reached the server, so say so instead of inviting a blind retry.
  String _submitErrorText() {
    final k = _submitError!;
    if (k == ApiErrorKind.network) {
      return app.t(
        'پاسخی از سرور نرسید. ممکن است درخواست ثبت شده باشد. پیش از ارسال دوباره، اتصال اینترنت را بررسی کنید و با تماس تلفنی یا بخش «پیگیری» مطمئن شوید.',
        'No answer from the server. Your request may already have been received. Before sending again, check your connection and confirm by phone or in the Track tab.',
      );
    }
    return errorText(app, k);
  }

  Widget _navRow() {
    final last = _step == 3;
    final canNext = _step == 0 ? _service != null : (_step == 1 ? (_date != null && _time != null) : true);
    return Row(children: [
      if (_step > 0)
        Expanded(
          child: OutlinedButton(
            key: const Key('back'),
            onPressed: _submitting ? null : () => setState(() {
              _step--;
              _submitError = null;
            }),
            child: Text(app.t('قبلی', 'Back')),
          ),
        ),
      if (_step > 0) const SizedBox(width: 10),
      Expanded(
        flex: 2,
        child: last
            ? FilledButton(
                key: const Key('submit'),
                style: FilledButton.styleFrom(backgroundColor: C.gold),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: C.ivory))
                    : Text(app.t('ثبت درخواست رزرو', 'Send booking request')),
              )
            : FilledButton(key: const Key('next'), onPressed: canNext ? _next : null, child: Text(app.t('بعدی', 'Next'))),
      ),
    ]);
  }

  Widget _done(BookingResult r) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.gold)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.check_circle_outline, size: 44, color: C.ok),
        const SizedBox(height: 8),
        Text(app.t('درخواست رزرو شما ثبت شد', 'Your booking request was sent'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: C.forest)),
        const SizedBox(height: 14),
        Text(app.t('کد پیگیری', 'Tracking code'), textAlign: TextAlign.center, style: const TextStyle(color: C.muted)),
        const SizedBox(height: 4),
        SelectableText(r.ref, key: const Key('ref-code'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 30, letterSpacing: 3, fontWeight: FontWeight.w800, color: C.goldDark)),
        const SizedBox(height: 4),
        TextButton.icon(
          key: const Key('copy-ref'),
          onPressed: () async {
            var copied = true;
            try {
              await Clipboard.setData(ClipboardData(text: r.ref));
            } catch (_) {
              copied = false;
            }
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(copied ? app.t('کد کپی شد.', 'Code copied.') : app.t('کپی ممکن نشد؛ کد را یادداشت کنید.', 'Could not copy; please note the code.'))));
          },
          icon: const Icon(Icons.copy, size: 16),
          label: Text(app.t('کپی کد', 'Copy code')),
        ),
        const SizedBox(height: 8),
        Text(
          app.t('این زمان تا ۲۴ ساعت برای شما نگه داشته می‌شود. رزرو پس از تماس ما و پرداخت بیعانه قطعی می‌شود. کد پیگیری را نگه دارید.', 'This time is held for you for 24 hours. The booking is confirmed after we contact you and the deposit is paid. Keep your tracking code.'),
          style: const TextStyle(color: C.muted, height: 1.7, fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        if (r.payUrl != null && r.deposit > 0) ...[
          FilledButton(key: const Key('pay'), style: FilledButton.styleFrom(backgroundColor: C.gold), onPressed: () => openUrl(context, app, r.payUrl!), child: Text(app.t('پرداخت بیعانه', 'Pay deposit'))),
          const SizedBox(height: 10),
        ],
        FilledButton(key: const Key('done-track'), onPressed: () => app.openTrack(ref: r.ref, phone: normalizePhone(_phone.text)), child: Text(app.t('پیگیری این رزرو', 'Track this booking'))),
        const SizedBox(height: 10),
        OutlinedButton(key: const Key('done-new'), onPressed: () => _begin(null, false), child: Text(app.t('رزرو جدید', 'New booking'))),
        const SizedBox(height: 10),
        OutlinedButton(key: const Key('done-directions'), onPressed: () => showDirectionsPicker(context, app), child: Text(app.t('مسیریابی به باغ', 'Directions to the garden'))),
        const SizedBox(height: 10),
        OutlinedButton(key: const Key('done-call'), onPressed: () => openUrl(context, app, Contact.phoneUri), child: Text(app.t('تماس تلفنی', 'Call us'))),
      ]),
    );
  }
}
