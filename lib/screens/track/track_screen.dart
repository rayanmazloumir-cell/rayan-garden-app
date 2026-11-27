import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key, required this.api, required this.english});
  final RgApiClient api; final bool english;
  @override State<TrackScreen> createState() => _TrackScreenState();
}
class _TrackScreenState extends State<TrackScreen> {
  final ref = TextEditingController(); final phone = TextEditingController();
  bool loading = false; String? error; Map<String, dynamic>? booking;
  @override void dispose() { ref.dispose(); phone.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 24, 18, 30), children: [
    Text(widget.english ? 'Track your booking' : 'پیگیری رزرو', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.forest)),
    const SizedBox(height: 8), Text(widget.english ? 'Enter your tracking code and mobile number.' : 'کد پیگیری و شماره موبایلی که با آن رزرو کرده‌اید را وارد کنید.', style: const TextStyle(color: AppColors.muted, height: 1.7)),
    const SizedBox(height: 22), TextField(controller: ref, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: widget.english ? 'Tracking code' : 'کد پیگیری')), const SizedBox(height: 12), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: widget.english ? 'Mobile number' : 'شماره موبایل')), const SizedBox(height: 18),
    if (error != null) Text(error!, style: const TextStyle(color: Color(0xFF9B2C2C))), const SizedBox(height: 8),
    ElevatedButton(onPressed: loading ? null : _track, child: Text(loading ? (widget.english ? 'Searching…' : 'در حال بررسی…') : (widget.english ? 'Track booking' : 'پیگیری رزرو'))),
    if (booking != null) _Result(data: booking!, english: widget.english),
  ]);
  Future<void> _track() async { setState(() { loading = true; error = null; booking = null; }); try { final result = await widget.api.track(ref: ref.text, phone: phone.text); if (mounted) setState(() => booking = result); } catch (e) { if (mounted) setState(() => error = e is RgApiException ? (widget.english ? 'Booking not found.' : e.message) : 'خطا'); } finally { if (mounted) setState(() => loading = false); } }
}
class _Result extends StatelessWidget { const _Result({required this.data, required this.english}); final Map<String, dynamic> data; final bool english; @override Widget build(BuildContext context) { final service = data['service'] as Map<String, dynamic>? ?? {}; return Card(margin: const EdgeInsets.only(top: 24), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(english ? '${service['en'] ?? ''}' : '${service['fa'] ?? ''}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.forest)), const Divider(height: 26), _row(english ? 'Date' : 'تاریخ', '${data['jdate'] ?? data['date'] ?? ''}'), _row(english ? 'Time' : 'ساعت', '${data['start'] ?? ''} – ${data['end'] ?? ''}'), _row(english ? 'Status' : 'وضعیت', _status('${data['status'] ?? ''}', english))]))); }
  Widget _row(String a, String b) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(a, style: const TextStyle(color: AppColors.muted)), Text(b, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.forest))]));
  String _status(String s, bool en) => {'pending': en ? 'Pending' : 'در انتظار تأیید', 'confirmed': en ? 'Confirmed' : 'تأیید شده', 'cancelled': en ? 'Cancelled' : 'لغو شده', 'completed': en ? 'Completed' : 'انجام شده', 'expired': en ? 'Expired' : 'منقضی شده'}[s] ?? s;
}
