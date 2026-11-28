import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/colors.dart';
import '../core/jalali.dart';
import '../data/content.dart';
import '../widgets/widgets.dart';
import 'vip_screen.dart';

/// Home page, following the structure of rayangarden.com (hero, info strip, garden, services, gallery, cafe, steps, contact).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.app, required this.services});
  final AppController app;
  final ServicesModel services;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const Key('home-scroll'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          BrandHeader(app: app),
          _Hero(app: app),
          _InfoStrip(app: app),
          _Pad(child: _About(app: app)),
          _Pad(child: _ServicesPreview(app: app, services: services)),
          _Pad(child: _Gallery(app: app)),
          _CafeBlock(app: app),
          _Pad(child: _Steps(app: app)),
          _Pad(child: _VipCard(app: app)),
          _Pad(child: _Visit(app: app)),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 0), child: child);
}

class _Hero extends StatelessWidget {
  const _Hero({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 480,
      child: Stack(fit: StackFit.expand, children: [
        const Asset('hero.jpg'),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withAlpha(25), C.forest.withAlpha(238)]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.t('آمل · مازندران', 'Amol · Mazandaran'), style: const TextStyle(color: C.champ, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              app.t('باغی میان جنگل، برای عکس‌هایی که می‌مانند', 'A garden in the forest, for photos that last'),
              style: const TextStyle(color: Colors.white, fontSize: 28, height: 1.4, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              app.t(
                'رایان گاردن؛ باغ عکاسی و کافه در جادهٔ هراز، آمل. پله‌های سنگی، نخل‌ها و سبزی جنگل، برای عکس عروس و داماد، کودک، خانواده و پرتره.',
                'Rayan Garden: a photography garden and cafe on Haraz Road, Amol. Stone steps, palms and forest greenery for bridal, child, family and portrait photos.',
              ),
              style: const TextStyle(color: C.cream, fontSize: 14, height: 1.7),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: FilledButton(
                  key: const Key('hero-book'),
                  style: FilledButton.styleFrom(backgroundColor: C.gold),
                  onPressed: () => app.startBooking(),
                  child: Text(app.t('رزرو آنلاین', 'Book online')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  key: const Key('hero-services'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: C.champ)),
                  onPressed: () => app.goTab(1),
                  child: Text(app.t('دیدن خدمات', 'See services')),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip({required this.app});
  final AppController app;

  Widget cell(String a, String b) => Expanded(
        child: Column(children: [
          Text(a, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: C.forest, fontSize: 15)),
          const SizedBox(height: 2),
          Text(b, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: C.muted, height: 1.4)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Container(
        color: C.cream,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          cell(app.t('۶ تا ۲۰', '6 – 20'), app.t('هر روز، جمعه‌ها هم', 'Every day, Fridays too')),
          cell(app.t('جادهٔ هراز', 'Haraz Road'), app.t('کیلومتر ۱۲، رزکه', 'km 12, Razkeh')),
          cell(app.t('کافه‌باغ', 'Garden Cafe'), app.t('استراحت و قهوه', 'Rest & coffee')),
        ]),
      );
}

class _About extends StatelessWidget {
  const _About({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    Widget photo(String n) => Expanded(
          child: AspectRatio(aspectRatio: 3 / 4, child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Asset(n))),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHead(
        eyebrow: app.t('دربارهٔ باغ', 'About the garden'),
        title: app.t('طبیعت، سنگ و سایه؛ پس‌زمینه‌ای که لازم نیست ساخته شود', 'Nature, stone and shade: a backdrop nobody had to build'),
      ),
      Text(
        app.t(
          'باغ ما در دل جنگل‌های جادهٔ هراز است: پلکان‌های سنگی، فانوس‌های کلاسیک، نخل‌های بادبزنی و تراس‌هایی با نردهٔ سنگی. هر گوشه نور و حال‌وهوای خودش را دارد.',
          'Our garden sits in the forests of Haraz Road: stone stairways, classic lanterns, fan palms and terraces with stone balustrades. Every corner has its own light and mood.',
        ),
        style: const TextStyle(height: 1.8, color: C.ink),
      ),
      const SizedBox(height: 8),
      Text(
        app.t('برای عکاسی لازم نیست جای دیگری بروید؛ بعد از جلسه هم می‌توانید در کافه‌باغ بنشینید.', 'No need to go anywhere else for the shoot; afterwards you can sit in the garden cafe.'),
        style: const TextStyle(height: 1.8, color: C.muted),
      ),
      const SizedBox(height: 14),
      Row(children: [photo('palms-left.jpg'), const SizedBox(width: 12), photo('lamps.jpg')]),
      const SizedBox(height: 14),
      OutlinedButton(
        key: const Key('about-more'),
        onPressed: () => openUrl(context, app, app.isFa ? '${Contact.website}/garden.html' : '${Contact.website}/en/garden.html'),
        child: Text(app.t('آشنایی بیشتر با باغ و کافه', 'More about the garden and cafe')),
      ),
    ]);
  }
}

class _Entry {
  const _Entry(this.id, this.name, this.blurb);
  final String id, name, blurb;
}

/// Cards come from the API list when it is loaded (real service ids); otherwise the six website services are shown.
/// Either way a card only passes its id to the booking page, which selects it only if the API really has it.
class _ServicesPreview extends StatelessWidget {
  const _ServicesPreview({required this.app, required this.services});
  final AppController app;
  final ServicesModel services;

  List<_Entry> _entries() {
    final items = services.items;
    if (items != null && items.isNotEmpty) {
      return [
        for (final s in items)
          _Entry(
            s.id,
            app.isFa ? (s.fa.isNotEmpty ? s.fa : infoFor(s.id).nameFa) : (s.en.isNotEmpty ? s.en : infoFor(s.id).nameEn),
            (app.isFa ? s.hintFa : s.hintEn).isNotEmpty ? (app.isFa ? s.hintFa : s.hintEn) : app.t(infoFor(s.id).blurbFa, infoFor(s.id).blurbEn),
          ),
      ];
    }
    return [for (final id in homeServiceIds) _Entry(id, app.t(infoFor(id).nameFa, infoFor(id).nameEn), app.t(infoFor(id).blurbFa, infoFor(id).blurbEn))];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services,
      builder: (context, _) {
        final entries = _entries();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionHead(eyebrow: app.t('خدمات', 'Services'), title: app.t('برای هر مناسبت، یک گوشه از باغ', 'For every occasion, a corner of the garden')),
          SizedBox(
            height: 262,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: entries.length,
              separatorBuilder: (context, i) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final e = entries[i];
                return SizedBox(
                  width: 200,
                  child: InkWell(
                    key: Key('home-svc-${e.id}'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => app.startBooking(serviceId: e.id),
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SizedBox(height: 125, child: Asset(infoFor(e.id).image)),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(e.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: C.forest)),
                              const SizedBox(height: 4),
                              Text(e.blurb, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, height: 1.5, color: C.muted)),
                            ]),
                          ),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(key: const Key('home-all-services'), onPressed: () => app.goTab(1), child: Text(app.t('همهٔ خدمات', 'All services'))),
        ]);
      },
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHead(eyebrow: app.t('گالری', 'Gallery'), title: app.t('گوشه‌هایی از باغ', 'Corners of the garden')),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (final n in galleryImages)
            InkWell(
              key: Key('gal-$n'),
              onTap: () => openImageViewer(context, n),
              child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Asset(n)),
            ),
        ],
      ),
    ]);
  }
}

class _CafeBlock extends StatelessWidget {
  const _CafeBlock({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 28),
      color: C.forest,
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(app.t('کافه‌باغ', 'Garden Cafe'), style: const TextStyle(color: C.champ, fontSize: 12.5, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(app.t('بعد از عکس‌ها، یک قهوه', 'After the photos, a coffee'), style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(
          app.t('کافه‌باغ جای استراحت عروس و داماد، خانواده‌ها و همراهان است؛ میان درخت‌ها، بی‌عجله.', 'The garden cafe is a place to rest for couples, families and companions, among the trees, unhurried.'),
          style: const TextStyle(color: C.cream, height: 1.8),
        ),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: AspectRatio(aspectRatio: 16 / 10, child: const Asset('cafe-windows.jpg'))),
        const SizedBox(height: 6),
        Text(app.t('تصویر: طرح سه‌بعدی فضای داخلی، نه عکس واقعی', 'Image: a 3D rendering of the interior, not a real photo'), style: const TextStyle(color: C.champ, fontSize: 11.5)),
        const SizedBox(height: 14),
        FilledButton(
          key: const Key('cafe-book'),
          style: FilledButton.styleFrom(backgroundColor: C.gold),
          onPressed: () => app.startBooking(serviceId: 'cafe'),
          child: Text(app.t('رزرو کافه‌باغ', 'Book the cafe')),
        ),
      ]),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    Widget step(int n, String t, String d) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 16, backgroundColor: C.forest, child: Text(digits('$n', app.isFa), style: const TextStyle(color: C.ivory, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w800, color: C.forest)),
                const SizedBox(height: 2),
                Text(d, style: const TextStyle(color: C.muted, height: 1.6, fontSize: 13.5)),
              ]),
            ),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHead(eyebrow: app.t('رزرو', 'Booking'), title: app.t('رزرو در سه قدم', 'Booking in three steps')),
      step(1, app.t('خدمت را انتخاب کنید', 'Choose a service'), app.t('عروس و داماد، فرمالیته، کودک، خانوادگی، پرتره یا کافه‌باغ.', 'Bride & groom, formality, child, family, portrait or the garden cafe.')),
      step(2, app.t('روز و ساعت را بزنید', 'Pick a day and time'), app.t('تقویم شمسی و ساعت‌های آزاد؛ هر روز از ۶ تا ۲۰، جمعه‌ها هم.', 'Jalali calendar and free times; every day 6 to 20, Fridays too.')),
      step(3, app.t('ما با شما هماهنگ می‌کنیم', 'We will coordinate with you'), app.t('زمان برای شما نگه داشته می‌شود و پس از تماس ما قطعی می‌شود.', 'The time is held for you and confirmed after we contact you.')),
      FilledButton(key: const Key('steps-book'), onPressed: () => app.startBooking(), child: Text(app.t('شروع رزرو', 'Start booking'))),
    ]);
  }
}

class _VipCard extends StatelessWidget {
  const _VipCard({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('vip-card'),
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (ctx) => VipScreen(app: app))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: C.forest, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.champ)),
        child: Row(children: [
          const ClipOval(child: Asset('emblem.jpg', width: 54, height: 54)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(app.t('VIP · تجربهٔ اختصاصی', 'VIP · A private experience'), style: const TextStyle(color: C.champ, fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 4),
              Text(app.t('برای جلسه‌هایی که به هماهنگی بیشتر با تیم باغ نیاز دارند.', 'For sessions that need extra coordination with the garden team.'), style: const TextStyle(color: C.cream, fontSize: 13, height: 1.6)),
            ]),
          ),
          Icon(app.isFa ? Icons.chevron_left : Icons.chevron_right, color: C.champ),
        ]),
      ),
    );
  }
}

class _Visit extends StatelessWidget {
  const _Visit({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHead(eyebrow: app.t('موقعیت و تماس', 'Location & contact'), title: app.t('آمدن به باغ', 'Getting to the garden')),
      Text(app.isFa ? Contact.addressFa : Contact.addressEn, style: const TextStyle(height: 1.8)),
      const SizedBox(height: 8),
      Text(app.t('هر روز ۶ صبح تا ۸ شب (جمعه‌ها هم)', 'Every day 6 am to 8 pm (Fridays too)'), style: const TextStyle(color: C.muted)),
      const SizedBox(height: 14),
      ContactButtons(app: app),
    ]);
  }
}
