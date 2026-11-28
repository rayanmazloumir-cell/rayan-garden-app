import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../widgets/widgets.dart';

/// VIP page. There is no VIP back-end: this page only explains the idea and starts a normal booking
/// whose notes are marked "VIP", so the garden team can coordinate by phone.
class VipScreen extends StatelessWidget {
  const VipScreen({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          backgroundColor: C.ivory,
          leading: IconButton(key: const Key('vip-back'), icon: Icon(app.isFa ? Icons.arrow_forward : Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
          title: Text(app.t('VIP · تجربهٔ اختصاصی', 'VIP · A private experience'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        body: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 230,
              child: Stack(fit: StackFit.expand, children: [
                const Asset('lamps.jpg'),
                Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, C.forest.withAlpha(230)]))),
                const Align(alignment: Alignment.bottomCenter, child: Padding(padding: EdgeInsets.all(16), child: ClipOval(child: Asset('emblem.jpg', width: 72, height: 72)))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(app.t('تجربهٔ اختصاصی رایان گاردن', 'A private Rayan Garden experience'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.forest)),
                const SizedBox(height: 10),
                Text(
                  app.t(
                    'اگر برای جلسه‌ای خاص به هماهنگی بیشتری نیاز دارید، درخواست VIP خود را ثبت کنید. تیم باغ پس از ثبت با شما تماس می‌گیرد و جزئیات را هماهنگ می‌کند.',
                    'If a special session needs more coordination, send your VIP request. The garden team will contact you after you submit it and arrange the details.',
                  ),
                  style: const TextStyle(height: 1.9),
                ),
                const SizedBox(height: 12),
                Text(
                  app.t('در توضیحات رزرو بنویسید: نوع جلسه، تعداد همراهان و زمان دلخواه.', 'In the booking notes, tell us: the type of session, the number of companions and your preferred time.'),
                  style: const TextStyle(height: 1.9, color: C.muted),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    app.t('ثبت درخواست به‌معنای قطعی شدن رزرو نیست. رزرو پس از تماس تیم باغ و هماهنگی قطعی می‌شود.', 'Sending a request does not confirm the booking. It is confirmed after the garden team contacts you.'),
                    style: const TextStyle(height: 1.7, fontSize: 13.5),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('vip-start'),
                  style: FilledButton.styleFrom(backgroundColor: C.gold),
                  onPressed: () {
                    app.startBooking(vip: true);
                    Navigator.of(context).pop();
                  },
                  child: Text(app.t('شروع درخواست رزرو VIP', 'Start a VIP booking request')),
                ),
                const SizedBox(height: 10),
                OutlinedButton(key: const Key('vip-back-button'), onPressed: () => Navigator.of(context).pop(), child: Text(app.t('بازگشت', 'Back'))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
