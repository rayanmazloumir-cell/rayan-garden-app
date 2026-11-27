import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../models/service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api, required this.english, required this.onBook, required this.onServices, required this.onVip});
  final RgApiClient api;
  final bool english;
  final VoidCallback onBook;
  final VoidCallback onServices;
  final VoidCallback onVip;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<RgService>> future;

  @override
  void initState() {
    super.initState();
    future = widget.api.services();
  }

  @override
  Widget build(BuildContext context) {
    final en = widget.english;
    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: () async => setState(() => future = widget.api.services()),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 36),
        children: [
          _SiteHeader(english: en),
          _Hero(english: en, onBook: widget.onBook, onServices: widget.onServices),
          _Facts(english: en),
          _VipBanner(english: en, onTap: widget.onVip),
          _SectionIntro(
            eyebrow: en ? 'ABOUT THE GARDEN' : 'درباره باغ',
            title: en ? 'Nature, stone and shade' : 'طبیعت، سنگ و سایه؛',
            body: en
                ? 'A garden in the forests of Haraz Road, with stone stairs, classic lanterns, fan palms and terraces. Every corner has its own light and mood.'
                : 'باغی در دل جنگل‌های جاده هراز؛ با پله‌های سنگی، فانوس‌های کلاسیک، نخل‌های بادبزنی و تراس‌هایی که هر گوشه‌شان نور و حال‌وهوای خودش را دارد.',
          ),
          _TwinPhotos(),
          _ServicesSection(future: future, english: en, onBook: widget.onBook),
          _GallerySection(english: en),
          _CafeSection(english: en, onBook: widget.onBook),
          _BookingSteps(english: en, onBook: widget.onBook),
          _LocationSection(english: en),
        ],
      ),
    );
  }
}

class _SiteHeader extends StatelessWidget {
  const _SiteHeader({required this.english});
  final bool english;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/images/emblem.jpg', width: 52, height: 42, fit: BoxFit.cover),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(english ? 'Rayan Garden' : 'رایان گاردن', style: const TextStyle(color: AppColors.forest, fontSize: 19, fontWeight: FontWeight.w800)),
              const Text('RAYAN GARDEN', style: TextStyle(color: AppColors.gold, fontSize: 9, letterSpacing: 2.1, fontWeight: FontWeight.w700)),
            ]),
          ),
          Text(english ? 'EN' : 'FA', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
        ]),
      );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.english, required this.onBook, required this.onServices});
  final bool english;
  final VoidCallback onBook;
  final VoidCallback onServices;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(children: [
            AspectRatio(aspectRatio: 1.15, child: Image.asset('assets/images/hero.jpg', fit: BoxFit.cover)),
            Positioned.fill(child: ColoredBox(color: AppColors.forest.withAlpha(138))),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                  Text(english ? 'AMOL · MAZANDARAN' : 'آمل · مازندران', style: const TextStyle(color: AppColors.champagne, fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(english ? 'A garden among the trees,\nfor moments that stay.' : 'باغی میان جنگل،\nبرای عکس‌هایی که می‌مانند', style: const TextStyle(color: Colors.white, fontSize: 27, height: 1.25, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text(english ? 'Photography garden and cafe on Haraz Road.' : 'باغ عکاسی و کافه در جاده هراز، آمل.', style: const TextStyle(color: Colors.white, height: 1.6)),
                  const SizedBox(height: 16),
                  Row(children: [
                    SizedBox(width: 122, child: ElevatedButton(onPressed: onBook, child: Text(english ? 'Book online' : 'رزرو آنلاین'))),
                    const SizedBox(width: 10),
                    SizedBox(width: 100, child: OutlinedButton(onPressed: onServices, style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white)), child: Text(english ? 'Services' : 'خدمات'))),
                  ]),
                ]),
              ),
            ),
          ]),
        ),
      );
}

class _Facts extends StatelessWidget {
  const _Facts({required this.english});
  final bool english;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
        child: Row(children: [
          _Fact(title: english ? '6 to 20' : '۶ تا ۲۰', body: english ? 'Every day' : 'هر روز، جمعه‌ها هم'),
          _Fact(title: english ? 'Haraz Road' : 'جاده هراز', body: english ? 'Km 12 · Razkeh' : 'کیلومتر ۱۲ · رزکه'),
          _Fact(title: english ? 'Garden cafe' : 'کافه‌باغ', body: english ? 'Coffee and rest' : 'استراحت و قهوه'),
        ]),
      );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.title, required this.body});
  final String title, body;
  @override
  Widget build(BuildContext context) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Column(children: [Text(title, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.forest, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 11, height: 1.4))])));
}

class _VipBanner extends StatelessWidget {
  const _VipBanner({required this.english, required this.onTap});
  final bool english;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Material(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.workspace_premium_outlined, color: AppColors.champagne)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(english ? 'Rayan Garden VIP' : 'باشگاه VIP رایان گاردن', style: const TextStyle(color: AppColors.forest, fontSize: 17, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(english ? 'A more personal garden experience' : 'تجربه‌ای اختصاصی‌تر در باغ', style: const TextStyle(color: AppColors.muted, height: 1.4))])),
                const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.gold),
              ]),
            ),
          ),
        ),
      );
}

class _SectionIntro extends StatelessWidget {
  const _SectionIntro({required this.eyebrow, required this.title, required this.body});
  final String eyebrow, title, body;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 30, 20, 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(eyebrow, style: const TextStyle(color: AppColors.gold, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w800)), const SizedBox(height: 8), Text(title, style: const TextStyle(color: AppColors.forest, fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 9), Text(body, style: const TextStyle(color: AppColors.ink, height: 1.8, fontSize: 15))]));
}

class _TwinPhotos extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(height: 150, child: Row(children: [Expanded(child: Image.asset('assets/images/palms-left.jpg', fit: BoxFit.cover)), const SizedBox(width: 4), Expanded(child: Image.asset('assets/images/lamps.jpg', fit: BoxFit.cover))]));
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({required this.future, required this.english, required this.onBook});
  final Future<List<RgService>> future;
  final bool english;
  final VoidCallback onBook;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 30), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(english ? 'A corner for every occasion' : 'برای هر مناسبت، یک گوشه از باغ', style: const TextStyle(color: AppColors.forest, fontSize: 24, fontWeight: FontWeight.w800))), const SizedBox(height: 14), SizedBox(height: 225, child: FutureBuilder<List<RgService>>(future: future, builder: (context, snapshot) { final services = snapshot.data ?? const <RgService>[]; final items = services.isEmpty ? _fallback : services; return ListView.separated(padding: const EdgeInsets.symmetric(horizontal: 18), scrollDirection: Axis.horizontal, itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, i) => _ServiceCard(service: items[i], english: english, onBook: onBook)); }))]));

  static const _fallback = [
    RgService(id: 'wedding', fa: 'عکاسی عروس و داماد', en: 'Wedding photography', duration: 120),
    RgService(id: 'formality', fa: 'عکاسی فرمالیته', en: 'Formality photography', duration: 180),
    RgService(id: 'kids', fa: 'عکاسی کودک', en: 'Kids photography', duration: 60),
    RgService(id: 'family', fa: 'عکاسی خانوادگی', en: 'Family photography', duration: 60),
    RgService(id: 'portrait', fa: 'عکاسی پرتره', en: 'Portrait photography', duration: 60),
    RgService(id: 'cafe', fa: 'کافه‌باغ', en: 'Garden cafe', duration: 120),
  ];
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.english, required this.onBook});
  final RgService service;
  final bool english;
  final VoidCallback onBook;
  String get image => switch (service.id) { 'wedding' => 'stairs-left.jpg', 'formality' => 'arch-corner.jpg', 'kids' => 'fan-palm.jpg', 'family' => 'palms-court.jpg', 'portrait' => 'palm-tall.jpg', 'cafe' => 'cafe-windows.jpg', _ => 'stairs-left.jpg' };
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onBook, child: SizedBox(width: 190, child: ClipRRect(borderRadius: BorderRadius.circular(7), child: Stack(fit: StackFit.expand, children: [Image.asset('assets/images/$image', fit: BoxFit.cover), ColoredBox(color: AppColors.forest.withAlpha(145)), Padding(padding: const EdgeInsets.all(15), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(service.title(english), style: const TextStyle(color: Colors.white, fontSize: 17, height: 1.25, fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text('${service.duration ~/ 60} ${english ? 'hours' : 'ساعت'}', style: const TextStyle(color: AppColors.champagne, fontWeight: FontWeight.w700))]))]))));
}

class _GallerySection extends StatelessWidget {
  const _GallerySection({required this.english});
  final bool english;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 32), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(english ? 'Corners of the garden' : 'گوشه‌هایی از باغ', style: const TextStyle(color: AppColors.forest, fontSize: 24, fontWeight: FontWeight.w800))), const SizedBox(height: 13), SizedBox(height: 125, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 18), children: ['stairs-left.jpg', 'palms-court.jpg', 'balustrade.jpg', 'palm-tall.jpg', 'white-vault.jpg'].map((file) => Padding(padding: const EdgeInsets.only(right: 9), child: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset('assets/images/$file', width: 150, fit: BoxFit.cover)))).toList()))]));
}

class _CafeSection extends StatelessWidget {
  const _CafeSection({required this.english, required this.onBook});
  final bool english;
  final VoidCallback onBook;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 32, 20, 0), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.asset('assets/images/cafe-window-r.jpg', height: 160, width: double.infinity, fit: BoxFit.cover)), const SizedBox(height: 15), Text(english ? 'After the photos, a coffee' : 'بعد از عکس‌ها، یک قهوه', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(height: 8), Text(english ? 'A calm garden cafe for couples, families and companions.' : 'کافه‌باغی برای استراحت عروس و داماد، خانواده‌ها و همراهان؛ میان درخت‌ها و بی‌عجله.', style: const TextStyle(color: Colors.white, height: 1.7)), const SizedBox(height: 12), TextButton(onPressed: onBook, style: TextButton.styleFrom(foregroundColor: AppColors.champagne), child: Text(english ? 'Book your experience' : 'رزرو تجربه شما'))])));
}

class _BookingSteps extends StatelessWidget {
  const _BookingSteps({required this.english, required this.onBook});
  final bool english;
  final VoidCallback onBook;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 32, 20, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(english ? 'Booking in three steps' : 'رزرو در سه قدم', style: const TextStyle(color: AppColors.forest, fontSize: 24, fontWeight: FontWeight.w800)), const SizedBox(height: 14), _Step(number: '۱', title: english ? 'Choose a service' : 'خدمت را انتخاب کنید', body: english ? 'Wedding, formality, kids, family, portrait or cafe.' : 'عروس و داماد، فرمالیته، کودک، خانوادگی، پرتره یا کافه‌باغ.'), _Step(number: '۲', title: english ? 'Choose a date and time' : 'روز و ساعت را بزنید', body: english ? 'See the real available slots from the garden.' : 'تقویم شمسی و ساعت‌های آزاد واقعی باغ را ببینید.'), _Step(number: '۳', title: english ? 'We coordinate with you' : 'ما با شما هماهنگ می‌کنیم', body: english ? 'Your request is held while we contact you.' : 'درخواست شما ثبت می‌شود و برای جزئیات با شما تماس می‌گیریم.'), const SizedBox(height: 10), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: onBook, child: Text(english ? 'Book online' : 'رزرو آنلاین')))]));
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});
  final String number, title, body;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [CircleAvatar(radius: 17, backgroundColor: AppColors.forest, child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: AppColors.forest, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(body, style: const TextStyle(color: AppColors.muted, height: 1.5))]))]));
}

class _LocationSection extends StatelessWidget {
  const _LocationSection({required this.english});
  final bool english;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 32, 20, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(english ? 'Haraz Road, kilometer 12' : 'جاده هراز، کیلومتر ۱۲', style: const TextStyle(color: AppColors.forest, fontSize: 23, fontWeight: FontWeight.w800)), const SizedBox(height: 8), Text(english ? 'Amol, Mazandaran · Razkeh' : 'مازندران، آمل، رزکه', style: const TextStyle(color: AppColors.muted, fontSize: 15)), const SizedBox(height: 13), ClipRRect(borderRadius: BorderRadius.circular(7), child: Image.asset('assets/images/terrace-wide.jpg', height: 165, width: double.infinity, fit: BoxFit.cover))]));
}
