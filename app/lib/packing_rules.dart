import 'l10n.dart';

// ---------------- Akıllı çanta: kurallar ----------------
// AI kullanılmaz. Liste gezinin ülkesinden, şehrinden, süresinden ve tarihinden
// (yakınsa gerçek hava tahmininden, uzaksa mevsimden) kurallarla çıkar.

enum Season { winter, spring, summer, autumn }

String seasonName(Season s) => switch (s) {
      Season.winter => t('kış', 'winter'),
      Season.spring => t('ilkbahar', 'spring'),
      Season.summer => t('yaz', 'summer'),
      Season.autumn => t('sonbahar', 'autumn'),
    };

/// Ayın mevsimi; güney yarımkürede (enlem < 0) mevsimler tersine döner.
Season seasonFor(DateTime date, double latitude) {
  final m = date.month;
  final north = m == 12 || m <= 2
      ? Season.winter
      : m <= 5
          ? Season.spring
          : m <= 8
              ? Season.summer
              : Season.autumn;
  if (latitude >= 0) return north;
  return const {
    Season.winter: Season.summer,
    Season.summer: Season.winter,
    Season.spring: Season.autumn,
    Season.autumn: Season.spring,
  }[north]!;
}

/// Gezi günleri için hava tahmini özeti (Open-Meteo).
class TripForecast {
  final double minTemp;
  final double maxTemp;
  final int rainyDays;
  const TripForecast({required this.minTemp, required this.maxTemp, required this.rainyDays});
}

class BagContext {
  final String country; // uygulamadaki Türkçe ad
  final String? city;
  final int? days;
  final DateTime? start;
  final double latitude;
  final TripForecast? forecast;
  final DateTime today;

  const BagContext({
    required this.country,
    this.city,
    this.days,
    this.start,
    required this.latitude,
    this.forecast,
    required this.today,
  });

  bool get abroad => country != 'Türkiye';
  Season get season => seasonFor(start ?? today, latitude);
}

class BagItem {
  /// Sabit kimlik: işaretler bu kimlikle saklanır, dil değişse de korunur.
  final String id;
  final String title;
  final String note;
  const BagItem(this.id, this.title, this.note);
}

// Türkiye'deki prizler C/F tipidir; bunlardan farklı olan ülkeler.
const _plugG = {'Birleşik Krallık', 'İrlanda', 'Malta', 'Kıbrıs', 'Singapur', 'Malezya', 'BAE', 'Katar', 'Suudi Arabistan', 'Umman', 'Kenya', 'Tanzanya'};
const _plugAB = {'ABD', 'Kanada', 'Meksika', 'Japonya', 'Kolombiya', 'Filipinler'};
const _plugI = {'Avustralya', 'Yeni Zelanda', 'Çin', 'Arjantin'};
const _plugL = {'İtalya', 'Vatikan', 'San Marino', 'Şili'};
const _plugThinOnly = {'İsviçre', 'İsrail'};

const _churchCover = {'İtalya', 'Vatikan', 'San Marino'};
const _templeCover = {'Tayland'};
const _mosqueCover = {'Mısır', 'Fas', 'BAE', 'Umman', 'Malezya', 'Endonezya'};

/// Gezi için önerilen eşyalar, önem sırasıyla.
List<BagItem> buildPackingList(BagContext c) {
  final items = <BagItem>[];
  final f = c.forecast;
  final season = c.season;

  // Belgeler ve para
  if (c.abroad) {
    items.add(BagItem('passport', t('Pasaport', 'Passport'),
        t('Vize sayfasını ve geçerlilik süresini kontrol et', 'Check the visa page and the expiry date')));
    items.add(BagItem('cards', t('Kart ve biraz nakit', 'Card and some cash'),
        t('Kartının yurt dışı kullanımı açık olsun', 'Make sure your card works abroad')));
  } else {
    items.add(BagItem('id', t('Kimlik', 'ID card'), t('Otelde ve müzelerde istenir', 'Hotels and museums ask for it')));
  }

  // Kültür
  if (_churchCover.contains(c.country)) {
    items.add(BagItem('shawl', t('İnce şal', 'Light scarf'),
        t('Kiliselerde omuz kapalı olmalı', 'Shoulders must be covered in churches')));
  } else if (_templeCover.contains(c.country)) {
    items.add(BagItem('shawl', t('İnce şal', 'Light scarf'),
        t('Tapınaklarda omuz ve diz kapalı olmalı', 'Shoulders and knees covered in temples')));
  } else if (_mosqueCover.contains(c.country)) {
    items.add(BagItem('shawl', t('İnce şal', 'Light scarf'),
        t('Camilerde omuz ve diz kapalı olmalı', 'Shoulders and knees covered in mosques')));
  }

  // Hava
  final rainy = f != null ? f.rainyDays > 0 : season != Season.summer;
  if (rainy) {
    items.add(BagItem('rain', t('Yağmurluk', 'Rain jacket'),
        f != null
            ? t('${f.rainyDays} gün yağmur bekleniyor', 'Rain expected on ${f.rainyDays} day(s)')
            : t('Bu mevsimde ara sıra yağar', 'It rains now and then this season')));
  }
  final cold = f != null ? f.minTemp < 5 : season == Season.winter;
  final hot = f != null ? f.maxTemp >= 25 : season == Season.summer;
  if (cold) {
    items.add(BagItem('coat', t('Mont', 'Warm coat'),
        f != null
            ? t('Gece ${f.minTemp.round()}° görülüyor', 'Nights go down to ${f.minTemp.round()}°')
            : t('Kış ayı, akşamları soğuk', 'Winter, cold evenings')));
    items.add(BagItem('hat', t('Bere ve eldiven', 'Hat and gloves'), t('Uzun yürüyüşlerde ısıtır', 'Keeps you warm on long walks')));
  } else if (!hot) {
    items.add(BagItem('layer', t('İnce hırka', 'Light layer'), t('Akşamları serinler', 'Evenings get cool')));
  }
  if (hot) {
    items.add(BagItem('sun', t('Güneş kremi ve şapka', 'Sunscreen and hat'),
        f != null
            ? t('Gündüz ${f.maxTemp.round()}°e çıkıyor', 'Days reach ${f.maxTemp.round()}°')
            : t('Yaz güneşi yakar', 'Summer sun burns')));
  }

  // Her gezide
  items.add(BagItem('shoes', t('Rahat ayakkabı', 'Comfortable shoes'),
      c.country == 'İtalya'
          ? t('Arnavut kaldırımı çok', 'Lots of cobblestones')
          : t('Gün boyu yürüyeceksin', 'You will walk all day')));
  items.add(BagItem('water', t('Su şişesi', 'Water bottle'),
      c.city == 'Roma'
          ? t('Roma çeşmelerinden doldurursun', 'Refill it at Rome\'s fountains')
          : t('Doldurulabilir olsun', 'A refillable one')));
  items.add(BagItem('power', t('Powerbank', 'Power bank'), t('Harita ve fotoğraf pili bitirir', 'Maps and photos drain the battery')));

  // Priz
  final plug = _plugG.contains(c.country)
      ? t('Üç köşeli G tipi prizler', 'Three-pin type G sockets')
      : _plugAB.contains(c.country)
          ? t('Yassı uçlu A/B tipi prizler', 'Flat-pin type A/B sockets')
          : _plugI.contains(c.country)
              ? t('Eğik uçlu I tipi prizler', 'Angled type I sockets')
              : _plugL.contains(c.country)
                  ? t('Bazı eski prizler üç delikli (L tipi)', 'Some older sockets have three holes (type L)')
                  : _plugThinOnly.contains(c.country)
                      ? t('İnce fiş girer, kalın topraklı fiş girmez', 'Thin plugs fit, thick grounded ones do not')
                      : c.country == 'Brezilya'
                          ? t('N tipi prizler, ince fiş çoğu zaman girer', 'Type N sockets; thin plugs usually fit')
                          : c.country == 'Güney Afrika'
                              ? t('Büyük yuvarlak uçlu M/N tipi prizler', 'Large round-pin type M/N sockets')
                              : c.country == 'Hindistan'
                                  ? t('D/M tipi prizler', 'Type D/M sockets')
                                  : c.country == 'Tayland'
                                      ? t('Karışık prizler, evrensel adaptör al', 'Mixed sockets, take a universal adapter')
                                      : null;
  if (plug != null) {
    items.add(BagItem('adapter', t('Priz dönüştürücü', 'Plug adapter'), plug));
  }

  // Uzun gezi
  if ((c.days ?? 0) >= 5) {
    items.add(BagItem('laundry', t('Küçük çamaşır deterjanı', 'Travel laundry soap'),
        t('Yolda bir kez yıkarsın, çanta hafif kalır', 'Wash once on the way and pack lighter')));
  }
  return items;
}
