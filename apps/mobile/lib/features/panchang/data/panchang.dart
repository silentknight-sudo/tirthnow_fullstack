import 'dart:math' as math;

/// Drik Panchang computed on the phone: sun and moon positions (Meeus, low
/// precision), Lahiri ayanamsa, sunrise for Mathura. Good to a few minutes;
/// the screen says so and points to a pandit for muhurat decisions.
class PanchangPlace {
  const PanchangPlace(this.lat, this.lng);
  final double lat;
  final double lng;

  static const mathura = PanchangPlace(27.4924, 77.6737);
}

/// A limb (tithi, nakshatra, ...) prevailing at sunrise and when it ends.
class Limb {
  const Limb(this.index, this.endsAt);

  /// Zero-based index into the matching name list.
  final int index;
  final DateTime endsAt;
}

class Window {
  const Window(this.start, this.end);
  final DateTime start;
  final DateTime end;
}

class PanchangDay {
  const PanchangDay({
    required this.date,
    required this.sunrise,
    required this.sunset,
    required this.weekday,
    required this.tithi,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.monthIndex,
    required this.samvat,
    required this.moonPhase,
    required this.rahu,
    required this.yamaganda,
    required this.gulika,
    required this.abhijit,
    required this.brahma,
  });

  final DateTime date;
  final DateTime sunrise;
  final DateTime sunset;

  /// 0 = Sunday.
  final int weekday;

  /// 0..29: 0-14 Shukla, 15-29 Krishna.
  final Limb tithi;
  final Limb nakshatra;
  final Limb yoga;

  /// 0..10 into [karanaNames].
  final Limb karana;

  /// Purnimanta lunar month, 0 = Chaitra.
  final int monthIndex;

  /// Vikram Samvat.
  final int samvat;

  /// 0 new moon, 0.5 full moon.
  final double moonPhase;
  final Window rahu;
  final Window yamaganda;
  final Window gulika;
  final Window abhijit;
  final Window brahma;

  bool get shukla => tithi.index < 15;
}

double _rad(double d) => d * math.pi / 180;
double _norm(double d) => (d % 360 + 360) % 360;
double _jd(DateTime t) => t.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5;

double _sunLon(double jd) {
  final t = (jd - 2451545) / 36525;
  final l0 = 280.46646 + 36000.76983 * t;
  final m = _rad(357.52911 + 35999.05029 * t);
  final c =
      (1.914602 - 0.004817 * t) * math.sin(m) +
      0.019993 * math.sin(2 * m) +
      0.000289 * math.sin(3 * m);
  final omega = _rad(125.04 - 1934.136 * t);
  return _norm(l0 + c - 0.00569 - 0.00478 * math.sin(omega));
}

double _moonLon(double jd) {
  final t = (jd - 2451545) / 36525;
  final lp = 218.3164477 + 481267.88123421 * t;
  final d = _rad(297.8501921 + 445267.1114034 * t);
  final m = _rad(357.5291092 + 35999.0502909 * t);
  final mp = _rad(134.9633964 + 477198.8675055 * t);
  final f = _rad(93.2720950 + 483202.0175233 * t);
  final s =
      6.288774 * math.sin(mp) +
      1.274027 * math.sin(2 * d - mp) +
      0.658314 * math.sin(2 * d) +
      0.213618 * math.sin(2 * mp) -
      0.185116 * math.sin(m) -
      0.114332 * math.sin(2 * f) +
      0.058793 * math.sin(2 * d - 2 * mp) +
      0.057066 * math.sin(2 * d - m - mp) +
      0.053322 * math.sin(2 * d + mp) +
      0.045758 * math.sin(2 * d - m) -
      0.040923 * math.sin(m - mp) -
      0.034720 * math.sin(d) -
      0.030383 * math.sin(m + mp) +
      0.015327 * math.sin(2 * d - 2 * f) -
      0.012528 * math.sin(mp + 2 * f) +
      0.010980 * math.sin(mp - 2 * f) +
      0.010675 * math.sin(4 * d - mp) +
      0.010034 * math.sin(3 * mp) +
      0.008548 * math.sin(4 * d - 2 * mp);
  return _norm(lp + s);
}

/// Lahiri ayanamsa (~24.2° in 2026).
double _ayanamsa(double jd) => 23.853 + (jd - 2451545) / 365.25 * 0.013968;

double _elong(DateTime t) {
  final jd = _jd(t);
  return _norm(_moonLon(jd) - _sunLon(jd));
}

double _moonSid(DateTime t) {
  final jd = _jd(t);
  return _norm(_moonLon(jd) - _ayanamsa(jd));
}

double _sunSid(DateTime t) {
  final jd = _jd(t);
  return _norm(_sunLon(jd) - _ayanamsa(jd));
}

/// When `f(t) ~/ span` next changes after [from].
DateTime _nextChange(DateTime from, double Function(DateTime) f, double span) {
  final start = (f(from) / span).floor();
  var lo = from;
  var hi = from;
  for (var i = 0; i < 200; i++) {
    hi = hi.add(const Duration(minutes: 30));
    if ((f(hi) / span).floor() != start) break;
    lo = hi;
  }
  for (var i = 0; i < 18; i++) {
    final mid = lo.add(Duration(milliseconds: hi.difference(lo).inMilliseconds ~/ 2));
    if ((f(mid) / span).floor() == start) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return hi;
}

/// NOAA sunrise/sunset in UTC for a calendar day (`rise` false = sunset).
DateTime _sunEvent(DateTime day, PanchangPlace p, {required bool rise}) {
  final noonUtc = DateTime.utc(
    day.year,
    day.month,
    day.day,
    12,
  ).subtract(Duration(minutes: (p.lng * 4).round()));
  final jd = _jd(noonUtc);
  final t = (jd - 2451545) / 36525;
  final l0 = _norm(280.46646 + t * (36000.76983 + 0.0003032 * t));
  final m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
  final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
  final c =
      math.sin(_rad(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
      math.sin(_rad(2 * m)) * (0.019993 - 0.000101 * t) +
      math.sin(_rad(3 * m)) * 0.000289;
  final app = l0 + c - 0.00569 - 0.00478 * math.sin(_rad(125.04 - 1934.136 * t));
  final eps = 23.439291 - 0.0130042 * t + 0.00256 * math.cos(_rad(125.04 - 1934.136 * t));
  final decl = math.asin(math.sin(_rad(eps)) * math.sin(_rad(app)));
  final y = math.pow(math.tan(_rad(eps / 2)), 2).toDouble();
  final eqTime =
      4 *
      180 /
      math.pi *
      (y * math.sin(2 * _rad(l0)) -
          2 * e * math.sin(_rad(m)) +
          4 * e * y * math.sin(_rad(m)) * math.cos(2 * _rad(l0)) -
          0.5 * y * y * math.sin(4 * _rad(l0)) -
          1.25 * e * e * math.sin(2 * _rad(m)));
  final ha =
      math.acos(
        math.cos(_rad(90.833)) / (math.cos(_rad(p.lat)) * math.cos(decl)) -
            math.tan(_rad(p.lat)) * math.tan(decl),
      ) *
      180 /
      math.pi;
  final minutes = 720 - 4 * (p.lng + (rise ? ha : -ha)) - eqTime;
  return DateTime.utc(day.year, day.month, day.day).add(Duration(seconds: (minutes * 60).round()));
}

Window _segment(DateTime rise, DateTime set, int oneBased) {
  final part = set.difference(rise) ~/ 8;
  final start = rise.add(part * (oneBased - 1));
  return Window(start, start.add(part));
}

/// Panchang for the IST calendar day [day] (year/month/day are read as IST).
PanchangDay panchangFor(DateTime day, {PanchangPlace place = PanchangPlace.mathura}) {
  final d = DateTime.utc(day.year, day.month, day.day);
  final rise = _sunEvent(d, place, rise: true);
  final set = _sunEvent(d, place, rise: false);
  final weekday = d.weekday % 7;

  final el = _elong(rise);
  final tithi = Limb((el / 12).floor(), _nextChange(rise, _elong, 12));
  final nak = Limb((_moonSid(rise) / (360 / 27)).floor(), _nextChange(rise, _moonSid, 360 / 27));
  double yogaF(DateTime t) => _norm(_moonSid(t) + _sunSid(t));
  final yoga = Limb((yogaF(rise) / (360 / 27)).floor(), _nextChange(rise, yogaF, 360 / 27));
  final half = (el / 6).floor(); // 0..59
  final karanaIdx = half == 0
      ? 10 // Kimstughna
      : half >= 57
      ? 7 +
            (half - 57) // Shakuni, Chatushpada, Naga
      : (half - 1) % 7;
  final karana = Limb(karanaIdx, _nextChange(rise, _elong, 6));

  // Previous new moon → amanta month from the sun's rashi then.
  var nm = rise.subtract(Duration(minutes: (el / 12.19 * 1440).round()));
  for (var i = 0; i < 4; i++) {
    final e = _elong(nm);
    final off = e > 180 ? e - 360 : e;
    nm = nm.subtract(Duration(minutes: (off / 12.19 * 1440).round()));
  }
  final amanta = ((_sunSid(nm) / 30).floor() + 1) % 12;
  final shukla = tithi.index < 15;
  final month = shukla ? amanta : (amanta + 1) % 12;
  final samvat = d.month <= 4 && amanta >= 9 ? d.year + 56 : d.year + 57;

  final noonLen = set.difference(rise);
  final mid = rise.add(noonLen ~/ 2);
  final abh = noonLen ~/ 15;
  const rahuSeg = [8, 2, 7, 5, 6, 4, 3];
  const yamaSeg = [5, 4, 3, 2, 1, 7, 6];
  const guliSeg = [7, 6, 5, 4, 3, 2, 1];
  return PanchangDay(
    date: d,
    sunrise: rise,
    sunset: set,
    weekday: weekday,
    tithi: tithi,
    nakshatra: nak,
    yoga: yoga,
    karana: karana,
    monthIndex: month,
    samvat: samvat,
    moonPhase: el / 360,
    rahu: _segment(rise, set, rahuSeg[weekday]),
    yamaganda: _segment(rise, set, yamaSeg[weekday]),
    gulika: _segment(rise, set, guliSeg[weekday]),
    abhijit: Window(mid.subtract(abh ~/ 2), mid.add(abh ~/ 2)),
    brahma: Window(
      rise.subtract(const Duration(minutes: 96)),
      rise.subtract(const Duration(minutes: 48)),
    ),
  );
}

typedef Name = (String en, String hi);

const tithiNames = <Name>[
  ('Pratipada', 'प्रतिपदा'),
  ('Dwitiya', 'द्वितीया'),
  ('Tritiya', 'तृतीया'),
  ('Chaturthi', 'चतुर्थी'),
  ('Panchami', 'पंचमी'),
  ('Shashthi', 'षष्ठी'),
  ('Saptami', 'सप्तमी'),
  ('Ashtami', 'अष्टमी'),
  ('Navami', 'नवमी'),
  ('Dashami', 'दशमी'),
  ('Ekadashi', 'एकादशी'),
  ('Dwadashi', 'द्वादशी'),
  ('Trayodashi', 'त्रयोदशी'),
  ('Chaturdashi', 'चतुर्दशी'),
  ('Purnima', 'पूर्णिमा'),
];

Name tithiName(int i) => i == 29 ? ('Amavasya', 'अमावस्या') : tithiNames[i % 15];

const nakshatraNames = <Name>[
  ('Ashwini', 'अश्विनी'),
  ('Bharani', 'भरणी'),
  ('Krittika', 'कृत्तिका'),
  ('Rohini', 'रोहिणी'),
  ('Mrigashira', 'मृगशिरा'),
  ('Ardra', 'आर्द्रा'),
  ('Punarvasu', 'पुनर्वसु'),
  ('Pushya', 'पुष्य'),
  ('Ashlesha', 'आश्लेषा'),
  ('Magha', 'मघा'),
  ('Purva Phalguni', 'पूर्वा फाल्गुनी'),
  ('Uttara Phalguni', 'उत्तरा फाल्गुनी'),
  ('Hasta', 'हस्त'),
  ('Chitra', 'चित्रा'),
  ('Swati', 'स्वाति'),
  ('Vishakha', 'विशाखा'),
  ('Anuradha', 'अनुराधा'),
  ('Jyeshtha', 'ज्येष्ठा'),
  ('Mula', 'मूल'),
  ('Purva Ashadha', 'पूर्वाषाढ़ा'),
  ('Uttara Ashadha', 'उत्तराषाढ़ा'),
  ('Shravana', 'श्रवण'),
  ('Dhanishta', 'धनिष्ठा'),
  ('Shatabhisha', 'शतभिषा'),
  ('Purva Bhadrapada', 'पूर्वा भाद्रपद'),
  ('Uttara Bhadrapada', 'उत्तरा भाद्रपद'),
  ('Revati', 'रेवती'),
];

const yogaNames = <Name>[
  ('Vishkambha', 'विष्कम्भ'),
  ('Priti', 'प्रीति'),
  ('Ayushman', 'आयुष्मान'),
  ('Saubhagya', 'सौभाग्य'),
  ('Shobhana', 'शोभन'),
  ('Atiganda', 'अतिगण्ड'),
  ('Sukarma', 'सुकर्मा'),
  ('Dhriti', 'धृति'),
  ('Shula', 'शूल'),
  ('Ganda', 'गण्ड'),
  ('Vriddhi', 'वृद्धि'),
  ('Dhruva', 'ध्रुव'),
  ('Vyaghata', 'व्याघात'),
  ('Harshana', 'हर्षण'),
  ('Vajra', 'वज्र'),
  ('Siddhi', 'सिद्धि'),
  ('Vyatipata', 'व्यतीपात'),
  ('Variyana', 'वरीयान'),
  ('Parigha', 'परिघ'),
  ('Shiva', 'शिव'),
  ('Siddha', 'सिद्ध'),
  ('Sadhya', 'साध्य'),
  ('Shubha', 'शुभ'),
  ('Shukla', 'शुक्ल'),
  ('Brahma', 'ब्रह्म'),
  ('Indra', 'इन्द्र'),
  ('Vaidhriti', 'वैधृति'),
];

const karanaNames = <Name>[
  ('Bava', 'बव'),
  ('Balava', 'बालव'),
  ('Kaulava', 'कौलव'),
  ('Taitila', 'तैतिल'),
  ('Gara', 'गर'),
  ('Vanija', 'वणिज'),
  ('Vishti (Bhadra)', 'विष्टि (भद्रा)'),
  ('Shakuni', 'शकुनि'),
  ('Chatushpada', 'चतुष्पद'),
  ('Naga', 'नाग'),
  ('Kimstughna', 'किंस्तुघ्न'),
];

const varaNames = <Name>[
  ('Ravivar', 'रविवार'),
  ('Somvar', 'सोमवार'),
  ('Mangalvar', 'मंगलवार'),
  ('Budhvar', 'बुधवार'),
  ('Guruvar', 'गुरुवार'),
  ('Shukravar', 'शुक्रवार'),
  ('Shanivar', 'शनिवार'),
];

const monthNames = <Name>[
  ('Chaitra', 'चैत्र'),
  ('Vaishakha', 'वैशाख'),
  ('Jyeshtha', 'ज्येष्ठ'),
  ('Ashadha', 'आषाढ़'),
  ('Shravana', 'श्रावण'),
  ('Bhadrapada', 'भाद्रपद'),
  ('Ashwin', 'आश्विन'),
  ('Kartik', 'कार्तिक'),
  ('Margashirsha', 'मार्गशीर्ष'),
  ('Pausha', 'पौष'),
  ('Magha', 'माघ'),
  ('Phalguna', 'फाल्गुन'),
];
