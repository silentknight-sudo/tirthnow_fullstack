/**
 * Mathura temples from the client's "Mathura ke Pramukh Mandir" guide (Dec 2026): about text,
 * deity, festivals, history and address for ten temples. Darshan times change with season and
 * festivals; the guide asks pilgrims to confirm locally. Coordinates of the five temples added
 * from the guide are approximate and must be checked (docs/CLIENT_SETUP_TODO.md).
 */
import { type TempleSeed } from './catalog-data';
import { type TempleFactsSeed } from './temple-facts';

type Pair = [en: string, hi: string];

export interface GuideEntry {
  address: string;
  /** Long "history and significance" text, shown under About. */
  history: Pair;
  /** One-line description (replaces the seed description when present). */
  description: Pair;
}

/** Temples in the guide that were not seeded before. They have no aarti schedule yet. */
export const GUIDE_TEMPLES: TempleSeed[] = [
  {
    city: 'mathura',
    slug: 'rangeshwar-mahadev',
    en: 'Shri Rangeshwar Mahadev',
    hi: 'श्री रंगेश्वर महादेव',
    lat: 27.4886,
    lng: 77.6758,
    tags: ['shiva', 'kshetrapal', 'ancient'],
    crowd: 1,
    description: 'Ancient Shiva temple, guardian (kshetrapal) of the south of Mathura.',
    aarti: [],
  },
  {
    city: 'mathura',
    slug: 'gayatri-tapobhumi',
    en: 'Gayatri Tapobhumi',
    hi: 'गायत्री तपोभूमि',
    lat: 27.5208,
    lng: 77.6668,
    tags: ['gayatri', 'ashram', 'peaceful'],
    crowd: 1,
    description:
      'Gayatri temple founded by Pt. Shriram Sharma Acharya, birthplace of the Gayatri Parivar.',
    aarti: [],
  },
  {
    city: 'mathura',
    slug: 'dirgh-vishnu-temple',
    en: 'Shri Dirgh Vishnu Temple',
    hi: 'श्री दीर्घ विष्णु मंदिर',
    lat: 27.5032,
    lng: 77.6808,
    tags: ['vishnu', 'ancient', 'old-city'],
    crowd: 1,
    description:
      'Hill-top temple in Ghiya Mandi where Krishna showed his giant Vishnu form before Kansa-vadh.',
    aarti: [],
  },
  {
    city: 'mathura',
    slug: 'adi-varah-temple',
    en: 'Shri Adi Varah Dev Ji Temple',
    hi: 'श्री आदि वराह देव जी मंदिर',
    lat: 27.5063,
    lng: 77.6818,
    tags: ['vishnu', 'varah', 'ancient', 'old-city'],
    crowd: 1,
    description: 'One of Mathura’s oldest temples, near Dwarkadhish, home of the Adi Varah murti.',
    aarti: [],
  },
  {
    city: 'mathura',
    slug: 'kali-mata-mandir-cantt',
    en: 'Kali Mata Mandir (Cantt)',
    hi: 'काली माता मंदिर (छावनी)',
    lat: 27.4842,
    lng: 77.6835,
    tags: ['devi', 'kali', 'navratri'],
    crowd: 1,
    description: 'Brajsiddhpeeth Shri Kali Maa temple in Mathura Cantonment.',
    aarti: [],
  },
];

const PH = (en: string, hi: string): Pair => [en, hi];

/** About facts from the guide; they replace the earlier generic facts for these temples. */
export const GUIDE_FACTS: Record<string, TempleFactsSeed> = {
  'shri-krishna-janmabhoomi': {
    built: PH(
      'Keshavdev temple of 1618 (Raja Veer Singh Deo Bundela of Orchha) destroyed in 1670; present complex built 1953–1982 by the Shri Krishna Janmabhoomi Trust (formed 1951).',
      'सन् 1618 में ओरछा के राजा वीरसिंह देव बुंदेला का केशवदेव मंदिर 1670 में ध्वस्त हुआ; वर्तमान परिसर 1953 से 1982 के बीच श्री कृष्ण जन्मभूमि ट्रस्ट (1951) ने बनवाया।',
    ),
    famous: PH(
      'The sacred spot in Kansa’s prison where Shri Krishna was born at midnight on Bhadrapad Krishna Ashtami.',
      'कंस के कारागार की वह पावन भूमि जहाँ भाद्रपद कृष्ण अष्टमी की अर्धरात्रि को श्री कृष्ण ने अवतार लिया।',
    ),
    highlights: [
      PH(
        'Deity: Shri Krishna (Keshavdev); Shri Radha-Krishna in Bhagavat Bhavan',
        'आराध्य: श्री कृष्ण (केशवदेव); भागवत भवन में श्री राधा-कृष्ण',
      ),
      PH(
        'Prison-shaped garbhagriha (birth place), Keshavdev temple and Bhagavat Bhavan',
        'कारागार-स्वरूप गर्भगृह (जन्मस्थल), केशवदेव मंदिर और भागवत भवन',
      ),
      PH(
        'Jagannath, Ram Darbar, Parad Shivling and Durga temples in Bhagavat Bhavan',
        'भागवत भवन में जगन्नाथ, राम दरबार, पारद शिवलिंग और दुर्गा देवी के मंदिर',
      ),
      PH(
        'Festivals: Shri Krishna Janmashtami, Lathmar Holi',
        'प्रमुख उत्सव: श्री कृष्ण जन्माष्टमी, लट्ठमार होली',
      ),
    ],
    visitors: PH('Crores of devotees from India and abroad', 'देश-विदेश के करोड़ों श्रद्धालु'),
    prohibited: [
      PH(
        'Mobile phones, cameras and bags (lockers outside)',
        'मोबाइल, कैमरा और बैग (बाहर लॉकर उपलब्ध)',
      ),
      PH('Leather items', 'चमड़े की वस्तुएँ'),
      PH('Shoes inside the complex', 'परिसर के अंदर जूते-चप्पल'),
      PH('Food, tobacco and lighters', 'खाने का सामान, तंबाकू और लाइटर'),
    ],
  },
  'dwarkadhish-temple': {
    built: PH(
      'Built in 1814–15 by Seth Gokul Das Parikh, treasurer of Gwalior (Scindia) state, with Maharaja Daulat Rao Scindia’s support.',
      'सन् 1814–15 में ग्वालियर (सिंधिया) रियासत के खजांची सेठ गोकुल दास पारीख ने महाराजा दौलतराव सिंधिया के सहयोग से बनवाया।',
    ),
    famous: PH(
      'Shri Krishna as Dwarkadhish with Radharani, served in the Pushtimarg tradition; famous for the Shravan Hindola festival.',
      'राधारानी के साथ द्वारकाधीश स्वरूप में श्री कृष्ण, पुष्टिमार्ग परंपरा से सेवा; श्रावण का हिंडोला उत्सव प्रसिद्ध।',
    ),
    highlights: [
      PH('Sampradaya: Pushtimarg (Vallabh sampradaya)', 'संप्रदाय: पुष्टिमार्ग (वल्लभ संप्रदाय)'),
      PH(
        'Eight jhanki darshans between about 6:30 am and 7:30 pm (vary by season)',
        'प्रातः लगभग 6:30 से सायं 7:30 के बीच आठ झाँकी दर्शन (मौसम अनुसार बदलते हैं)',
      ),
      PH(
        'Nathdwara-style paintings of Krishna leela in the Jagmohan',
        'जगमोहन में नाथद्वारा शैली की कृष्ण लीला चित्रकला',
      ),
      PH(
        'Festivals: Hindola (Shravan), Janmashtami, Radhashtami, Holi, Sharad Purnima',
        'प्रमुख उत्सव: हिंडोला (श्रावण), जन्माष्टमी, राधाष्टमी, होली, शरद पूर्णिमा',
      ),
    ],
    visitors: PH(
      'Devotees come from far and wide for the Jhulan darshan',
      'झूलन दर्शन के लिए दूर-दूर से भक्त आते हैं',
    ),
  },
  'kesava-deo-temple': {
    built: PH(
      'Believed to be one of four temples founded by Vajranabh, Shri Krishna’s great-grandson.',
      'मान्यता है कि श्री कृष्ण के प्रपौत्र वज्रनाभ द्वारा स्थापित चार देवालयों में से एक।',
    ),
    famous: PH(
      'Keshav Dev Ji is worshipped as the presiding deity of Mathura; his name has been linked with the Janmasthan for centuries.',
      'केशव देव जी मथुरा के अधिष्ठाता देव के रूप में पूजे जाते हैं; उनका नाम सदियों से जन्मस्थान से जुड़ा है।',
    ),
    highlights: [
      PH(
        'Chhappan Bhog on Basant Panchami — lakhs of devotees',
        'बसंत पंचमी पर छप्पन भोग — लाखों श्रद्धालु',
      ),
      PH(
        'Thakur Keshav Dev’s procession from Vishram Ghat on Rang Bharni Ekadashi',
        'रंग भरनी एकादशी पर विश्राम घाट से ठाकुर केशव देव की सवारी',
      ),
      PH('Deepotsav on Narak Chaudas (Chhoti Diwali)', 'नरक चौदस (छोटी दीपावली) पर दीपोत्सव'),
    ],
    visitors: PH('Lakhs of devotees on Basant Panchami', 'बसंत पंचमी पर लाखों श्रद्धालु'),
  },
  'gita-mandir': {
    built: PH(
      'Built by industrialist Seth Jugal Kishore Birla in memory of his parents.',
      'उद्योगपति सेठ जुगल किशोर बिड़ला ने अपने माता-पिता की स्मृति में बनवाया।',
    ),
    famous: PH(
      'Dedicated to the Bhagavad Gita; Shri Lakshminarayan in the sanctum with Garud Ji facing him.',
      'श्रीमद्भगवद्गीता को समर्पित; गर्भगृह में श्री लक्ष्मीनारायण और सामने हाथ जोड़े गरुड़ जी।',
    ),
    highlights: [
      PH('Gita Stambh carved with verses of the Gita', 'गीता के श्लोकों से सजा गीता स्तंभ'),
      PH('Red sandstone and marble architecture', 'लाल बलुआ पत्थर और संगमरमर की भव्य वास्तुकला'),
      PH(
        'Krishna’s chariot tableau and a small Hanuman temple',
        'श्री कृष्ण के रथ की झाँकी और छोटा हनुमान मंदिर',
      ),
      PH('Quiet, green courtyard to rest after darshan', 'शांत, हरा-भरा प्रांगण'),
    ],
  },
  'rangeshwar-mahadev': {
    built: PH(
      'Believed to have been founded by Vajranabh, Shri Krishna’s great-grandson.',
      'मान्यता है कि श्री कृष्ण के प्रपौत्र वज्रनाभ ने इनकी स्थापना की।',
    ),
    famous: PH(
      'Guardian Shiva (kshetrapal) of the south of Mathura — one of the four direction-guardian Shiva temples.',
      'मथुरा के दक्षिण दिशा के रक्षक (क्षेत्रपाल) शिव — चार दिशा-रक्षक शिव मंदिरों में से एक।',
    ),
    highlights: [
      PH(
        'Other guardians: Pipleshwar (east), Bhuteshwar (west), Gokarneshwar (north)',
        'अन्य रक्षक: पिपलेश्वर (पूर्व), भूतेश्वर (पश्चिम), गोकर्णेश्वर (उत्तर)',
      ),
      PH(
        'Ancient murtis of Hanuman Ji, Lakshminarayan, Nandi and Ram-Sita-Lakshman; Mahakali temple',
        'हनुमान जी, लक्ष्मीनारायण, नंदी और श्रीराम-सीता-लक्ष्मण की प्राचीन प्रतिमाएँ; महाकाली मंदिर',
      ),
      PH(
        'Huge crowds for jalabhishek in Shravan and on Mahashivratri',
        'श्रावण और महाशिवरात्रि पर जलाभिषेक के लिए भारी भीड़',
      ),
    ],
  },
  'bhuteshwar-mahadev': {
    built: PH(
      'Counted among the most ancient temples of Mathura; east-facing.',
      'मथुरा के प्राचीनतम मंदिरों में गिना जाता है; पूर्वाभिमुख मंदिर।',
    ),
    famous: PH(
      'Guardian Shiva of the west of Mathura, believed to protect the city from evil; seen as a form of Kashi Vishwanath.',
      'मथुरा के पश्चिम दिशा के रक्षक शिव, जो नगर को बुरी शक्तियों से बचाते हैं; काशी विश्वनाथ का स्वरूप माने जाते हैं।',
    ),
    highlights: [
      PH(
        'Linked to the cave of Patal Devi; regarded by some as a Shaktipeeth',
        'पाताल देवी की गुफा से जुड़ा; एक मान्यता के अनुसार शक्तिपीठ',
      ),
      PH(
        'Lattice side door that carries jalabhishek water to the Shivling',
        'जालीदार पार्श्व द्वार से शिवलिंग तक जल पहुँचाने की व्यवस्था',
      ),
      PH('About 1 km from Shri Krishna Janmasthan', 'श्री कृष्ण जन्मस्थान से लगभग 1 किमी'),
      PH(
        'Small fair on Mahashivratri; crowds in Shravan',
        'महाशिवरात्रि पर छोटा मेला; श्रावण में भीड़',
      ),
    ],
  },
  'gayatri-tapobhumi': {
    built: PH(
      'Founded by Pt. Shriram Sharma Acharya after completing 24 Gayatri mahapurashcharans; Gayatri Mata’s murti installed on Gayatri Jayanti 1953 (some sources say 1950).',
      'पंडित श्रीराम शर्मा आचार्य ने 24 गायत्री महापुरश्चरण पूर्ण होने पर स्थापना की; गायत्री माता की प्रतिष्ठा गायत्री जयंती 1953 को (कुछ स्रोतों में 1950)।',
    ),
    famous: PH(
      'Founding centre of the Akhil Vishwa Gayatri Parivar and the starting point of the Yug Nirman Yojana.',
      'अखिल विश्व गायत्री परिवार की स्थापना का केंद्र और युग निर्माण योजना का आरंभ-स्थल।',
    ),
    highlights: [
      PH(
        'Each mahapurashcharan is 24 lakh Gayatri mantras; the sadhana took 24 years',
        'हर महापुरश्चरण में 24 लाख गायत्री मंत्र; साधना 24 वर्षों में पूर्ण',
      ),
      PH(
        'Built with Acharya Ji’s property and Mata Bhagwati Devi’s jewellery',
        'आचार्य जी की संपत्ति और माता भगवती देवी के आभूषणों के दान से निर्मित',
      ),
      PH(
        'Centre for self-reliant education and spiritual literature',
        'आत्मनिर्भर शिक्षा और साहित्य-प्रकाशन का केंद्र',
      ),
    ],
  },
  'dirgh-vishnu-temple': {
    built: PH(
      'Mentioned in the Varah Purana, Narad Purana, Garg Samhita and Bhagavat on the bank of Vishnu Ghat; the original temple no longer stands.',
      'वराह पुराण, नारद पुराण, गर्ग संहिता और श्रीमद्भागवत में विष्णु घाट के तट पर उल्लेख; मूल मंदिर अब विद्यमान नहीं।',
    ),
    famous: PH(
      'Where Shri Krishna showed his giant Vishnu form, with conch, discus, mace and lotus, to his friends before killing Kansa.',
      'जहाँ कंस-वध से पूर्व श्री कृष्ण ने सखाओं को शंख, चक्र, गदा, पद्मधारी दीर्घ विष्णु स्वरूप के दर्शन कराए।',
    ),
    highlights: [
      PH(
        'Deity: Shri Dirgh Vishnu (shankh, chakra, gada, padma)',
        'आराध्य: श्री दीर्घ विष्णु (शंख, चक्र, गदा, पद्मधारी)',
      ),
      PH(
        'High up in Ghiya Mandi, near Bharatpur Gate, Chowk Bazaar',
        'घीया मंडी में भरतपुर गेट के निकट, काफी ऊँचाई पर',
      ),
    ],
  },
  'adi-varah-temple': {
    built: PH(
      'Among the oldest temples of Mathura; the murti was installed by Shatrughna after slaying Lavanasur.',
      'मथुरा के प्राचीनतम मंदिरों में से एक; लवणासुर-वध के बाद महाराज शत्रुघ्न ने मूर्ति प्रतिष्ठित की।',
    ),
    famous: PH(
      'The Adi Varah murti travelled from Indra’s heaven to Lanka, then Ayodhya, before Shatrughna brought it to Mathura.',
      'आदि वराह की मूर्ति स्वर्ग से लंका, फिर अयोध्या पहुँची और शत्रुघ्न जी इसे मथुरा लाए।',
    ),
    highlights: [
      PH(
        'One of Mathura’s four Varah murtis: Shwet, Lal, Kapil and Adi Varah',
        'मथुरा के चार वराह विग्रह: श्वेत, लाल, कपिल और आदि वराह',
      ),
      PH('In Manik Chowk, near Dwarkadhish temple', 'मानिक चौक में, द्वारकाधीश मंदिर के निकट'),
    ],
  },
  'kali-mata-mandir-cantt': {
    built: PH(
      'Known as Brajsiddhpeeth Shri Kali Maa Mandir.',
      'बृजसिद्धपीठ श्री काली माँ मंदिर के नाम से प्रसिद्ध।',
    ),
    famous: PH(
      'Dark murti of Maa Kali adorned with flowers, chunri and jewellery.',
      'फूलों, चुनरी और आभूषणों से सजी माँ काली की श्याम मूर्ति।',
    ),
    highlights: [
      PH(
        'Near Tank Chauraha on the old bus stand road, Mathura Cantt',
        'मथुरा कैंट में टैंक चौराहे के पास, पुराने बस स्टैंड मार्ग पर',
      ),
      PH('Special darshan and puja during Navratri', 'नवरात्रि पर विशेष दर्शन-पूजन'),
    ],
  },
};

/** Address and long about text from the guide. */
export const GUIDE_DETAILS: Record<string, GuideEntry> = {
  'shri-krishna-janmabhoomi': {
    address: 'Katra Keshav Dev, Mathura',
    description: PH(
      'The sacred birthplace of Shri Krishna in Katra Keshav Dev, Mathura.',
      'कटरा केशव देव, मथुरा में श्री कृष्ण की पावन जन्मभूमि।',
    ),
    history: PH(
      'Shri Krishna Janmasthan in Katra Keshav Dev is revered as the place where Shri Krishna was born in Kansa’s prison at midnight on Bhadrapad Krishna Ashtami in the Dwapar age. Temples here were built and destroyed many times: Raja Veer Singh Deo Bundela of Orchha built a grand Keshavdev temple in 1618, which was demolished in 1670 under Aurangzeb. In the 20th century, inspired by Pt. Madan Mohan Malaviya and supported by Jugal Kishore Birla, the site was restored; the Shri Krishna Janmabhoomi Trust was formed in 1951 and the present complex was built between 1953 and 1982.\n\nThe complex holds the prison-shaped sanctum, the Keshavdev temple and the Bhagavat Bhavan, which also houses Jagannath, Ram Darbar, a Parad Shivling and Durga temples. Its large stage hosts discourses, Ram Katha, Bhagavat Katha, Ramleela and Raasleela all year. Huge crowds come for Bal Krishna darshan on Janmashtami, and Lathmar Holi is celebrated with great joy.',
      'कटरा केशव देव क्षेत्र में स्थित श्री कृष्ण जन्मस्थान को वह पावन भूमि माना जाता है जहाँ द्वापर युग में कंस के कारागार में भाद्रपद कृष्ण अष्टमी की अर्धरात्रि को भगवान श्री कृष्ण ने अवतार लिया था। यहाँ समय-समय पर मंदिर बनते और टूटते रहे। सन् 1618 में ओरछा के राजा वीरसिंह देव बुंदेला ने भव्य केशवदेव मंदिर बनवाया, जिसे 1670 में औरंगज़ेब के शासनकाल में ध्वस्त कर दिया गया। बीसवीं सदी में पंडित मदन मोहन मालवीय की प्रेरणा और जुगल किशोर बिड़ला के सहयोग से इस स्थल का पुनरुद्धार हुआ। 1951 में श्री कृष्ण जन्मभूमि ट्रस्ट बना और वर्तमान परिसर 1953 से 1982 के बीच बना।\n\nपरिसर में कारागार-स्वरूप गर्भगृह, केशवदेव मंदिर और भागवत भवन प्रमुख हैं; भागवत भवन में जगन्नाथ मंदिर, राम दरबार, पारद शिवलिंग और दुर्गा देवी के मंदिर भी हैं। विशाल रंगमंच पर वर्षभर प्रवचन, राम कथा, भागवत कथा, रामलीला और रासलीला होती हैं। जन्माष्टमी पर बाल कृष्ण के दर्शन के लिए अपार भीड़ उमड़ती है और लट्ठमार होली भी बड़े उल्लास से मनाई जाती है।',
    ),
  },
  'dwarkadhish-temple': {
    address: 'Near Vishram Ghat, Mathura',
    description: PH(
      'Pushtimarg temple of Shri Dwarkadhish near Vishram Ghat, famous for the Shravan Hindola.',
      'विश्राम घाट के समीप श्री द्वारकाधीश का पुष्टिमार्गीय मंदिर, श्रावण के हिंडोले के लिए प्रसिद्ध।',
    ),
    history: PH(
      'The world-famous Dwarkadhish temple stands in the heart of Mathura near Vishram Ghat. The present temple was built in 1814–15 under Seth Gokul Das Parikh, treasurer of the Gwalior (Scindia) state, with the support of Maharaja Daulat Rao Scindia. In this Rajasthani-style temple, worship follows the Pushtimarg tradition, and Shri Krishna is seated as Dwarkadhish with Radharani.\n\nNathdwara-style paintings of Krishna leela adorn the Jagmohan. By tradition there are eight jhanki darshans between about 6:30 am and 7:30 pm (times change with season and festivals). Besides Janmashtami, the Shravan Hindola is the most famous festival, when Thakur Ji is swung in gold, silver, fruit and flower swings. Radhashtami, Holi, Diwali and Sharad Purnima are also celebrated grandly.',
      'विश्वप्रसिद्ध द्वारकाधीश मंदिर शहर के बीचोंबीच, विश्राम घाट के निकट स्थित है। वर्तमान भव्य मंदिर का निर्माण सन् 1814–15 में ग्वालियर रियासत (सिंधिया) के खजांची सेठ गोकुल दास पारीख की देखरेख में, महाराजा दौलतराव सिंधिया के सहयोग से हुआ। राजस्थानी शैली के इस मंदिर में पुष्टिमार्ग की परंपरा से सेवा-पूजा होती है और श्री कृष्ण द्वारकाधीश स्वरूप में राधारानी के साथ विराजमान हैं।\n\nजगमोहन में नाथद्वारा शैली की चित्रकला से कृष्ण लीलाओं का चित्रण है। परंपरा अनुसार प्रातः लगभग 6:30 से सायं 7:30 के बीच आठ बार झाँकियों के दर्शन होते हैं (समय मौसम और उत्सव के अनुसार बदल सकता है)। श्रावण का हिंडोला उत्सव यहाँ का सबसे प्रसिद्ध आयोजन है, जिसमें ठाकुर जी को सोने-चाँदी और फल-फूलों के हिंडोलों में झुलाया जाता है। राधाष्टमी, होली, दीपावली और शरद पूर्णिमा भी धूमधाम से मनाई जाती हैं।',
    ),
  },
  'kesava-deo-temple': {
    address: 'Near Shri Krishna Janmasthan, Mathura',
    description: PH(
      'Temple of Shri Keshav Dev Ji, presiding deity of Mathura, beside the Janmasthan.',
      'मथुरा के अधिष्ठाता देव श्री केशव देव जी का मंदिर, जन्मस्थान के निकट।',
    ),
    history: PH(
      'This temple is believed to be one of the four temples founded by Vajranabh, Shri Krishna’s great-grandson. Keshav Dev Ji is worshipped as the presiding deity of Mathura, and his name has been linked with the Janmasthan (Katra Keshav Dev) for centuries.\n\nEvery festival is celebrated here, but the Chhappan Bhog on Basant Panchami is special, drawing lakhs of devotees. On Rang Bharni Ekadashi, Thakur Keshav Dev’s procession from Vishram Ghat is a highlight for all, including foreign devotees, and a Deepotsav is held on Narak Chaudas (Chhoti Diwali).',
      'मान्यता है कि यह मंदिर श्री कृष्ण के प्रपौत्र वज्रनाभ द्वारा स्थापित चार देवालयों में से एक है। केशव देव जी मथुरा के अधिष्ठाता देव के रूप में पूजे जाते हैं और उनका नाम सदियों से श्री कृष्ण जन्मस्थान (कटरा केशव देव) से जुड़ा रहा है।\n\nयहाँ वर्षभर सभी पर्व हर्षोल्लास से मनाए जाते हैं, किंतु बसंत पंचमी का छप्पन भोग इसे अनोखी छटा देता है और लाखों श्रद्धालु दर्शन को आते हैं। रंग भरनी एकादशी पर विश्राम घाट से निकलने वाली ठाकुर केशव देव की सवारी मुख्य आकर्षण होती है, और नरक चौदस पर दीपोत्सव भी होता है।',
    ),
  },
  'gita-mandir': {
    address: 'Mathura–Vrindavan Road, Mathura',
    description: PH(
      'Birla Mandir on the Mathura–Vrindavan road, dedicated to the Bhagavad Gita.',
      'मथुरा–वृंदावन मार्ग पर श्रीमद्भगवद्गीता को समर्पित बिरला मंदिर।',
    ),
    history: PH(
      'Gita Mandir, also called Birla Mandir, on the Mathura–Vrindavan road is dedicated to the Bhagavad Gita. It was built by industrialist and philanthropist Seth Jugal Kishore Birla in memory of his parents. Shri Lakshminarayan is seated in the main sanctum, with Garud Ji standing before him with folded hands.\n\nBuilt of red sandstone and marble, the temple is known for its architecture. Its main attraction is the Gita Stambh, decorated with verses of the Gita, along with a tableau of Krishna’s chariot and a small Hanuman temple. The calm, open, green courtyard is good for resting after darshan.',
      'मथुरा–वृंदावन मार्ग पर स्थित गीता मंदिर, जिसे बिरला मंदिर भी कहते हैं, श्रीमद्भगवद्गीता को समर्पित है। इसे उद्योगपति और समाजसेवी सेठ जुगल किशोर बिड़ला ने अपने माता-पिता की स्मृति में बनवाया। मुख्य गर्भगृह में भगवान लक्ष्मीनारायण विराजमान हैं और ठीक सामने उनके वाहन गरुड़ जी हाथ जोड़े स्थापित हैं।\n\nलाल बलुआ पत्थर और संगमरमर से बना यह मंदिर अपनी भव्य वास्तुकला के लिए जाना जाता है। परिसर का प्रमुख आकर्षण गीता के श्लोकों से सजा गीता स्तंभ है; यहाँ श्री कृष्ण के रथ की झाँकी और एक छोटा हनुमान मंदिर भी है। शांत, खुला, हरा-भरा प्रांगण दर्शन के बाद विश्राम के लिए उपयुक्त है।',
    ),
  },
  'rangeshwar-mahadev': {
    address: 'South Mathura',
    description: PH(
      'Ancient Shiva temple, guardian of the south of Mathura.',
      'मथुरा के दक्षिण दिशा के रक्षक शिव का प्राचीन मंदिर।',
    ),
    history: PH(
      'Rangeshwar Mahadev holds a special place among Mathura’s ancient Shiva temples. Of the four Shiva temples that guard Mathura’s directions, he is the guardian (kshetrapal) of the south; the others are Pipleshwar (east), Bhuteshwar (west) and Gokarneshwar (north). He is believed to have been installed by Vajranabh, Shri Krishna’s great-grandson.\n\nThe complex also has ancient murtis of Hanuman Ji, Lakshminarayan, Nandi and Shri Ram-Sita-Lakshman, and a Mahakali temple. Large numbers of devotees come for jalabhishek in Shravan and on Mahashivratri.',
      'मथुरा के प्राचीन शिवालयों में रंगेश्वर महादेव का विशेष स्थान है। मथुरा की रक्षा करने वाले चार दिशा-रक्षक शिव मंदिरों में इन्हें दक्षिण दिशा का रक्षक (क्षेत्रपाल) माना जाता है; अन्य तीन पिपलेश्वर (पूर्व), भूतेश्वर (पश्चिम) और गोकर्णेश्वर (उत्तर) हैं। मान्यता है कि श्री कृष्ण के प्रपौत्र वज्रनाभ ने इनकी स्थापना की थी।\n\nपरिसर में हनुमान जी, लक्ष्मीनारायण, नंदी तथा श्रीराम-सीता-लक्ष्मण की प्राचीन प्रतिमाएँ भी पूजी जाती हैं और महाकाली का मंदिर भी है। श्रावण मास और महाशिवरात्रि पर बड़ी संख्या में भक्त जलाभिषेक के लिए आते हैं।',
    ),
  },
  'bhuteshwar-mahadev': {
    address: 'About 1 km from Shri Krishna Janmasthan, Mathura',
    description: PH(
      'One of Mathura’s oldest temples, guardian Shiva of the west.',
      'मथुरा के प्राचीनतम मंदिरों में से एक, पश्चिम दिशा के रक्षक शिव।',
    ),
    history: PH(
      'The east-facing Bhuteshwar Mahadev temple is counted among the oldest temples of Mathura, with the Bhuteshwar Shivling in its sanctum. Among Mathura’s four direction-guardian Shiva temples he guards the west, and folk belief holds that he protects the city and its people from evil. He is also seen as a form of Kashi Vishwanath.\n\nThe cave of Patal Devi is said to be connected to the complex, and by one belief the place is also a Shaktipeeth. A lattice side door lets jalabhishek water reach the Shivling. A small fair is held on Mahashivratri, and Shravan brings large crowds.',
      'पूर्वाभिमुख भूतेश्वर महादेव मंदिर को मथुरा के प्राचीनतम मंदिरों में गिना जाता है; गर्भगृह में भूतेश्वर महादेव का शिवलिंग स्थापित है। चार दिशा-रक्षक शिव मंदिरों में इन्हें पश्चिम दिशा का रक्षक माना जाता है और लोक मान्यता है कि भूतेश्वर महादेव नगर व नगरवासियों को बुरी शक्तियों से बचाते हैं। इन्हें काशी विश्वनाथ का स्वरूप भी माना जाता है।\n\nपरिसर से पाताल देवी की गुफा भी जुड़ी बताई जाती है और एक मान्यता के अनुसार यह शक्तिपीठ भी है। जालीदार पार्श्व द्वार से शिवलिंग तक जल पहुँचाने की विशेष व्यवस्था है। महाशिवरात्रि पर छोटा मेला लगता है और श्रावण में भक्तों की भीड़ रहती है।',
    ),
  },
  'gayatri-tapobhumi': {
    address: 'Mathura–Vrindavan Road, Mathura',
    description: PH(
      'Gayatri temple and ashram founded by Pt. Shriram Sharma Acharya.',
      'पंडित श्रीराम शर्मा आचार्य द्वारा स्थापित गायत्री मंदिर एवं आश्रम।',
    ),
    history: PH(
      'Gayatri Tapobhumi was founded by Pt. Shriram Sharma Acharya on completing his 24 Gayatri mahapurashcharans — each one is 24 lakh Gayatri mantras, and the sadhana took 24 years. Gayatri Mata’s murti was installed here on Gayatri Jayanti 1953 (some sources give 1950). To buy the land and build the temple, Acharya Ji sold his property and his wife Mata Bhagwati Devi donated her jewellery.\n\nIt is where the Akhil Vishwa Gayatri Parivar was founded and where the Yug Nirman Yojana’s thought-revolution movement began. The message that the Gayatri mantra is the mother of the four Vedas is written on its walls. It is also a centre for self-reliant education and publishing.',
      'गायत्री तपोभूमि की स्थापना पंडित श्रीराम शर्मा आचार्य ने अपने 24 गायत्री महापुरश्चरणों की पूर्णाहुति पर की थी। प्रत्येक महापुरश्चरण में 24 लाख गायत्री मंत्रों का जप होता है और यह साधना 24 वर्षों में पूर्ण हुई। यहाँ गायत्री माता की मूर्ति की प्रतिष्ठा गायत्री जयंती 1953 को हुई (कुछ स्रोतों में 1950)। भूमि और निर्माण के लिए आचार्य जी ने अपनी संपत्ति बेची और माता भगवती देवी ने अपने आभूषण दान किए।\n\nयह अखिल विश्व गायत्री परिवार की स्थापना का केंद्र और युग निर्माण योजना के विचार-क्रांति अभियान का आरंभ-स्थल है। गायत्री मंत्र के चारों वेदों की माता होने का संदेश मंदिर की दीवारों पर अंकित है। यह आत्मनिर्भर शिक्षा कार्यक्रम और साहित्य-प्रकाशन का भी प्रमुख केंद्र है।',
    ),
  },
  'dirgh-vishnu-temple': {
    address: 'Ghiya Mandi, near Bharatpur Gate, Chowk Bazaar, Mathura',
    description: PH(
      'Hill-top temple of Shri Dirgh Vishnu in Ghiya Mandi.',
      'घीया मंडी में ऊँचाई पर स्थित श्री दीर्घ विष्णु मंदिर।',
    ),
    history: PH(
      'The temple stands high up in Mathura’s Ghiya Mandi near Bharatpur Gate. The Varah Purana, Narad Purana, Garg Samhita and Shrimad Bhagavat mention this place on the bank of Vishnu Ghat. It is believed to date from Shri Krishna’s time, though the original temple no longer stands.\n\nThe story goes that as Krishna walked with his cowherd friends and Balram towards Kansa’s arena, Shridama and the others asked how such a small, tender boy could kill the mighty Kansa. Krishna then showed them his giant (dirgh) Vishnu form holding conch, discus, mace and lotus. The temple is named Shri Dirgh Vishnu in memory of that form.',
      'यह मंदिर मथुरा की घीया मंडी में, भरतपुर गेट के निकट काफी ऊँचाई पर स्थित है। वराह पुराण, नारद पुराण, गर्ग संहिता और श्रीमद्भागवत में इस स्थान का उल्लेख विष्णु घाट के तट पर मिलता है। मान्यता है कि यह मंदिर श्री कृष्ण के समय से जुड़ा है, यद्यपि मूल मंदिर अब विद्यमान नहीं है।\n\nकथा है कि श्री कृष्ण कंस-वध के लिए गोप सखाओं और बलदेव जी के साथ रंगभूमि जा रहे थे, तब श्रीदामा आदि सखाओं ने पूछा – “सखे, तुम इतने सुकोमल शरीर से महाबलवान कंस को कैसे मारोगे?” तब श्री कृष्ण ने शंख, चक्र, गदा और पद्म धारण किए अपने दीर्घ विष्णु स्वरूप के दर्शन कराए। इसी स्मृति में यह श्री दीर्घ विष्णु मंदिर कहलाता है।',
    ),
  },
  'adi-varah-temple': {
    address: 'Manik Chowk, near Dwarkadhish Temple, Mathura',
    description: PH(
      'Ancient temple of Bhagwan Adi Varah in Manik Chowk.',
      'मानिक चौक में भगवान आदि वराह का प्राचीन मंदिर।',
    ),
    history: PH(
      'The ancient temple of Shri Adi Varah Dev Ji stands in Manik Chowk near the Dwarkadhish temple and is counted among the oldest temples of the city. Braj tradition knows four Varah murtis in Mathura — Shwet, Lal, Kapil and Adi Varah.\n\nIt is said that at the start of Satyug the sage Kapil worshipped Adi Varah. Indra took the murti to heaven to please him; Ravan defeated Indra and installed it in Lanka; after slaying Ravan, Shri Ram placed it in his palace at Ayodhya. When Shatrughna set out to slay Lavanasur, he asked Shri Ram for the murti and, after his victory, installed it in Mathura.',
      'श्री आदि वराह देव जी का प्राचीन मंदिर मानिक चौक में, द्वारकाधीश मंदिर के निकट स्थित है और इसे नगर के सबसे प्राचीन मंदिरों में गिना जाता है। ब्रज परंपरा में मथुरा के चार वराह विग्रहों – श्वेत, लाल, कपिल और आदि वराह – की मान्यता है।\n\nमान्यता है कि सतयुग के आरंभ में कपिल ऋषि भगवान आदिवराह के उपासक थे। देवराज इन्द्र ने वराह-विग्रह को स्वर्ग में प्रतिष्ठित किया, रावण ने इन्द्र को पराजित कर उसे लंका में स्थापित किया, और रावण-वध के बाद भगवान श्री राम ने उसे अयोध्या के राजमहल में स्थापित किया। लवणासुर-वध के लिए जाते समय महाराज शत्रुघ्न यह मूर्ति श्रीराम से माँगकर लाए और मथुरापुरी में प्रतिष्ठित की।',
    ),
  },
  'kali-mata-mandir-cantt': {
    address: 'Near Tank Chauraha, old bus stand road, Mathura Cantt',
    description: PH(
      'Brajsiddhpeeth Shri Kali Maa temple in Mathura Cantonment.',
      'मथुरा छावनी में बृजसिद्धपीठ श्री काली माँ मंदिर।',
    ),
    history: PH(
      'This well-known Maa Kali temple is in Mathura Cantonment, near Tank Chauraha on the old bus stand road. The dark murti of Maa Kali is adorned with flowers, chunri and jewellery.\n\nThe nameplate calls it “Brajsiddhpeeth Shri Kali Maa Mandir”. Pilgrims and local devotees come here with devotion, and darshan and puja during Navratri are considered especially auspicious.',
      'माँ काली का यह प्रसिद्ध मंदिर मथुरा छावनी (कैंट) में, टैंक चौराहे के पास पुराने बस स्टैंड मार्ग पर स्थित है। मंदिर में माँ काली की श्याम मूर्ति का फूलों, चुनरी और आभूषणों से दिव्य शृंगार किया जाता है।\n\nमंदिर के नामपट पर इसे “बृजसिद्धपीठ श्री काली माँ मंदिर” कहा गया है। श्रद्धालु और स्थानीय भक्त श्रद्धापूर्वक दर्शन को आते हैं, और नवरात्रि पर देवी के दर्शन-पूजन का विशेष महत्त्व है।',
    ),
  },
};
