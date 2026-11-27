import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../models/service.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.api, required this.english});
  final RgApiClient api; final bool english;
  @override State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int step = 0;
  List<RgService> services = [];
  RgService? service;
  DateTime? date;
  List<RgSlot> slots = [];
  RgSlot? slot;
  bool loading = false;
  String? error;
  String? reference;
  final name = TextEditingController();
  final phone = TextEditingController();
  final notes = TextEditingController();
  late final Stopwatch elapsed;

  @override void initState() { super.initState(); elapsed = Stopwatch()..start(); _loadServices(); }
  @override void dispose() { name.dispose(); phone.dispose(); notes.dispose(); super.dispose(); }
  String get lang => widget.english ? 'en' : 'fa';
  String get dateParam => '${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}';
  String jalali(DateTime value) { final j = Jalali.fromDateTime(value); return '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}'; }
  String digits(String value) => value.replaceAllMapped(RegExp(r'[0-9]'), (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m.group(0)!)]);

  Future<void> _loadServices() async { try { final result = await widget.api.services(); if (mounted) setState(() => services = result); } catch (e) { if (mounted) setState(() => error = _message(e)); } }
  Future<void> _loadSlots() async { if (service == null || date == null) return; setState(() { loading = true; error = null; slots = []; slot = null; }); try { final result = await widget.api.availability(date: dateParam, service: service!.id); if (mounted) setState(() => slots = result); } catch (e) { if (mounted) setState(() => error = _message(e)); } finally { if (mounted) setState(() => loading = false); } }
  String _message(Object e) => e is RgApiException ? (widget.english ? 'Could not connect to Rayan Garden.' : e.message) : (widget.english ? 'Something went wrong.' : 'خطایی رخ داد.');

  @override Widget build(BuildContext context) {
    if (reference != null) return _Success(reference: reference!, english: widget.english, onAgain: () => setState(() { reference = null; step = 0; service = null; date = null; slot = null; }));
    return ListView(padding: const EdgeInsets.fromLTRB(18, 22, 18, 30), children: [
      Text(widget.english ? 'Online booking' : 'رزرو آنلاین', style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w800, color: AppColors.forest)),
      const SizedBox(height: 7), Text(widget.english ? 'Your time is held for 24 hours after submitting.' : 'با ثبت، این زمان تا ۲۴ ساعت برای شما نگه داشته می‌شود.', style: const TextStyle(color: AppColors.muted)),
      const SizedBox(height: 20), _Steps(current: step, english: widget.english), const SizedBox(height: 20),
      if (error != null) _Error(text: error!),
      if (step == 0) _serviceStep(),
      if (step == 1) _dateStep(),
      if (step == 2) _slotStep(),
      if (step == 3) _detailsStep(),
    ]);
  }

  Widget _serviceStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _Title(widget.english ? 'Choose a service' : 'یک خدمت انتخاب کنید'),
    const SizedBox(height: 10),
    if (services.isEmpty && error == null) const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator(color: AppColors.gold))),
    ...services.map((item) => Card(margin: const EdgeInsets.only(bottom: 10), child: RadioListTile<RgService>(value: item, groupValue: service, activeColor: AppColors.gold, title: Text(item.title(widget.english), style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text('${item.duration} ${widget.english ? 'minutes' : 'دقیقه'}'), onChanged: (value) => setState(() => service = value)))),
    const SizedBox(height: 10), _NextButton(enabled: service != null, label: widget.english ? 'Continue' : 'ادامه', onTap: () => setState(() => step = 1)),
  ]);

  Widget _dateStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _Title(widget.english ? 'Choose a date' : 'تاریخ را انتخاب کنید'),
    const SizedBox(height: 10),
    Card(child: ListTile(leading: const Icon(Icons.calendar_month, color: AppColors.gold), title: Text(date == null ? (widget.english ? 'Select a day' : 'انتخاب روز') : (widget.english ? dateParam : digits(jalali(date!))), style: const TextStyle(fontWeight: FontWeight.w700)), trailing: const Icon(Icons.chevron_left), onTap: _pickDate)),
    const SizedBox(height: 18), _NextButton(enabled: date != null, label: widget.english ? 'Show available times' : 'نمایش ساعت‌های آزاد', onTap: () async { await _loadSlots(); if (mounted) setState(() => step = 2); }),
    TextButton(onPressed: () => setState(() => step = 0), child: Text(widget.english ? 'Back' : 'بازگشت')),
  ]);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showModalBottomSheet<DateTime>(context: context, backgroundColor: AppColors.ivory, builder: (context) => SizedBox(height: 470, child: ListView(padding: const EdgeInsets.all(18), children: [Text(widget.english ? 'Available date range' : 'انتخاب تاریخ شمسی', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.forest)), const SizedBox(height: 12), for (int i = 0; i < 45; i++) Builder(builder: (_) { final d = DateTime(now.year, now.month, now.day + i); return ListTile(title: Text(widget.english ? '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}' : digits(jalali(d))), trailing: const Icon(Icons.chevron_left, size: 18), onTap: () => Navigator.pop(context, d)); })])));
    if (selected != null && mounted) setState(() => date = selected);
  }

  Widget _slotStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _Title(widget.english ? 'Choose a start time' : 'ساعت شروع را انتخاب کنید'),
    const SizedBox(height: 10),
    if (loading) const Center(child: Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator(color: AppColors.gold))),
    if (!loading && slots.isEmpty) Text(widget.english ? 'No available times for this date.' : 'برای این تاریخ ساعتی در دسترس نیست.', style: const TextStyle(color: AppColors.muted)),
    if (!loading) Wrap(spacing: 10, runSpacing: 10, children: slots.map((item) => ChoiceChip(label: Text(item.time), selected: slot == item, onSelected: item.free ? (_) => setState(() => slot = item) : null, selectedColor: AppColors.forest, disabledColor: AppColors.cream, labelStyle: TextStyle(color: item.free ? (slot == item ? Colors.white : AppColors.forest) : AppColors.muted, fontWeight: FontWeight.w700))).toList()),
    const SizedBox(height: 20), _NextButton(enabled: slot != null, label: widget.english ? 'Your information' : 'اطلاعات شما', onTap: () => setState(() => step = 3)),
    TextButton(onPressed: () => setState(() => step = 1), child: Text(widget.english ? 'Back' : 'بازگشت')),
  ]);

  Widget _detailsStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _Title(widget.english ? 'Your information' : 'اطلاعات شما'), const SizedBox(height: 10),
    TextField(controller: name, decoration: InputDecoration(labelText: widget.english ? 'Full name' : 'نام و نام خانوادگی')), const SizedBox(height: 12),
    TextField(controller: phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: widget.english ? 'Mobile number' : 'شماره موبایل', hintText: '0912…')), const SizedBox(height: 12),
    TextField(controller: notes, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: widget.english ? 'Notes (optional)' : 'توضیحات (اختیاری)')), const SizedBox(height: 6),
    Text(widget.english ? 'The booking request is confirmed after contacting you and receiving the deposit.' : 'رزرو پس از تماس ما و پرداخت بیعانه قطعی می‌شود.', style: const TextStyle(color: AppColors.muted, height: 1.7)), const SizedBox(height: 18),
    _NextButton(enabled: !loading, label: loading ? (widget.english ? 'Submitting…' : 'در حال ثبت…') : (widget.english ? 'Submit booking request' : 'ثبت درخواست رزرو'), onTap: _submit),
    TextButton(onPressed: () => setState(() => step = 2), child: Text(widget.english ? 'Back' : 'بازگشت')),
  ]);

  Future<void> _submit() async { if (name.text.trim().length < 2 || phone.text.trim().isEmpty) { setState(() => error = widget.english ? 'Please enter your name and mobile.' : 'نام و شماره موبایل را وارد کنید.'); return; } setState(() { loading = true; error = null; }); try { final result = await widget.api.book(service: service!.id, date: dateParam, time: slot!.time, name: name.text.trim(), phone: phone.text.trim(), notes: notes.text.trim(), lang: lang, elapsed: elapsed.elapsedMilliseconds < 2500 ? 2500 : elapsed.elapsedMilliseconds); if (mounted) setState(() { loading = false; reference = '${result['ref'] ?? ''}'; }); } catch (e) { if (mounted) setState(() { loading = false; error = _message(e); }); } }
}

class _Steps extends StatelessWidget { const _Steps({required this.current, required this.english}); final int current; final bool english; @override Widget build(BuildContext context) { final labels = english ? ['Service', 'Date', 'Time', 'Details'] : ['خدمت', 'روز', 'ساعت', 'اطلاعات']; return Row(children: List.generate(4, (i) => Expanded(child: Column(children: [CircleAvatar(radius: 16, backgroundColor: i <= current ? AppColors.forest : AppColors.sand, child: Text('${i + 1}', style: TextStyle(color: i <= current ? Colors.white : AppColors.muted, fontWeight: FontWeight.w700))), const SizedBox(height: 5), Text(labels[i], style: TextStyle(fontSize: 11, color: i <= current ? AppColors.forest : AppColors.muted))])))); } }
class _Title extends StatelessWidget { const _Title(this.text); final String text; @override Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.forest)); }
class _NextButton extends StatelessWidget { const _NextButton({required this.enabled, required this.label, required this.onTap}); final bool enabled; final String label; final VoidCallback onTap; @override Widget build(BuildContext context) => SizedBox(width: double.infinity, child: ElevatedButton(onPressed: enabled ? onTap : null, child: Text(label))); }
class _Error extends StatelessWidget { const _Error({required this.text}); final String text; @override Widget build(BuildContext context) => Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFFBEAEA), border: Border.all(color: const Color(0xFFE0B4B4)), borderRadius: BorderRadius.circular(4)), child: Text(text, style: const TextStyle(color: Color(0xFF7A2323)))); }
class _Success extends StatelessWidget { const _Success({required this.reference, required this.english, required this.onAgain}); final String reference; final bool english; final VoidCallback onAgain; @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.check_circle_outline, color: AppColors.gold, size: 76), const SizedBox(height: 16), Text(english ? 'Your request was submitted' : 'درخواست شما ثبت شد', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.forest), textAlign: TextAlign.center), const SizedBox(height: 18), Text(english ? 'Tracking code' : 'کد پیگیری', style: const TextStyle(color: AppColors.muted)), const SizedBox(height: 4), SelectableText(reference, style: const TextStyle(fontSize: 29, letterSpacing: 5, fontWeight: FontWeight.w800, color: AppColors.forest)), const SizedBox(height: 12), Text(english ? 'Keep this code. SMS is sent by the website server when configured.' : 'این کد را نگه دارید. پیامک در صورت تنظیم بودن از سمت سرور سایت ارسال می‌شود.', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.7)), const SizedBox(height: 26), SizedBox(width: double.infinity, child: OutlinedButton(onPressed: onAgain, child: Text(english ? 'Make another booking' : 'رزرو جدید')))]))); }
