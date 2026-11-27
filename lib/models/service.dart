class RgService {
  final String id;
  final String fa;
  final String en;
  final String hintFa;
  final String hintEn;
  final int duration;
  final int price;
  final int deposit;

  const RgService({
    required this.id,
    required this.fa,
    required this.en,
    this.hintFa = '',
    this.hintEn = '',
    this.duration = 60,
    this.price = 0,
    this.deposit = 0,
  });

  factory RgService.fromJson(Map<String, dynamic> json) => RgService(
        id: '${json['id'] ?? ''}',
        fa: '${json['fa'] ?? ''}',
        en: '${json['en'] ?? ''}',
        hintFa: '${json['hint_fa'] ?? ''}',
        hintEn: '${json['hint_en'] ?? ''}',
        duration: int.tryParse('${json['dur'] ?? 60}') ?? 60,
        price: int.tryParse('${json['price'] ?? 0}') ?? 0,
        deposit: int.tryParse('${json['deposit'] ?? 0}') ?? 0,
      );

  String title(bool english) => english ? en : fa;
  String hint(bool english) => english ? hintEn : hintFa;
}

class RgSlot {
  final String time;
  final bool free;
  const RgSlot({required this.time, required this.free});
  factory RgSlot.fromJson(Map<String, dynamic> json) => RgSlot(
        time: '${json['t'] ?? ''}',
        free: json['free'] == true,
      );
}
