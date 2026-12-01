/// Static brand content copied from the website (rayangarden.com). Services themselves come from the API.

class ServiceInfo {
  const ServiceInfo(this.image, this.nameFa, this.nameEn, this.blurbFa, this.blurbEn);
  final String image, nameFa, nameEn, blurbFa, blurbEn;
}

const _default = ServiceInfo('green-tree.jpg', '', '', '', '');

const Map<String, ServiceInfo> serviceInfo = {
  'wedding': ServiceInfo('stairs-left.jpg', 'عکاسی عروس و داماد', 'Bride & Groom Photography', 'قاب‌های عاشقانه میان پله‌های سنگی، فانوس‌ها و سبزی باغ.', 'Romantic frames among stone steps, lanterns and garden greenery.'),
  'formality': ServiceInfo('arch-corner.jpg', 'عکاسی فرمالیته', 'Formality Photography', 'فضایی دلنشین برای عکس و فیلم پیش از مراسم عروسی.', 'A lovely setting for photo and video before the wedding ceremony.'),
  'kids': ServiceInfo('fan-palm.jpg', 'عکاسی کودک', 'Child Photography', 'لبخندها، بازی‌ها و خاطرات شیرین کودکی.', 'Smiles, play and sweet childhood memories.'),
  'family': ServiceInfo('palms-court.jpg', 'عکاسی خانوادگی', 'Family Photography', 'خاطرات خانوادگی در فضای سبز و آرام باغ.', 'Family memories in the calm green garden.'),
  'portrait': ServiceInfo('palm-tall.jpg', 'عکاسی پرتره', 'Portrait Photography', 'پرتره شخصی میان نخل‌ها و سایهٔ درختان.', 'A personal portrait among palms and tree shade.'),
  'cafe': ServiceInfo('cafe-windows.jpg', 'کافه‌باغ', 'Garden Cafe', 'قهوه و استراحت برای عروس و داماد، خانواده‌ها و همراهان.', 'Coffee and rest for couples, families and companions.'),
  'location': ServiceInfo('terrace-wide.jpg', 'لوکیشن', 'Location only', 'لوکیشن برای گروه‌هایی که عکاس و تیم خودشان را دارند.', 'Location for groups bringing their own photographer and team.'),
  'visit': ServiceInfo('path-garden.jpg', 'بازدید کوتاه از باغ', 'Garden visit', 'بازدید کوتاه برای آشنایی با فضا.', 'A short visit to get to know the space.'),
};

ServiceInfo infoFor(String id) => serviceInfo[id] ?? _default;

/// Services shown on the home page (same six as the website).
const homeServiceIds = ['wedding', 'formality', 'kids', 'family', 'portrait', 'cafe'];

const galleryImages = [
  'palms-left.jpg', 'lamps.jpg', 'stairs-left.jpg', 'arch-corner.jpg', 'fan-palm.jpg', 'palms-court.jpg',
  'palm-tall.jpg', 'balustrade.jpg', 'white-vault.jpg', 'terrace-wide.jpg', 'path-garden.jpg', 'green-tree.jpg',
];

class Contact {
  static const phone = '09126605578';
  static const phoneUri = 'tel:09126605578';
  static const whatsapp = 'https://wa.me/989126605578';
  static const instagram = 'https://instagram.com/rayangarden';
  static const instagramHandle = '@rayangarden';
  static const email = 'Rayan.Garden.ir@gmail.com';
  static const emailUri = 'mailto:Rayan.Garden.ir@gmail.com';
  static const map = 'https://maps.app.goo.gl/xgQ83dKfkBsaJPL26';
  static const gardenLatitude = 36.329028;
  static const gardenLongitude = 52.357389;
  static const website = 'https://rayangarden.com';
  static const addressFa = 'مازندران، آمل، کیلومتر ۱۲ جاده هراز، بعد از رستوران آریا، رزکه، دویست متر بعد از نگهبانی جنگلبانی، جادهٔ امامزاده هجده تن';
  static const addressEn = 'Mazandaran, Amol, km 12 of Haraz Road, after Arya Restaurant, Razkeh, 200 m past the forestry guard post, Emamzadeh Hejdah Tan road';
}
