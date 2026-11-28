import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../core/jalali.dart';
import '../data/api.dart';
import '../data/content.dart';
import '../widgets/widgets.dart';

/// Services come from the website API; photos and short texts are the website's own, matched by service id.
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key, required this.app, required this.services});
  final AppController app;
  final ServicesModel services;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: services,
        builder: (context, _) {
          final items = services.items;
          final children = <Widget>[
            ScreenTitle(title: app.t('خدمات', 'Services'), subtitle: app.t('برای هر مناسبت، یک گوشه از باغ. خدمت را انتخاب کنید تا رزرو شروع شود.', 'A corner of the garden for every occasion. Choose a service to start booking.')),
          ];
          if (items == null && services.loading) {
            children.add(const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())));
          } else if (items == null) {
            children.add(ErrorBox(message: errorText(app, services.error ?? ApiErrorKind.server), onRetry: services.load, retryLabel: app.t('تلاش دوباره', 'Try again')));
          } else if (items.isEmpty) {
            children.add(Text(app.t('در حال حاضر خدمتی برای رزرو آنلاین موجود نیست. لطفاً تماس بگیرید.', 'No services are available for online booking right now. Please call us.')));
          } else {
            for (final s in items) {
              children.add(_ServiceCard(app: app, s: s));
            }
          }
          return ListView(key: const Key('services-list'), padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: children);
        },
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.app, required this.s});
  final AppController app;
  final Service s;

  @override
  Widget build(BuildContext context) {
    final info = infoFor(s.id);
    final name = app.isFa ? (s.fa.isNotEmpty ? s.fa : info.nameFa) : (s.en.isNotEmpty ? s.en : info.nameEn);
    final hint = app.isFa ? s.hintFa : s.hintEn;
    final blurb = hint.isNotEmpty ? hint : app.t(info.blurbFa, info.blurbEn);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(height: 170, child: Asset(info.image)),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.forest)),
            if (blurb.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(blurb, style: const TextStyle(height: 1.7, color: C.muted)),
            ],
            const SizedBox(height: 8),
            Text(app.t('زمان رزرو: ', 'Booking time: ') + durationText(app, s.dur) + (s.price > 0 ? ' · ${digits('${s.price}', app.isFa)} ${app.t('تومان', 'IRT')}' : ''), style: const TextStyle(fontSize: 13, color: C.goldDark, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            FilledButton(key: Key('svc-book-${s.id}'), onPressed: () => app.startBooking(serviceId: s.id), child: Text(app.t('رزرو این خدمت', 'Book this service'))),
          ]),
        ),
      ]),
    );
  }
}
