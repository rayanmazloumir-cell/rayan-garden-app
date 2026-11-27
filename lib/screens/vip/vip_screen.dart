import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class VipScreen extends StatelessWidget {
  const VipScreen({super.key, required this.english, required this.onBook});
  final bool english;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.ivory,
        appBar: AppBar(
          title: Text(english ? 'Rayan Garden VIP' : 'باشگاه VIP رایان گاردن'),
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 34),
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/images/palm-tall.jpg', height: 220, width: double.infinity, fit: BoxFit.cover)),
            const SizedBox(height: 20),
            Text(english ? 'A more special experience' : 'تجربه‌ای خاص‌تر در رایان گاردن', style: const TextStyle(color: AppColors.forest, fontSize: 27, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(english ? 'VIP requests are coordinated personally by the garden team. Choose your service and leave your details so we can arrange the best time and experience with you.' : 'درخواست‌های VIP توسط تیم رایان گاردن به‌صورت اختصاصی هماهنگ می‌شود. خدمت موردنظر را انتخاب کنید و اطلاعاتتان را بفرستید تا برای بهترین زمان و تجربه با شما تماس بگیریم.', style: const TextStyle(color: AppColors.ink, height: 1.85, fontSize: 15)),
            const SizedBox(height: 22),
            _VipBenefit(icon: Icons.photo_camera_outlined, title: english ? 'Priority coordination' : 'هماهنگی اختصاصی', body: english ? 'We review your request and coordinate the details with you.' : 'درخواست شما با دقت بررسی و جزئیات آن با شما هماهنگ می‌شود.'),
            _VipBenefit(icon: Icons.location_on_outlined, title: english ? 'Garden locations' : 'لوکیشن‌های باغ', body: english ? 'Use the stone stairs, palms, terraces and lanterns for your story.' : 'از پله‌های سنگی، نخل‌ها، تراس‌ها و فانوس‌های باغ برای داستان خود استفاده کنید.'),
            _VipBenefit(icon: Icons.local_cafe_outlined, title: english ? 'Garden cafe' : 'کافه‌باغ', body: english ? 'Continue the experience with coffee and a calm space among the trees.' : 'تجربه را با قهوه و فضایی آرام میان درخت‌ها ادامه دهید.'),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: onBook, icon: const Icon(Icons.calendar_month), label: Text(english ? 'Start a VIP booking request' : 'شروع درخواست رزرو VIP'))),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(english ? 'Back to Rayan Garden' : 'بازگشت به رایان گاردن'))),
          ],
        ),
      );
}

class _VipBenefit extends StatelessWidget {
  const _VipBenefit({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 13), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: AppColors.champagne)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: AppColors.forest, fontWeight: FontWeight.w800, fontSize: 16)), const SizedBox(height: 3), Text(body, style: const TextStyle(color: AppColors.muted, height: 1.55))]))]));
}
