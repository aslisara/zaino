import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';
import 'main.dart' show baseUrl, authHeaders;

/// Sunucunun gönderdiği 'yyyy-MM-dd' metnini tarihe çevirir (yoksa null).
DateTime? parseDay(dynamic value) {
  if (value is! String || value.isEmpty) return null;
  final d = DateTime.tryParse(value);
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

/// Tarihi sunucunun beklediği 'yyyy-MM-dd' biçimine çevirir.
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

const _monthsTr = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _weekdaysTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const _weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String monthShort(int month) => (appLang.value == 'en' ? _monthsEn : _monthsTr)[month - 1];
String weekdayShort(int weekday) => (appLang.value == 'en' ? _weekdaysEn : _weekdaysTr)[weekday - 1];

/// "14 Mar Cmt"
String dayLabel(DateTime d) => '${d.day} ${monthShort(d.month)} ${weekdayShort(d.weekday)}';

/// "14 – 17 Mar 2027", "30 Mar – 2 Nis 2027" veya "30 Ara 2026 – 2 Oca 2027"
String rangeLabel(DateTime start, DateTime? end) {
  final e = end ?? start;
  if (start == e) return '${start.day} ${monthShort(start.month)} ${start.year}';
  if (start.year != e.year) {
    return '${start.day} ${monthShort(start.month)} ${start.year} – ${e.day} ${monthShort(e.month)} ${e.year}';
  }
  if (start.month != e.month) {
    return '${start.day} ${monthShort(start.month)} – ${e.day} ${monthShort(e.month)} ${e.year}';
  }
  return '${start.day} – ${e.day} ${monthShort(e.month)} ${e.year}';
}

/// Gezi başlangıç tarihi seçtirir.
Future<DateTime?> pickTripStart(BuildContext context, DateTime? initial) {
  final today = dayOnly(DateTime.now());
  final init = initial ?? today;
  return showDatePicker(
    context: context,
    initialDate: init,
    firstDate: DateTime(today.year - 5),
    lastDate: DateTime(today.year + 5, 12, 31),
    helpText: t('Gezi başlangıç tarihi', 'Trip start date'),
    cancelText: t('Vazgeç', 'Cancel'),
    confirmText: t('Tamam', 'OK'),
  );
}

/// Sunucudan kısa ömürlü takvim linki alır ve .ics dosyasını açar; telefon
/// dosyayı takvim uygulamasıyla açıp gezinin günlerini etkinlik olarak ekler.
Future<void> addTripToCalendar(BuildContext context, dynamic tripId) async {
  final messenger = ScaffoldMessenger.of(context);
  void msg(String text) => messenger.showSnackBar(SnackBar(content: Text(text)));
  try {
    final res = await http.post(
      Uri.parse('$baseUrl/api/trips/$tripId/calendar-link'),
      headers: authHeaders(),
    );
    if (res.statusCode == 409) {
      msg(t('Önce gezinin başlangıç tarihini seç.', 'Pick the trip start date first.'));
      return;
    }
    if (res.statusCode != 200) {
      msg(t('Takvim bağlantısı alınamadı. Biraz sonra tekrar dene.', 'Could not get the calendar link. Try again in a moment.'));
      return;
    }
    final url = (jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>)['url'] as String;
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) {
      msg(t('Takvim dosyası açılamadı', 'Could not open the calendar file'));
    } else {
      msg(t('Takvim dosyası indirildi; açınca günler takvimine eklenir.',
          'Calendar file downloaded; open it to add the days to your calendar.'));
    }
  } catch (_) {
    msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
  }
}
