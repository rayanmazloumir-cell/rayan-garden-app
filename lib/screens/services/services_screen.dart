import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../models/service.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key, required this.api, required this.english, required this.onBook});
  final RgApiClient api;
  final bool english;
  final VoidCallback onBook;
  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late Future<List<RgService>> future;

  @override
  void initState() {
    super.initState();
    future = widget.api.services();
  }

  void reload() => setState(() => future = widget.api.services());

  @override
  Widget build(BuildContext context) => FutureBuilder<List<RgService>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.gold));
          if (snapshot.hasError) return _ErrorState(english: widget.english, onRetry: reload);
          final services = snapshot.data ?? const <RgService>[];
          return ListView(padding: const EdgeInsets.fromLTRB(18, 20, 18, 24), children: [
            Text(widget.english ? 'Our services' : 'خدمات رایان گاردن', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.forest)),
            const SizedBox(height: 8),
            Text(widget.english ? 'Choose a corner of the garden for your story.' : 'برای هر مناسبت، یک گوشه از باغ.', style: const TextStyle(color: AppColors.muted, fontSize: 16)),
            const SizedBox(height: 20),
            ...services.map((service) => Card(margin: const EdgeInsets.only(bottom: 12), child: ListTile(contentPadding: const EdgeInsets.all(10), leading: _Thumb(id: service.id), title: Text(service.title(widget.english), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.forest)), subtitle: Text('${service.duration} ${widget.english ? 'minutes' : 'دقیقه'}${service.hint(widget.english).isNotEmpty ? '\n${service.hint(widget.english)}' : ''}'), trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.gold), onTap: widget.onBook))),
          ]);
        },
      );
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.id});
  final String id;
  @override
  Widget build(BuildContext context) {
    final file = switch (id) {
      'wedding' => 'stairs-left.jpg',
      'formality' => 'arch-corner.jpg',
      'kids' => 'fan-palm.jpg',
      'family' => 'palms-court.jpg',
      'portrait' => 'palm-tall.jpg',
      'cafe' => 'cafe-windows.jpg',
      _ => 'stairs-left.jpg',
    };
    return ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.asset('assets/images/$file', width: 76, height: 76, fit: BoxFit.cover));
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.english, required this.onRetry});
  final bool english;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, size: 48, color: AppColors.gold), const SizedBox(height: 12), Text(english ? 'Could not load services.' : 'دریافت خدمات انجام نشد.'), const SizedBox(height: 12), OutlinedButton(onPressed: onRetry, child: Text(english ? 'Try again' : 'تلاش دوباره'))])));
}
