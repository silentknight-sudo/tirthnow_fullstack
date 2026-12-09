/// Jaap catalogue: traditional naam jaap and mantras (public-domain texts).
/// `deity` picks the art in `assets/images/chant/<deity>.jpg`.
enum ChantCategory { naam, mantra, vedic }

class Chant {
  const Chant({
    required this.id,
    required this.deity,
    required this.deityEn,
    required this.deityHi,
    required this.text,
    required this.roman,
    required this.category,
    this.target = 108,
    this.popular = false,
  });

  final String id;
  final String deity;
  final String deityEn;
  final String deityHi;

  /// Mantra in Devanagari, as chanted.
  final String text;

  /// Roman transliteration shown under the mantra.
  final String roman;
  final ChantCategory category;
  final int target;
  final bool popular;

  String deityName(String lang) => lang == 'hi' ? deityHi : deityEn;
}

const chants = <Chant>[
  Chant(
    id: 'radhe-radhe',
    deity: 'radha-krishna',
    deityEn: 'Radha Rani',
    deityHi: 'राधा रानी',
    text: 'राधे राधे',
    roman: 'Radhe Radhe',
    category: ChantCategory.naam,
    popular: true,
  ),
  Chant(
    id: 'hare-krishna',
    deity: 'radha-krishna',
    deityEn: 'Radha Krishna',
    deityHi: 'राधा कृष्ण',
    text: 'हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे\nहरे राम हरे राम राम राम हरे हरे',
    roman: 'Hare Krishna Hare Krishna Krishna Krishna Hare Hare\nHare Rama Hare Rama Rama Rama Hare Hare',
    category: ChantCategory.naam,
    popular: true,
  ),
  Chant(
    id: 'om-radhe-krishnaya',
    deity: 'radha-krishna',
    deityEn: 'Radha Krishna',
    deityHi: 'राधा कृष्ण',
    text: 'ॐ राधे कृष्णाय नमः',
    roman: 'Om Radhe Krishnaya Namah',
    category: ChantCategory.mantra,
  ),
  Chant(
    id: 'vasudevaya',
    deity: 'krishna',
    deityEn: 'Shri Krishna',
    deityHi: 'श्री कृष्ण',
    text: 'ॐ नमो भगवते वासुदेवाय',
    roman: 'Om Namo Bhagavate Vasudevaya',
    category: ChantCategory.mantra,
    popular: true,
  ),
  Chant(
    id: 'ram',
    deity: 'ram',
    deityEn: 'Shri Ram',
    deityHi: 'श्री राम',
    text: 'श्री राम जय राम जय जय राम',
    roman: 'Shri Ram Jai Ram Jai Jai Ram',
    category: ChantCategory.naam,
    popular: true,
  ),
  Chant(
    id: 'ram-ram',
    deity: 'ram',
    deityEn: 'Shri Ram',
    deityHi: 'श्री राम',
    text: 'सिया राम जय राम जय जय राम',
    roman: 'Siya Ram Jai Ram Jai Jai Ram',
    category: ChantCategory.naam,
  ),
  Chant(
    id: 'hanuman',
    deity: 'hanuman',
    deityEn: 'Hanuman Ji',
    deityHi: 'हनुमान जी',
    text: 'ॐ श्री हनुमते नमः',
    roman: 'Om Shri Hanumate Namah',
    category: ChantCategory.mantra,
    popular: true,
  ),
  Chant(
    id: 'shiv',
    deity: 'shiv',
    deityEn: 'Shiv Ji',
    deityHi: 'शिव जी',
    text: 'ॐ नमः शिवाय',
    roman: 'Om Namah Shivaya',
    category: ChantCategory.mantra,
    popular: true,
  ),
  Chant(
    id: 'mahamrityunjaya',
    deity: 'shiv',
    deityEn: 'Shiv Ji',
    deityHi: 'शिव जी',
    text: 'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।\nउर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात्॥',
    roman: 'Om Tryambakam Yajamahe Sugandhim Pushtivardhanam\nUrvarukamiva Bandhanan Mrityor Mukshiya Mamritat',
    category: ChantCategory.vedic,
  ),
  Chant(
    id: 'gayatri',
    deity: 'gayatri',
    deityEn: 'Gayatri Mata',
    deityHi: 'गायत्री माता',
    text: 'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं\nभर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्॥',
    roman:
        'Om Bhur Bhuvah Svah Tat Savitur Varenyam\nBhargo Devasya Dhimahi Dhiyo Yo Nah Prachodayat',
    category: ChantCategory.vedic,
  ),
  Chant(
    id: 'ganesh',
    deity: 'ganesh',
    deityEn: 'Ganesh Ji',
    deityHi: 'गणेश जी',
    text: 'ॐ गं गणपतये नमः',
    roman: 'Om Gam Ganapataye Namah',
    category: ChantCategory.mantra,
  ),
  Chant(
    id: 'durga',
    deity: 'durga',
    deityEn: 'Maa Durga',
    deityHi: 'माँ दुर्गा',
    text: 'ॐ दुं दुर्गायै नमः',
    roman: 'Om Dum Durgayai Namah',
    category: ChantCategory.mantra,
  ),
  Chant(
    id: 'laxmi',
    deity: 'laxmi',
    deityEn: 'Maa Laxmi',
    deityHi: 'माँ लक्ष्मी',
    text: 'ॐ श्रीं महालक्ष्म्यै नमः',
    roman: 'Om Shreem Mahalakshmyai Namah',
    category: ChantCategory.mantra,
  ),
  Chant(
    id: 'saraswati',
    deity: 'saraswati',
    deityEn: 'Maa Saraswati',
    deityHi: 'माँ सरस्वती',
    text: 'ॐ ऐं सरस्वत्यै नमः',
    roman: 'Om Aim Saraswatyai Namah',
    category: ChantCategory.mantra,
  ),
  Chant(
    id: 'vishnu',
    deity: 'vishnu',
    deityEn: 'Shri Vishnu',
    deityHi: 'श्री विष्णु',
    text: 'ॐ नमो नारायणाय',
    roman: 'Om Namo Narayanaya',
    category: ChantCategory.mantra,
  ),
  Chant(
    id: 'shani',
    deity: 'shani',
    deityEn: 'Shani Dev',
    deityHi: 'शनि देव',
    text: 'ॐ शं शनैश्चराय नमः',
    roman: 'Om Sham Shanaishcharaya Namah',
    category: ChantCategory.mantra,
  ),
];

Chant chantById(String id) => chants.firstWhere((c) => c.id == id, orElse: () => chants.first);
