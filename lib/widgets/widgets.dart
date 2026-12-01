import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../core/jalali.dart';
import '../data/api.dart';
import '../data/content.dart';

/// Image from assets/img (the website's own photos). Falls back to a plain block if a file is missing.
class Asset extends StatelessWidget {
  const Asset(this.name, {super.key, this.fit = BoxFit.cover, this.width, this.height});
  final String name;
  final BoxFit fit;
  final double? width, height;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/img/$name',
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stack) => Container(width: width, height: height, color: C.cream),
      );
}

Future<void> openUrl(BuildContext context, AppController app, String url) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.t('باز کردن ممکن نشد.', 'Could not open this.'))));
  }
}


class GardenRoute {
  const GardenRoute({required this.nameFa, required this.nameEn, required this.icon, required this.appUrl, required this.webUrl});
  final String nameFa, nameEn, appUrl, webUrl;
  final IconData icon;
}

List<GardenRoute> gardenRoutes() {
  const lat = Contact.gardenLatitude;
  const lng = Contact.gardenLongitude;
  final destination = '$lat,$lng';
  return [
    GardenRoute(
      nameFa: 'گوگل مپس', nameEn: 'Google Maps', icon: Icons.map_outlined,
      appUrl: 'comgooglemaps://?daddr=$destination&directionsmode=driving',
      webUrl: 'https://www.google.com/maps/dir/?api=1&destination=$destination',
    ),
    GardenRoute(
      nameFa: 'نشان', nameEn: 'Neshan', icon: Icons.navigation_outlined,
      appUrl: 'neshan://navigation?destination.latitude=$lat&destination.longitude=$lng',
      webUrl: 'https://neshan.org/maps/@$lat,$lng,17z',
    ),
    GardenRoute(
      nameFa: 'بلد', nameEn: 'Balad', icon: Icons.explore_outlined,
      appUrl: 'balad://route?destination=$destination',
      webUrl: 'https://balad.ir/?latitude=$lat&longitude=$lng',
    ),
    GardenRoute(
      nameFa: 'ویز', nameEn: 'Waze', icon: Icons.directions_car_outlined,
      appUrl: 'waze://?ll=${Uri.encodeComponent(destination)}&navigate=yes',
      webUrl: 'https://www.waze.com/ul?ll=${Uri.encodeComponent(destination)}&navigate=yes',
    ),
  ];
}

Future<void> openGardenRoute(BuildContext context, AppController app, GardenRoute route) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(route.appUrl), mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    try {
      opened = await launchUrl(Uri.parse(route.webUrl), mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.t('باز کردن مسیریاب ممکن نشد.', 'Could not open the navigation app or web map.'))));
  }
}

Future<void> showDirectionsPicker(BuildContext context, AppController app) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(app.t('انتخاب مسیریاب', 'Choose navigation app'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.forest)),
            ),
          ),
          ...gardenRoutes().map((route) => ListTile(
                leading: Icon(route.icon, color: C.forest),
                title: Text(app.t(route.nameFa, route.nameEn)),
                subtitle: Text(app.t('باز کردن اپ و در صورت نبودن، نسخه وب', 'Open the app, or use the web fallback')),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  openGardenRoute(context, app, route);
                },
              )),
        ]),
      ),
    ),
  );
}

String errorText(AppController app, ApiErrorKind k) => switch (k) {
      ApiErrorKind.network => app.t('ارتباط با سرور برقرار نشد. اینترنت خود را بررسی کنید و دوباره تلاش کنید.', 'Could not reach the server. Check your connection and try again.'),
      ApiErrorKind.taken => app.t('این ساعت همین حالا رزرو شد. لطفاً ساعت دیگری انتخاب کنید.', 'This time was just taken. Please choose another time.'),
      ApiErrorKind.rate => app.t('تعداد درخواست‌ها زیاد است. کمی بعد دوباره تلاش کنید.', 'Too many requests. Please try again a little later.'),
      ApiErrorKind.invalid => app.t('اطلاعات واردشده معتبر نیست. موارد را بررسی کنید.', 'Some of the information is not valid. Please check it.'),
      ApiErrorKind.conflict => app.t('این درخواست با اطلاعات دیگری قبلاً ثبت شده است. لطفاً رزرو را از بخش پیگیری بررسی کنید.', 'This request key was already used with different details. Check the booking in Track.'),
      ApiErrorKind.notFound => app.t('رزروی با این کد پیگیری و شماره موبایل پیدا نشد.', 'No booking found for this code and phone number.'),
      ApiErrorKind.server => app.t('خطای سرور. کمی بعد دوباره تلاش کنید.', 'Server error. Please try again shortly.'),
    };

String durationText(AppController app, int min) {
  final h = min ~/ 60, m = min % 60;
  if (app.isFa) {
    if (h == 0) return digits('$m دقیقه', true);
    if (m == 0) return digits('$h ساعت', true);
    return digits('$h ساعت و $m دقیقه', true);
  }
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m min';
}

String statusText(AppController app, String s) => switch (s) {
      'pending' => app.t('در انتظار تأیید', 'Pending'),
      'confirmed' => app.t('تأیید شده', 'Confirmed'),
      'cancelled' => app.t('لغو شده', 'Cancelled'),
      'completed' => app.t('انجام شده', 'Completed'),
      'expired' => app.t('منقضی شده', 'Expired'),
      _ => s,
    };

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(children: [
          const ClipOval(child: Asset('emblem.jpg', width: 46, height: 46)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(app.t('رایان گاردن', 'Rayan Garden'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text(app.t('باغ عکاسی و کافه', 'Photography garden & cafe'), style: const TextStyle(fontSize: 12, color: C.goldDark)),
            ]),
          ),
          OutlinedButton(
            key: const Key('lang-toggle'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(56, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
            onPressed: app.toggleLang,
            child: Text(app.isFa ? 'EN' : 'فا'),
          ),
        ]),
      );
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.forest)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: const TextStyle(fontSize: 14, height: 1.7, color: C.muted)),
          ],
        ]),
      );
}

class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.eyebrow, required this.title, this.subtitle});
  final String eyebrow, title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eyebrow, style: const TextStyle(fontSize: 12.5, color: C.gold, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 21, height: 1.5, fontWeight: FontWeight.w800, color: C.forest)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: const TextStyle(fontSize: 14, height: 1.7, color: C.muted)),
          ],
        ]),
      );
}

class ErrorBox extends StatelessWidget {
  const ErrorBox({super.key, required this.message, this.onRetry, this.retryLabel = ''});
  final String message, retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFF8E9E7), border: Border.all(color: C.danger.withAlpha(120)), borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(message, style: const TextStyle(color: C.danger, height: 1.7)),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(key: const Key('retry'), onPressed: onRetry, child: Text(retryLabel)),
          ],
        ]),
      );
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});
  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 96, child: Text(label, style: const TextStyle(color: C.muted))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.5))),
        ]),
      );
}

/// Call / map / WhatsApp / Instagram / e-mail buttons (all real links from the website).
class ContactButtons extends StatelessWidget {
  const ContactButtons({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    Widget b(String key, IconData icon, String label, String url) => OutlinedButton.icon(
          key: Key(key),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
          onPressed: () => openUrl(context, app, url),
          icon: Icon(icon, size: 18),
          label: Text(label),
        );
    return Wrap(spacing: 8, runSpacing: 8, children: [
      b('c-call', Icons.call_outlined, app.t('تماس تلفنی', 'Call'), Contact.phoneUri),
      OutlinedButton.icon(
        key: const Key('c-map'),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
        onPressed: () => showDirectionsPicker(context, app),
        icon: const Icon(Icons.map_outlined, size: 18),
        label: Text(app.t('مسیریابی', 'Directions')),
      ),
      b('c-wa', Icons.chat_bubble_outline, app.t('واتساپ', 'WhatsApp'), Contact.whatsapp),
      b('c-ig', Icons.camera_alt_outlined, app.t('اینستاگرام', 'Instagram'), Contact.instagram),
      b('c-mail', Icons.mail_outline, app.t('ایمیل', 'E-mail'), Contact.emailUri),
    ]);
  }
}

void openImageViewer(BuildContext context, String name) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (ctx) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Center(child: InteractiveViewer(minScale: 1, maxScale: 4, child: Asset(name, fit: BoxFit.contain))),
    ),
  ));
}

/// Jalali month grid. Always laid out right-to-left (Saturday first), like the website.
class JalaliCalendar extends StatelessWidget {
  const JalaliCalendar({
    super.key,
    required this.year,
    required this.month,
    required this.today,
    required this.lastDay,
    required this.selected,
    required this.onSelect,
    required this.onPrev,
    required this.onNext,
    required this.isFa,
  });
  final int year, month;
  final DateTime today, lastDay;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback? onPrev, onNext;
  final bool isFa;

  @override
  Widget build(BuildContext context) {
    final f = jToG(year, month, 1);
    final first = DateTime(f[0], f[1], f[2]);
    final offset = (first.weekday + 1) % 7; // Saturday = 0
    final len = jMonthLength(year, month);
    final cells = <Widget>[for (var i = 0; i < offset; i++) const SizedBox()];
    for (var d = 1; d <= len; d++) {
      final g = jToG(year, month, d);
      final date = DateTime(g[0], g[1], g[2]);
      final enabled = !date.isBefore(today) && !date.isAfter(lastDay);
      final isSel = selected != null && sameDay(selected!, date);
      final isToday = sameDay(date, today);
      cells.add(InkWell(
        key: Key('day-${isoDate(date)}'),
        borderRadius: BorderRadius.circular(40),
        onTap: enabled ? () => onSelect(date) : null,
        child: Container(
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? C.forest : null,
            shape: BoxShape.circle,
            border: isToday && !isSel ? Border.all(color: C.gold) : null,
          ),
          child: Text(
            digits('$d', isFa),
            style: TextStyle(color: isSel ? C.ivory : (enabled ? C.ink : C.line), fontWeight: isSel ? FontWeight.w800 : FontWeight.w500),
          ),
        ),
      ));
    }
    final names = isFa ? jWeekdaysFa : jWeekdaysEn;
    final monthName = isFa ? jMonthsFa[month - 1] : jMonthsEn[month - 1];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
        child: Column(children: [
          Row(children: [
            IconButton(key: const Key('cal-prev'), onPressed: onPrev, icon: const Icon(Icons.chevron_right)),
            Expanded(child: Center(child: Text('$monthName ${digits('$year', isFa)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.forest)))),
            IconButton(key: const Key('cal-next'), onPressed: onNext, icon: const Icon(Icons.chevron_left)),
          ]),
          Row(children: [for (final n in names) Expanded(child: Center(child: Text(n, style: const TextStyle(color: C.muted, fontSize: 12.5))))]),
          const SizedBox(height: 4),
          GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: cells),
        ]),
      ),
    );
  }
}
