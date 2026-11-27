import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../models/service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api, required this.english, required this.onBook});
  final RgApiClient api;
  final bool english;
  final VoidCallback onBook;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<RgService>> future;
  @override
  void initState() { super.initState(); future = widget.api.services(); }

  @override
  Widget build(BuildContext context) {
    final en = widget.english;
    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: () async => setState(() => future = widget.api.services()),
      child: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 28), children: [
        _Header(english: en),
        const SizedBox(height: 18),
        _Hero(english: en, onBook: widget.onBook),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _QuickAction(icon: Icons.calendar_month, label: en ? 'Online booking' : 'رزرو آنلاین', filled: true, onTap: widget.onBook)),
          const SizedBox(width: 12),
          Expanded(child: _QuickAction(icon: Icons.phone_in_talk_outlined, label: en ? 'Call us' : 'تماس تلفنی', onTap: () {})),
        ]),
        const SizedBox(height: 26),
        _EditorialCard(title: en ? 'Moments worth keeping' : 'تجربه‌ای برای ثبت خاطره‌ها', body: en ? 'A garden and cafe for photography, celebrations and the quiet moments that become yours.' : 'باغ عکاسی و کافه رایان گاردن؛ فضایی سرسبز برای عکاسی عروس و داماد، خانواده، کودک و لحظه‌های خاص شما.', icon: Icons.auto_awesome),
        const SizedBox(height: 28),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(en ? 'Choose your experience' : 'انتخاب تجربه شما', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.forest)),
          TextButton(onPressed: widget.onBook, child: Text(en ? 'Book now' : 'رزرو آسان')),
        ]),
        const SizedBox(height: 8),
        SizedBox(height: 178, child: FutureBuilder<List<RgService>>(
          future: future,
          builder: (context, snapshot) {
            final services = snapshot.data ?? const <RgService>[];
            if (services.isEmpty) return _fallbackServices(en);
            return ListView.separated(scrollDirection: Axis.horizontal, itemCount: services.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, i) => _ServiceTile(service: services[i], english: en, onTap: widget.onBook));
          },
        )),
        const SizedBox(height: 26),
        _EditorialCard(title: en ? 'A garden between the trees' : 'باغی میان جنگل، برای عکس‌هایی که می‌مانند', body: en ? 'Amol · Haraz Road, km 12 · Razkeh' : 'آمل · کیلومتر ۱۲ جاده هراز · رزکه', icon: Icons.place_outlined),
      ]),
    );
  }

  Widget _fallbackServices(bool en) => ListView(scrollDirection: Axis.horizontal, children: [
    _ServiceTile(service: const RgService(id: 'wedding', fa: 'عروس و داماد', en: 'Wedding'), english: en, asset: 'service_wedding.jpg', onTap: widget.onBook),
    const SizedBox(width: 12),
    _ServiceTile(service: const RgService(id: 'formality', fa: 'عکاسی رسمی', en: 'Formality'), english: en, asset: 'service_formality.jpg', onTap: widget.onBook),
    const SizedBox(width: 12),
    _ServiceTile(service: const RgService(id: 'family', fa: 'خانوادگی', en: 'Family'), english: en, asset: 'service_family.jpg', onTap: widget.onBook),
  ]);
}

class _Header extends StatelessWidget {
  const _Header({required this.english});
  final bool english;
  @override
  Widget build(BuildContext context) => Row(children: [
    ClipOval(child: Image.asset('assets/images/rayan_garden_logo.jpg', width: 50, height: 50, fit: BoxFit.cover)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(english ? 'Rayan Garden' : 'رایان گاردن', style: const TextStyle(color: AppColors.forest, fontSize: 21, fontWeight: FontWeight.w800)),
      const Text('RAYAN GARDEN', style: TextStyle(color: AppColors.gold, fontSize: 10, letterSpacing: 2.1, fontWeight: FontWeight.w700)),
    ])),
    Text(english ? 'EN' : 'FA', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
  ]);
}

class _Hero extends StatelessWidget {
  const _Hero({required this.english, required this.onBook});
  final bool english; final VoidCallback onBook;
  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(4), child: Stack(children: [
    AspectRatio(aspectRatio: 4 / 5, child: Image.asset('assets/images/rayan_garden_home.png', fit: BoxFit.cover)),
    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, AppColors.forest.withAlpha(235)])))),
    Positioned(bottom: 22, right: 20, left: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(english ? 'AMOL · MAZANDARAN' : 'آمل · مازندران', style: const TextStyle(color: AppColors.champagne, fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 7),
      Text(english ? 'A garden among the trees\nfor moments that stay.' : 'باغی میان جنگل،\nبرای عکس‌هایی که می‌مانند', style: const TextStyle(color: Colors.white, fontSize: 27, height: 1.25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      SizedBox(width: 150, child: ElevatedButton(onPressed: onBook, style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold), child: Text(english ? 'Book online' : 'رزرو آنلاین'))),
    ])),
  ]));
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, this.filled = false, required this.onTap});
  final IconData icon; final String label; final bool filled; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => filled ? ElevatedButton.icon(onPressed: onTap, icon: Icon(icon), label: Text(label)) : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon), label: Text(label));
}

class _EditorialCard extends StatelessWidget {
  const _EditorialCard({required this.title, required this.body, required this.icon});
  final String title, body; final IconData icon;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.ivory, border: Border.all(color: AppColors.champagne), borderRadius: BorderRadius.circular(4)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.forest)), Icon(icon, color: AppColors.gold)],),
    const SizedBox(height: 10), Text(body, style: const TextStyle(fontSize: 15, height: 1.85, color: AppColors.ink)),
  ]));
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service, required this.english, required this.onTap, this.asset});
  final RgService service; final bool english; final VoidCallback onTap; final String? asset;
  String get image => asset ?? switch (service.id) { 'wedding' => 'service_wedding.jpg', 'formality' => 'service_formality.jpg', 'kids' => 'service_children.jpg', 'family' => 'service_family.jpg', _ => 'service_cafe.jpg' };
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: SizedBox(width: 164, child: ClipRRect(borderRadius: BorderRadius.circular(4), child: Stack(fit: StackFit.expand, children: [Image.asset('assets/images/$image', fit: BoxFit.cover), ColoredBox(color: AppColors.forest.withAlpha(190)), Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(service.title(english), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)), if (service.duration > 0) Text('${service.duration} ${english ? 'min' : 'دقیقه'}', style: const TextStyle(color: AppColors.champagne, fontWeight: FontWeight.w700))]))]))));
}
