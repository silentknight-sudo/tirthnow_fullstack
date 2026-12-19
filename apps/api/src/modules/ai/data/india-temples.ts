/**
 * Offline guide data: well-known temples and tirthas across India, so the AI guide can
 * answer "tell me about …" and "how do I reach …" questions without an LLM or a network
 * call. General, widely published facts only (place, deity, significance, nearest airport
 * and railway station, season). No aarti or darshan times: those come from the database
 * (ADR-0015). The client's content team verifies this list (docs/CLIENT_SETUP_TODO.md).
 */
export interface IndiaTemple {
  name: string;
  /** Other names and spellings travellers use (lower case, Hindi words in Latin script too). */
  aliases: string[];
  place: string;
  state: string;
  deity: string;
  about: string;
  reach: { air: string; rail: string; road: string };
  bestTime: string;
  tips?: string;
  tags: string[];
}

export const INDIA_TEMPLES: IndiaTemple[] = [
  // ───────── Char Dham (Uttarakhand) ─────────
  {
    name: 'Kedarnath Temple',
    aliases: ['kedarnath', 'kedar', 'kedarnath dham', 'kedarnath jyotirlinga'],
    place: 'Kedarnath, Rudraprayag district',
    state: 'Uttarakhand',
    deity: 'Lord Shiva (Kedareshwar)',
    about:
      'Kedarnath is one of the twelve Jyotirlingas and one of the Char Dham of Uttarakhand, set at about 3,580 m in the Garhwal Himalaya beside the Mandakini river. The stone temple is traditionally linked to the Pandavas and to Adi Shankaracharya.',
    reach: {
      air: 'Jolly Grant Airport, Dehradun (about 240 km to Gaurikund).',
      rail: 'Rishikesh (Yog Nagari) or Haridwar railway station.',
      road: 'Road to Gaurikund via Rishikesh, Devprayag, Rudraprayag and Sonprayag, then a trek of about 16 to 18 km. Ponies, palkis and helicopter services from Phata or Guptkashi are also available.',
    },
    bestTime:
      'The temple opens around Akshaya Tritiya (April–May) and closes after Diwali (around Bhai Dooj); May–June and September–October are the usual months.',
    tips: 'Register for the Char Dham yatra online before you go, carry warm clothes and allow a day to acclimatise.',
    tags: ['jyotirlinga', 'char dham', 'shiva', 'himalaya', 'trek'],
  },
  {
    name: 'Badrinath Temple',
    aliases: ['badrinath', 'badri', 'badrinarayan', 'badrinath dham', 'badri vishal'],
    place: 'Badrinath, Chamoli district',
    state: 'Uttarakhand',
    deity: 'Lord Vishnu (Badrinarayan)',
    about:
      'Badrinath is one of the Char Dham and one of the 108 Divya Desams of Vishnu, on the banks of the Alaknanda river at about 3,300 m. The Tapt Kund hot spring is next to the temple, and Mana, the last village before the Tibet border, is nearby.',
    reach: {
      air: 'Jolly Grant Airport, Dehradun (about 315 km).',
      rail: 'Rishikesh or Haridwar railway station.',
      road: 'Motorable road all the way via Rishikesh, Devprayag, Rudraprayag, Karnaprayag, Chamoli and Joshimath.',
    },
    bestTime:
      'Open from about April–May to November; May–June and September–October are the usual months.',
    tags: ['char dham', 'vishnu', 'divya desam', 'himalaya'],
  },
  {
    name: 'Gangotri Temple',
    aliases: ['gangotri', 'gangotri dham', 'ganga temple gangotri'],
    place: 'Gangotri, Uttarkashi district',
    state: 'Uttarakhand',
    deity: 'Goddess Ganga',
    about:
      'Gangotri is one of the Char Dham, on the Bhagirathi river, where King Bhagirath is said to have brought the Ganga to earth. The glacier source, Gaumukh, is a trek of about 18 km beyond the town.',
    reach: {
      air: 'Jolly Grant Airport, Dehradun (about 250 km).',
      rail: 'Rishikesh or Dehradun railway station.',
      road: 'Road via Uttarkashi and Harsil to Gangotri.',
    },
    bestTime: 'Open from about Akshaya Tritiya to Diwali; May–June and September–October.',
    tags: ['char dham', 'ganga', 'himalaya'],
  },
  {
    name: 'Yamunotri Temple',
    aliases: ['yamunotri', 'yamunotri dham', 'yamuna temple'],
    place: 'Yamunotri, Uttarkashi district',
    state: 'Uttarakhand',
    deity: 'Goddess Yamuna',
    about:
      'Yamunotri is the first of the Char Dham, near the source of the Yamuna. Pilgrims cook rice and potatoes in the hot spring Surya Kund as prasad.',
    reach: {
      air: 'Jolly Grant Airport, Dehradun (about 200 km).',
      rail: 'Dehradun or Rishikesh railway station.',
      road: 'Road to Janki Chatti via Barkot, then a trek of about 6 km (ponies and palkis available).',
    },
    bestTime: 'Open from about Akshaya Tritiya to Diwali; May–June and September–October.',
    tags: ['char dham', 'yamuna', 'himalaya', 'trek'],
  },
  // ───────── Uttarakhand, other ─────────
  {
    name: 'Har Ki Pauri, Haridwar',
    aliases: ['haridwar', 'har ki pauri', 'har ki pairi', 'ganga aarti haridwar'],
    place: 'Haridwar',
    state: 'Uttarakhand',
    deity: 'Ganga (ghat)',
    about:
      'Har Ki Pauri is the most sacred ghat of Haridwar, where the Ganga leaves the hills. The evening Ganga aarti here draws large crowds, and Haridwar is one of the four Kumbh Mela cities. Mansa Devi and Chandi Devi temples are on the hills nearby, reachable by ropeway.',
    reach: {
      air: 'Jolly Grant Airport, Dehradun (about 35 km).',
      rail: 'Haridwar Junction, well connected to Delhi and the rest of India.',
      road: 'About 220 km from Delhi by NH 334.',
    },
    bestTime: 'October to April; avoid peak monsoon. Kanwar season (July–August) is very crowded.',
    tags: ['ganga', 'ghat', 'kumbh', 'aarti'],
  },
  {
    name: 'Rishikesh (Triveni Ghat and Parmarth Niketan)',
    aliases: ['rishikesh', 'triveni ghat', 'parmarth niketan', 'laxman jhula', 'ram jhula'],
    place: 'Rishikesh',
    state: 'Uttarakhand',
    deity: 'Ganga, Lord Rama and Lakshmana',
    about:
      'Rishikesh is a pilgrim town on the Ganga known for its ashrams, yoga and the evening Ganga aarti at Triveni Ghat and Parmarth Niketan. Lakshman Jhula and Ram Jhula footbridges cross the river, and Neelkanth Mahadev temple is about 30 km away.',
    reach: {
      air: 'Jolly Grant Airport, Dehradun (about 20 km).',
      rail: 'Yog Nagari Rishikesh station; Haridwar has more trains.',
      road: 'About 25 km from Haridwar, 240 km from Delhi.',
    },
    bestTime: 'September to April.',
    tags: ['ganga', 'yoga', 'ashram', 'aarti'],
  },
  // ───────── Jyotirlingas ─────────
  {
    name: 'Kashi Vishwanath Temple',
    aliases: [
      'kashi vishwanath',
      'vishwanath',
      'kashi',
      'varanasi',
      'banaras',
      'benares',
      'kashi vishwanath corridor',
    ],
    place: 'Varanasi',
    state: 'Uttar Pradesh',
    deity: 'Lord Shiva (Vishwanath)',
    about:
      'Kashi Vishwanath is one of the twelve Jyotirlingas, in Varanasi on the western bank of the Ganga. The Kashi Vishwanath Dham corridor links the temple to the ghats. Dashashwamedh Ghat is known for its evening Ganga aarti, and Kaal Bhairav, Annapurna and Sankat Mochan temples are nearby. Sarnath is about 10 km away.',
    reach: {
      air: 'Lal Bahadur Shastri Airport, Babatpur (about 25 km).',
      rail: 'Varanasi Junction (Cantt) or Banaras station; Pt. Deen Dayal Upadhyaya Junction (Mughalsarai) is about 17 km away.',
      road: 'Well connected by road to Prayagraj (about 120 km) and Lucknow (about 320 km).',
    },
    bestTime:
      'October to March. Mahashivratri and Dev Deepawali (Kartik Purnima) are special but very crowded.',
    tips: 'Mobile phones and bags are not allowed inside; use the lockers. Sugam darshan tickets can be booked online.',
    tags: ['jyotirlinga', 'shiva', 'ganga', 'ghat', 'aarti'],
  },
  {
    name: 'Somnath Temple',
    aliases: ['somnath', 'somnath jyotirlinga', 'prabhas patan'],
    place: 'Prabhas Patan, Gir Somnath district',
    state: 'Gujarat',
    deity: 'Lord Shiva (Somnath)',
    about:
      'Somnath is traditionally counted as the first of the twelve Jyotirlingas, on the Arabian Sea coast. The temple was destroyed and rebuilt many times; the present temple was rebuilt after Independence and completed in 1951. A sound and light show is held in the evenings.',
    reach: {
      air: 'Keshod Airport (about 50 km); Rajkot and Diu airports are the other options.',
      rail: 'Veraval station (about 6 km); Somnath has its own small station.',
      road: 'Good roads from Ahmedabad (about 400 km), Rajkot and Junagadh.',
    },
    bestTime: 'October to March.',
    tags: ['jyotirlinga', 'shiva', 'sea', 'gujarat'],
  },
  {
    name: 'Mallikarjuna Temple, Srisailam',
    aliases: ['mallikarjuna', 'srisailam', 'srisailam jyotirlinga', 'bhramaramba'],
    place: 'Srisailam, Nandyal district',
    state: 'Andhra Pradesh',
    deity: 'Lord Shiva (Mallikarjuna) and Goddess Bhramaramba',
    about:
      'Srisailam is both a Jyotirlinga and a Shakti Peetha, on the Nallamala hills above the Krishna river.',
    reach: {
      air: 'Hyderabad Rajiv Gandhi International Airport (about 200 km).',
      rail: 'Markapur Road (about 85 km) is the nearest station.',
      road: 'Buses from Hyderabad and Kurnool; the ghat road passes through a tiger reserve and is closed at night.',
    },
    bestTime: 'October to March; Mahashivratri is the main festival.',
    tags: ['jyotirlinga', 'shakti peetha', 'shiva'],
  },
  {
    name: 'Mahakaleshwar Temple',
    aliases: ['mahakal', 'mahakaleshwar', 'ujjain', 'mahakal lok', 'bhasma aarti'],
    place: 'Ujjain',
    state: 'Madhya Pradesh',
    deity: 'Lord Shiva (Mahakaleshwar)',
    about:
      'Mahakaleshwar is one of the twelve Jyotirlingas, on the banks of the Shipra river in Ujjain, and its linga faces south (Dakshinamukhi). It is famous for the early-morning Bhasma Aarti, which needs advance booking. The Mahakal Lok corridor surrounds the temple, and Ujjain is one of the four Kumbh (Simhastha) cities.',
    reach: {
      air: 'Devi Ahilyabai Holkar Airport, Indore (about 55 km).',
      rail: 'Ujjain Junction, well connected.',
      road: 'About 55 km from Indore.',
    },
    bestTime: 'October to March; Mahashivratri and Shravan are very crowded.',
    tips: 'Book Bhasma Aarti on the official temple website well in advance; there is a dress code for it.',
    tags: ['jyotirlinga', 'shiva', 'kumbh'],
  },
  {
    name: 'Omkareshwar Temple',
    aliases: ['omkareshwar', 'omkareshwar jyotirlinga', 'mamleshwar'],
    place: 'Omkareshwar, Khandwa district',
    state: 'Madhya Pradesh',
    deity: 'Lord Shiva (Omkareshwar)',
    about:
      'Omkareshwar is one of the twelve Jyotirlingas, on Mandhata island in the Narmada river, which is said to be shaped like Om. Mamleshwar temple is on the opposite bank, and the Ekatmata Dham statue of Adi Shankaracharya is on the island.',
    reach: {
      air: 'Indore airport (about 80 km).',
      rail: 'Omkareshwar Road (Mortakka) station, about 12 km.',
      road: 'Buses and taxis from Indore and Ujjain.',
    },
    bestTime: 'October to March.',
    tags: ['jyotirlinga', 'shiva', 'narmada'],
  },
  {
    name: 'Baidyanath Dham',
    aliases: ['baidyanath', 'vaidyanath', 'baba dham', 'deoghar'],
    place: 'Deoghar',
    state: 'Jharkhand',
    deity: 'Lord Shiva (Baidyanath)',
    about:
      'Baba Baidyanath Dham in Deoghar is one of the twelve Jyotirlingas and also counted as a Shakti Peetha. In the month of Shravan, kanwariyas walk about 105 km from Sultanganj carrying Ganga water to offer here.',
    reach: {
      air: 'Deoghar Airport (about 12 km).',
      rail: 'Jasidih Junction (about 7 km); Baidyanath Dham station is in town.',
      road: 'Road links to Patna, Ranchi and Kolkata.',
    },
    bestTime: 'October to March; Shravan (July–August) is the peak season.',
    tags: ['jyotirlinga', 'shiva', 'kanwar'],
  },
  {
    name: 'Bhimashankar Temple',
    aliases: ['bhimashankar', 'bhimashankar jyotirlinga'],
    place: 'Bhimashankar, Pune district',
    state: 'Maharashtra',
    deity: 'Lord Shiva (Bhimashankar)',
    about:
      'Bhimashankar is one of the twelve Jyotirlingas, in the Sahyadri hills at the source of the Bhima river, inside a wildlife sanctuary.',
    reach: {
      air: 'Pune airport (about 110 km).',
      rail: 'Pune Junction.',
      road: 'Buses and taxis from Pune via Manchar.',
    },
    bestTime:
      'Monsoon (July–October) is green and misty; winter is pleasant. Mahashivratri is crowded.',
    tags: ['jyotirlinga', 'shiva', 'sahyadri'],
  },
  {
    name: 'Ramanathaswamy Temple, Rameswaram',
    aliases: ['rameswaram', 'rameshwaram', 'ramanathaswamy', 'ramnath', 'dhanushkodi'],
    place: 'Rameswaram, Ramanathapuram district',
    state: 'Tamil Nadu',
    deity: 'Lord Shiva (Ramanathaswamy)',
    about:
      'Rameswaram is one of the twelve Jyotirlingas and one of the Char Dham of India. Lord Rama is said to have worshipped Shiva here before crossing to Lanka. The temple is known for its very long pillared corridors and its 22 holy wells (theerthams) where pilgrims bathe. Dhanushkodi is at the tip of the island.',
    reach: {
      air: 'Madurai airport (about 175 km).',
      rail: 'Rameswaram station, reached over the Pamban bridge.',
      road: 'About 170 km from Madurai via the Pamban road bridge.',
    },
    bestTime: 'October to April.',
    tags: ['jyotirlinga', 'char dham', 'shiva', 'rama', 'sea'],
  },
  {
    name: 'Nageshwar Temple',
    aliases: ['nageshwar', 'nageshwar jyotirlinga', 'nagnath'],
    place: 'Near Dwarka, Devbhumi Dwarka district',
    state: 'Gujarat',
    deity: 'Lord Shiva (Nageshwar)',
    about:
      'Nageshwar, about 17 km from Dwarka, is one of the twelve Jyotirlingas and has a large seated Shiva statue. Most pilgrims visit it together with Dwarkadhish temple and Bet Dwarka.',
    reach: {
      air: 'Jamnagar airport (about 130 km to Dwarka).',
      rail: 'Dwarka station.',
      road: 'Taxis and autos from Dwarka.',
    },
    bestTime: 'October to March.',
    tags: ['jyotirlinga', 'shiva', 'gujarat'],
  },
  {
    name: 'Trimbakeshwar Temple',
    aliases: ['trimbakeshwar', 'trimbak', 'tryambakeshwar'],
    place: 'Trimbak, Nashik district',
    state: 'Maharashtra',
    deity: 'Lord Shiva (Trimbakeshwar)',
    about:
      'Trimbakeshwar is one of the twelve Jyotirlingas, near the source of the Godavari on the Brahmagiri hill. Its linga has three faces representing Brahma, Vishnu and Shiva. Nashik–Trimbak hosts the Kumbh Mela, and rituals such as Narayan Nagbali are performed here.',
    reach: {
      air: 'Nashik (Ozar) airport (about 50 km); Mumbai airport (about 180 km).',
      rail: 'Nashik Road station (about 40 km).',
      road: 'Buses from Nashik.',
    },
    bestTime: 'October to March; monsoon is green.',
    tags: ['jyotirlinga', 'shiva', 'godavari', 'kumbh'],
  },
  {
    name: 'Grishneshwar Temple',
    aliases: ['grishneshwar', 'ghrishneshwar', 'ghushmeshwar', 'ellora jyotirlinga'],
    place: 'Verul, near Ellora, Chhatrapati Sambhajinagar district',
    state: 'Maharashtra',
    deity: 'Lord Shiva (Grishneshwar)',
    about:
      'Grishneshwar is counted as the last of the twelve Jyotirlingas, about 1 km from the Ellora caves. The red-stone temple was rebuilt by Ahilyabai Holkar in the 18th century.',
    reach: {
      air: 'Chhatrapati Sambhajinagar (Aurangabad) airport (about 35 km).',
      rail: 'Chhatrapati Sambhajinagar station.',
      road: 'Buses and taxis from the city.',
    },
    bestTime: 'October to March.',
    tips: 'Men usually remove shirts to enter the sanctum.',
    tags: ['jyotirlinga', 'shiva', 'ellora'],
  },
  // ───────── Vaishnav tirthas ─────────
  {
    name: 'Shri Ram Janmabhoomi Temple, Ayodhya',
    aliases: ['ayodhya', 'ram mandir', 'ram janmabhoomi', 'ram lalla', 'hanuman garhi', 'saryu'],
    place: 'Ayodhya',
    state: 'Uttar Pradesh',
    deity: 'Lord Rama (Ram Lalla)',
    about:
      'Ayodhya is the birthplace of Lord Rama and one of the seven Moksha Puris. The new Shri Ram Janmabhoomi Mandir was consecrated in January 2024. Hanuman Garhi, Kanak Bhawan and the ghats of the Saryu river are close by.',
    reach: {
      air: 'Maharishi Valmiki International Airport, Ayodhya.',
      rail: 'Ayodhya Dham Junction; Ayodhya Cantt is the other station.',
      road: 'About 135 km from Lucknow and 165 km from Prayagraj.',
    },
    bestTime: 'October to March. Ram Navami and Deepotsav (Diwali) are very crowded.',
    tips: 'Phones and bags are not allowed inside the Ram Mandir; use the free lockers.',
    tags: ['rama', 'moksha puri', 'uttar pradesh'],
  },
  {
    name: 'Triveni Sangam, Prayagraj',
    aliases: ['prayagraj', 'allahabad', 'sangam', 'triveni sangam', 'kumbh mela', 'bade hanuman'],
    place: 'Prayagraj',
    state: 'Uttar Pradesh',
    deity: 'Confluence of Ganga, Yamuna and Saraswati',
    about:
      'Triveni Sangam is the meeting point of the Ganga, Yamuna and the unseen Saraswati, and the site of the Kumbh and Magh Melas. Boats take pilgrims to the confluence for a holy dip. The reclining Bade Hanuman temple and Akshayavat are nearby.',
    reach: {
      air: 'Prayagraj (Bamrauli) airport.',
      rail: 'Prayagraj Junction.',
      road: 'Well connected to Varanasi (about 120 km) and Lucknow (about 200 km).',
    },
    bestTime: 'October to March; Magh Mela is held in January–February.',
    tags: ['ganga', 'yamuna', 'kumbh', 'sangam'],
  },
  {
    name: 'Jagannath Temple, Puri',
    aliases: ['jagannath', 'puri', 'jagannath puri', 'rath yatra', 'shri mandir'],
    place: 'Puri',
    state: 'Odisha',
    deity: 'Lord Jagannath with Balabhadra and Subhadra',
    about:
      'Jagannath Temple in Puri is one of the Char Dham of India. It is known for the Rath Yatra, when the deities are pulled through the town on huge wooden chariots, and for the Mahaprasad cooked in the temple kitchen and sold at Ananda Bazar. Konark Sun Temple is about 35 km away.',
    reach: {
      air: 'Biju Patnaik Airport, Bhubaneswar (about 60 km).',
      rail: 'Puri station.',
      road: 'About 60 km from Bhubaneswar.',
    },
    bestTime: 'October to March; Rath Yatra is in June or July.',
    tips: 'Only Hindus are allowed inside the temple. Phones, leather items and cameras are not allowed.',
    tags: ['char dham', 'vishnu', 'krishna', 'odisha', 'rath yatra'],
  },
  {
    name: 'Dwarkadhish Temple',
    aliases: ['dwarka', 'dwarkadhish', 'jagat mandir', 'bet dwarka'],
    place: 'Dwarka, Devbhumi Dwarka district',
    state: 'Gujarat',
    deity: 'Lord Krishna (Dwarkadhish)',
    about:
      "Dwarkadhish Temple is one of the Char Dham and one of the seven Moksha Puris, at the mouth of the Gomti river where it meets the Arabian Sea. Dwarka is believed to be Krishna's kingdom. Bet Dwarka island is reached by the Sudarshan Setu bridge, and Nageshwar Jyotirlinga is nearby.",
    reach: {
      air: 'Jamnagar airport (about 130 km).',
      rail: 'Dwarka station.',
      road: 'Good roads from Jamnagar and Ahmedabad (about 440 km).',
    },
    bestTime: 'October to March; Janmashtami is the main festival.',
    tags: ['char dham', 'krishna', 'moksha puri', 'gujarat'],
  },
  {
    name: 'Shrinathji Temple, Nathdwara',
    aliases: ['nathdwara', 'shrinathji', 'shreenathji', 'nathdwara temple'],
    place: 'Nathdwara, Rajsamand district',
    state: 'Rajasthan',
    deity: 'Lord Krishna as Shrinathji',
    about:
      'Shrinathji Haveli in Nathdwara is the main shrine of the Pushtimarg (Vallabh) sampradaya. The deity is a form of Krishna lifting Govardhan hill and was brought here from Govardhan in Braj in the 17th century. Darshans happen in short jhankis through the day.',
    reach: {
      air: 'Maharana Pratap Airport, Udaipur (about 55 km).',
      rail: 'Mavli Junction or Udaipur City station.',
      road: 'About 48 km from Udaipur on NH 48.',
    },
    bestTime: 'October to March; Annakut after Diwali is the big festival.',
    tags: ['krishna', 'pushtimarg', 'rajasthan', 'govardhan'],
  },
  {
    name: 'Venkateswara Temple, Tirumala',
    aliases: ['tirupati', 'tirumala', 'balaji', 'venkateswara', 'srivari', 'tirupati balaji'],
    place: 'Tirumala, Tirupati district',
    state: 'Andhra Pradesh',
    deity: 'Lord Venkateswara (Balaji, a form of Vishnu)',
    about:
      'Sri Venkateswara Temple on the Tirumala hills is one of the most visited temples in the world and is run by the Tirumala Tirupati Devasthanams (TTD). Pilgrims often offer their hair, and the Tirupati laddu is the famous prasad. Many walk up the hill on the Alipiri or Srivari Mettu footpaths.',
    reach: {
      air: 'Tirupati airport, Renigunta (about 40 km to Tirumala).',
      rail: 'Tirupati station; Renigunta Junction is also close.',
      road: 'Free and paid buses from Tirupati up the ghat road; about 150 km from Chennai.',
    },
    bestTime: 'September to February. Weekends and festivals have very long queues.',
    tips: 'Book darshan slots (special entry or Sarva Darshan tokens) on the TTD website. Traditional dress is required.',
    tags: ['vishnu', 'balaji', 'andhra pradesh'],
  },
  {
    name: 'Sri Ranganathaswamy Temple, Srirangam',
    aliases: ['srirangam', 'ranganathaswamy', 'ranganatha', 'trichy temple'],
    place: 'Srirangam, Tiruchirappalli',
    state: 'Tamil Nadu',
    deity: 'Lord Vishnu (Ranganatha, reclining)',
    about:
      'Srirangam is the first of the 108 Divya Desams and one of the largest functioning temple complexes in the world, on an island between the Kaveri and Kollidam rivers. Its main gopuram is among the tallest in Asia. Vaikunta Ekadashi is the main festival.',
    reach: {
      air: 'Tiruchirappalli airport (about 15 km).',
      rail: 'Srirangam station; Tiruchirappalli Junction is nearby.',
      road: 'Well connected by road.',
    },
    bestTime: 'October to March.',
    tags: ['vishnu', 'divya desam', 'tamil nadu'],
  },
  {
    name: 'Guruvayur Sri Krishna Temple',
    aliases: ['guruvayur', 'guruvayurappan', 'guruvayoor'],
    place: 'Guruvayur, Thrissur district',
    state: 'Kerala',
    deity: 'Lord Krishna (Guruvayurappan)',
    about:
      'Guruvayur is one of the most important Krishna temples in Kerala, where the deity is worshipped as the child Krishna. It is a popular place for weddings and the first rice feeding of babies, and the temple keeps elephants at Punnathur Kotta.',
    reach: {
      air: 'Cochin International Airport (about 80 km).',
      rail: 'Guruvayur station; Thrissur station is about 25 km away.',
      road: 'About 25 km from Thrissur.',
    },
    bestTime: 'October to March.',
    tips: 'Men wear a mundu without a shirt; women wear a saree or traditional dress. Only Hindus are allowed inside.',
    tags: ['krishna', 'kerala'],
  },
  {
    name: 'Sri Padmanabhaswamy Temple',
    aliases: ['padmanabhaswamy', 'padmanabha', 'thiruvananthapuram temple', 'trivandrum temple'],
    place: 'Thiruvananthapuram',
    state: 'Kerala',
    deity: 'Lord Vishnu (Padmanabha, reclining on Anantha)',
    about:
      'Sri Padmanabhaswamy Temple is one of the 108 Divya Desams, where Vishnu reclines on the serpent Anantha. The deity is seen through three doors. The temple is known for its strict traditional dress code.',
    reach: {
      air: 'Thiruvananthapuram International Airport (about 6 km).',
      rail: 'Thiruvananthapuram Central (about 1 km).',
      road: 'In the city centre (East Fort).',
    },
    bestTime: 'October to March.',
    tips: 'Men wear a mundu without a shirt; women wear a saree or long skirt. Only Hindus are allowed inside.',
    tags: ['vishnu', 'divya desam', 'kerala'],
  },
  {
    name: 'Sabarimala Sree Dharma Sastha Temple',
    aliases: ['sabarimala', 'ayyappa', 'ayyappan', 'sabarimala temple', 'makaravilakku'],
    place: 'Sabarimala, Pathanamthitta district',
    state: 'Kerala',
    deity: 'Lord Ayyappa',
    about:
      'Sabarimala is a hill temple of Lord Ayyappa in the Western Ghats. Devotees keep a 41-day vrata and climb from Pamba carrying the irumudi kettu. The temple opens only in certain seasons, mainly Mandala–Makaravilakku (November to January) and the first days of each Malayalam month.',
    reach: {
      air: 'Cochin International Airport (about 160 km) or Thiruvananthapuram (about 170 km).',
      rail: 'Chengannur or Kottayam station.',
      road: 'KSRTC buses to Pamba, then a walk of about 5 km uphill.',
    },
    bestTime: 'Mandala–Makaravilakku season, November to mid-January.',
    tips: 'Book darshan through the Sabarimala virtual queue before travelling.',
    tags: ['ayyappa', 'kerala', 'trek'],
  },
  {
    name: 'Meenakshi Amman Temple',
    aliases: ['meenakshi', 'madurai', 'meenakshi temple', 'meenakshi sundareswarar'],
    place: 'Madurai',
    state: 'Tamil Nadu',
    deity: 'Goddess Meenakshi (Parvati) and Lord Sundareswarar (Shiva)',
    about:
      'Meenakshi Amman Temple is the heart of Madurai, with 14 tall gopurams covered in colourful sculptures, the Hall of a Thousand Pillars and the Golden Lotus tank. The Chithirai festival celebrates the wedding of Meenakshi and Sundareswarar.',
    reach: {
      air: 'Madurai airport (about 12 km).',
      rail: 'Madurai Junction (about 1.5 km).',
      road: 'Well connected by road.',
    },
    bestTime: 'October to March; Chithirai festival is in April–May.',
    tags: ['shakti', 'shiva', 'tamil nadu'],
  },
  {
    name: 'Brihadeeswarar Temple, Thanjavur',
    aliases: ['brihadeeswarar', 'big temple', 'thanjavur', 'tanjore', 'peruvudaiyar'],
    place: 'Thanjavur',
    state: 'Tamil Nadu',
    deity: 'Lord Shiva (Brihadeeswarar)',
    about:
      'Brihadeeswarar Temple was built by the Chola king Rajaraja I and completed around 1010 CE. It is a UNESCO World Heritage Site, known for its tall granite vimana and a large Nandi carved from a single stone.',
    reach: {
      air: 'Tiruchirappalli airport (about 60 km).',
      rail: 'Thanjavur Junction.',
      road: 'About 55 km from Tiruchirappalli.',
    },
    bestTime: 'October to March.',
    tags: ['shiva', 'chola', 'unesco', 'tamil nadu'],
  },
  {
    name: 'Shri Siddhivinayak Temple, Mumbai',
    aliases: ['siddhivinayak', 'siddhi vinayak', 'prabhadevi ganpati'],
    place: 'Prabhadevi, Mumbai',
    state: 'Maharashtra',
    deity: 'Lord Ganesha (Siddhivinayak)',
    about:
      'Siddhivinayak in Prabhadevi is one of the most visited Ganesha temples in India. Tuesdays and Ganesh Chaturthi are especially crowded.',
    reach: {
      air: 'Mumbai airport (about 12 km).',
      rail: 'Dadar station (about 2 km).',
      road: 'Taxis from anywhere in Mumbai.',
    },
    bestTime: 'Any time of year; weekday mornings are less crowded.',
    tags: ['ganesha', 'mumbai', 'maharashtra'],
  },
  {
    name: 'Shirdi Sai Baba Samadhi Mandir',
    aliases: ['shirdi', 'sai baba', 'shirdi sai', 'sai mandir'],
    place: 'Shirdi, Ahmednagar district',
    state: 'Maharashtra',
    deity: 'Sai Baba of Shirdi',
    about:
      'The Samadhi Mandir in Shirdi holds the tomb of Sai Baba and is run by the Shri Saibaba Sansthan Trust. Dwarkamai, Chavadi and Gurusthan are nearby. Shani Shingnapur is about 70 km away.',
    reach: {
      air: 'Shirdi airport (about 15 km).',
      rail: 'Sainagar Shirdi station.',
      road: 'About 240 km from Mumbai and 185 km from Pune.',
    },
    bestTime: 'October to March; Thursdays and Guru Purnima are crowded.',
    tips: 'Book darshan passes on the Sansthan website.',
    tags: ['sai baba', 'maharashtra'],
  },
  {
    name: 'Vitthal Rukmini Temple, Pandharpur',
    aliases: ['pandharpur', 'vitthal', 'vithoba', 'pandurang', 'wari'],
    place: 'Pandharpur, Solapur district',
    state: 'Maharashtra',
    deity: 'Lord Vitthal (Vithoba, a form of Krishna) and Rukmini',
    about:
      'Pandharpur on the Chandrabhaga (Bhima) river is the centre of the Warkari tradition. On Ashadhi Ekadashi lakhs of warkaris walk here in the Wari carrying the palkhis of Sant Dnyaneshwar and Sant Tukaram.',
    reach: {
      air: 'Pune airport (about 210 km); Solapur airport is nearer.',
      rail: 'Pandharpur station; Kurduwadi Junction is about 50 km away.',
      road: 'About 70 km from Solapur.',
    },
    bestTime: 'October to March; Ashadhi and Kartiki Ekadashi are the main festivals.',
    tags: ['krishna', 'vitthal', 'warkari', 'maharashtra'],
  },
  // ───────── Shakti peethas and Devi temples ─────────
  {
    name: 'Vaishno Devi Temple',
    aliases: ['vaishno devi', 'mata vaishno devi', 'katra', 'trikuta', 'bhawan'],
    place: 'Trikuta hills, near Katra',
    state: 'Jammu and Kashmir',
    deity: 'Mata Vaishno Devi',
    about:
      'Mata Vaishno Devi shrine is a cave temple in the Trikuta hills, where the goddess is worshipped as three natural rock forms (pindis) of Mahakali, Mahalakshmi and Mahasaraswati. Most pilgrims visit Bhairon Nath temple after the darshan.',
    reach: {
      air: 'Jammu airport (about 50 km to Katra).',
      rail: 'Shri Mata Vaishno Devi Katra station.',
      road: 'Road to Katra, then a track of about 13 km to Bhawan. Ponies, palkis, battery cars and helicopter (Katra–Sanjichhat) are available.',
    },
    bestTime: 'March to October; Navratri is very crowded and winter can bring snow.',
    tips: 'Register yatra slips (RFID card) on the shrine board website or at Katra before you start.',
    tags: ['devi', 'shakti', 'trek', 'jammu'],
  },
  {
    name: 'Kamakhya Temple',
    aliases: ['kamakhya', 'kamakhya devi', 'nilachal', 'ambubachi'],
    place: 'Nilachal hill, Guwahati',
    state: 'Assam',
    deity: 'Goddess Kamakhya',
    about:
      'Kamakhya on Nilachal hill is one of the most important Shakti Peethas and a major centre of Tantric worship. The Ambubachi Mela is held every June.',
    reach: {
      air: 'Lokpriya Gopinath Bordoloi Airport, Guwahati (about 20 km).',
      rail: 'Guwahati station (about 8 km).',
      road: 'Taxis and buses up the hill from Guwahati.',
    },
    bestTime: 'October to April; Ambubachi Mela in June.',
    tags: ['shakti peetha', 'devi', 'assam'],
  },
  {
    name: 'Kalighat Kali Temple',
    aliases: ['kalighat', 'kali temple kolkata', 'kalighat kali'],
    place: 'Kalighat, Kolkata',
    state: 'West Bengal',
    deity: 'Goddess Kali',
    about:
      'Kalighat is one of the Shakti Peethas and one of the best-known Kali temples of Bengal. Dakshineswar Kali Temple, linked with Sri Ramakrishna, is about 20 km north on the Hooghly.',
    reach: {
      air: 'Kolkata airport (about 20 km).',
      rail: 'Howrah or Sealdah station; Kalighat metro station is nearby.',
      road: 'In south Kolkata.',
    },
    bestTime: 'October to March; Kali Puja (Diwali night) is the main festival.',
    tags: ['shakti peetha', 'kali', 'kolkata'],
  },
  {
    name: 'Mahalakshmi Temple, Kolhapur',
    aliases: ['kolhapur', 'ambabai', 'mahalakshmi kolhapur'],
    place: 'Kolhapur',
    state: 'Maharashtra',
    deity: 'Goddess Mahalakshmi (Ambabai)',
    about:
      'The Mahalakshmi (Ambabai) temple in Kolhapur is one of the Shakti Peethas. During Kiranotsav in some months the setting sun falls on the deity.',
    reach: {
      air: 'Kolhapur airport (about 10 km).',
      rail: 'Chhatrapati Shahu Maharaj Terminus, Kolhapur.',
      road: 'About 230 km from Pune.',
    },
    bestTime: 'October to March; Navratri is the main festival.',
    tags: ['shakti peetha', 'lakshmi', 'maharashtra'],
  },
  {
    name: 'Ambaji Temple',
    aliases: ['ambaji', 'amba ji', 'arasuri ambaji', 'gabbar'],
    place: 'Ambaji, Banaskantha district',
    state: 'Gujarat',
    deity: 'Goddess Amba',
    about:
      'Ambaji is one of the Shakti Peethas; there is no idol, and a sacred Shri Visa Yantra is worshipped instead. Gabbar hill nearby has a ropeway.',
    reach: {
      air: 'Ahmedabad airport (about 180 km).',
      rail: 'Abu Road station (about 20 km).',
      road: 'About 45 km from Mount Abu.',
    },
    bestTime: 'October to March; Bhadarvi Poonam and Navratri are crowded.',
    tags: ['shakti peetha', 'devi', 'gujarat'],
  },
  {
    name: 'Jwalamukhi Temple',
    aliases: ['jwalamukhi', 'jwala ji', 'jwala devi'],
    place: 'Jawalamukhi, Kangra district',
    state: 'Himachal Pradesh',
    deity: 'Goddess Jwala (eternal flames)',
    about:
      'Jwalamukhi is a Shakti Peetha where natural flames burning from the rock are worshipped as the goddess. Chintpurni, Chamunda and Brajeshwari (Kangra) Devi temples are in the same region.',
    reach: {
      air: 'Gaggal airport, Kangra (about 50 km).',
      rail: 'Jwalamukhi Road on the Kangra Valley narrow-gauge line; Pathankot is the main station.',
      road: 'About 35 km from Kangra.',
    },
    bestTime: 'March to June and September to November; Navratri is crowded.',
    tags: ['shakti peetha', 'devi', 'himachal'],
  },
  {
    name: 'Naina Devi Temple',
    aliases: ['naina devi', 'naina devi bilaspur'],
    place: 'Bilaspur district',
    state: 'Himachal Pradesh',
    deity: 'Goddess Naina Devi',
    about:
      'Shri Naina Devi temple stands on a hilltop above the Gobind Sagar lake and is counted among the Shakti Peethas. A ropeway goes up from the base.',
    reach: {
      air: 'Chandigarh airport (about 110 km).',
      rail: 'Anandpur Sahib station (about 20 km).',
      road: 'Road from Anandpur Sahib or Bilaspur.',
    },
    bestTime: 'March to June and September to November; Navratri is crowded.',
    tags: ['shakti peetha', 'devi', 'himachal'],
  },
  {
    name: 'Chamundeshwari Temple, Mysuru',
    aliases: ['chamundi', 'chamundeshwari', 'chamundi hills', 'mysore temple'],
    place: 'Chamundi Hills, Mysuru',
    state: 'Karnataka',
    deity: 'Goddess Chamundeshwari',
    about:
      'Chamundeshwari temple sits on Chamundi Hills above Mysuru and is the family deity of the Mysuru royal family. A large Nandi is carved on the steps up the hill, and the city celebrates Mysuru Dasara.',
    reach: {
      air: 'Mysuru airport or Bengaluru airport (about 170 km).',
      rail: 'Mysuru Junction.',
      road: 'About 13 km from Mysuru city; about 1,000 steps for those who walk.',
    },
    bestTime: 'October to March; Dasara (September–October) is the main festival.',
    tags: ['shakti', 'devi', 'karnataka'],
  },
  // ───────── North India, other ─────────
  {
    name: 'Golden Temple (Sri Harmandir Sahib)',
    aliases: ['golden temple', 'harmandir sahib', 'darbar sahib', 'amritsar'],
    place: 'Amritsar',
    state: 'Punjab',
    deity: 'Sri Guru Granth Sahib (Sikh gurdwara)',
    about:
      'Sri Harmandir Sahib is the holiest gurdwara of Sikhism, standing in the Amrit Sarovar. The langar serves free meals to tens of thousands of visitors every day. Everyone is welcome; cover your head and remove your shoes. Jallianwala Bagh is next to it.',
    reach: {
      air: 'Sri Guru Ram Dass Jee International Airport, Amritsar (about 13 km).',
      rail: 'Amritsar Junction (about 2 km).',
      road: 'About 450 km from Delhi.',
    },
    bestTime: 'October to March.',
    tags: ['sikh', 'gurdwara', 'punjab'],
  },
  {
    name: 'Akshardham Temple, Delhi',
    aliases: ['akshardham', 'swaminarayan akshardham', 'akshardham delhi'],
    place: 'Delhi',
    state: 'Delhi',
    deity: 'Bhagwan Swaminarayan',
    about:
      'Swaminarayan Akshardham in Delhi is a large modern stone temple complex of the BAPS Swaminarayan Sanstha, opened in 2005, with exhibitions, gardens and a water show in the evening.',
    reach: {
      air: 'Indira Gandhi International Airport (about 25 km).',
      rail: 'Akshardham metro station on the Blue Line; Hazrat Nizamuddin railway station is nearby.',
      road: 'On NH 24 near the Yamuna.',
    },
    bestTime: 'October to March. Closed on Mondays.',
    tips: 'Phones and bags are not allowed inside; use the cloakroom.',
    tags: ['swaminarayan', 'delhi'],
  },
  {
    name: 'Khatu Shyam Ji Temple',
    aliases: ['khatu shyam', 'khatu shyam ji', 'shyam baba', 'barbarik'],
    place: 'Khatu, Sikar district',
    state: 'Rajasthan',
    deity: 'Khatu Shyam (Barbarik, worshipped as a form of Krishna)',
    about:
      'Khatu Shyam Ji temple is one of the most visited temples of Rajasthan. Barbarik, grandson of Bhima, is worshipped here as Shyam, the "support of the defeated" (Haare ka Sahara). The Phalgun Lakkhi Mela is the biggest festival.',
    reach: {
      air: 'Jaipur airport (about 95 km).',
      rail: 'Ringas Junction (about 17 km).',
      road: 'About 80 km from Jaipur.',
    },
    bestTime: 'October to March; Ekadashi and the Phalgun mela are very crowded.',
    tags: ['krishna', 'shyam', 'rajasthan'],
  },
  {
    name: 'Salasar Balaji Temple',
    aliases: ['salasar', 'salasar balaji', 'salasar dham'],
    place: 'Salasar, Churu district',
    state: 'Rajasthan',
    deity: 'Lord Hanuman (Balaji)',
    about:
      'Salasar Balaji is a famous Hanuman temple of Rajasthan, where Hanuman is shown with a beard and moustache. Chaitra and Ashwin Purnima melas draw large crowds.',
    reach: {
      air: 'Jaipur airport (about 170 km).',
      rail: 'Sujangarh (about 25 km) or Ratangarh station.',
      road: 'Road from Jaipur, Sikar or Sujangarh; often combined with Khatu Shyam.',
    },
    bestTime: 'October to March.',
    tags: ['hanuman', 'rajasthan'],
  },
  {
    name: 'Mehandipur Balaji Temple',
    aliases: ['mehandipur', 'mehandipur balaji'],
    place: 'Mehandipur, Dausa district',
    state: 'Rajasthan',
    deity: 'Lord Hanuman (Balaji), Pretraj Sarkar and Bhairav',
    about:
      'Mehandipur Balaji is a Hanuman temple known for rituals of relief from negative forces. Many visitors follow customs such as not carrying prasad home.',
    reach: {
      air: 'Jaipur airport (about 100 km).',
      rail: 'Bandikui Junction (about 35 km).',
      road: 'On the Jaipur–Agra highway near Dausa.',
    },
    bestTime: 'October to March.',
    tags: ['hanuman', 'rajasthan'],
  },
  {
    name: 'Brahma Temple, Pushkar',
    aliases: ['pushkar', 'brahma temple', 'pushkar lake', 'jagatpita brahma'],
    place: 'Pushkar, Ajmer district',
    state: 'Rajasthan',
    deity: 'Lord Brahma',
    about:
      'Pushkar is a holy town around the Pushkar lake with its 52 ghats. The Jagatpita Brahma temple is one of the very few temples of Brahma in India. The Pushkar camel fair is held in Kartik (October–November); Savitri Mata temple is on a hill nearby.',
    reach: {
      air: 'Kishangarh airport (about 40 km) or Jaipur (about 145 km).',
      rail: 'Ajmer Junction (about 15 km).',
      road: 'About 15 km from Ajmer.',
    },
    bestTime: 'October to March; Kartik Purnima is the main festival.',
    tags: ['brahma', 'lake', 'rajasthan'],
  },
  {
    name: 'Kalkaji and Jhandewalan Temples, Delhi',
    aliases: ['kalkaji', 'jhandewalan', 'chhatarpur', 'delhi devi temple'],
    place: 'Delhi',
    state: 'Delhi',
    deity: 'Goddess Kali (Kalkaji) and Mata Jhandewali',
    about:
      'Kalkaji, Jhandewalan and Chhatarpur are the best-known Devi temples of Delhi and are very busy during Navratri.',
    reach: {
      air: 'Indira Gandhi International Airport.',
      rail: 'Kalkaji Mandir metro (Violet and Magenta lines); Jhandewalan metro (Blue Line); Chhatarpur metro (Yellow Line).',
      road: 'Within Delhi.',
    },
    bestTime: 'Any time; Navratri is very crowded.',
    tags: ['devi', 'delhi'],
  },
  {
    name: 'Ujjain Harsiddhi and Kaal Bhairav',
    aliases: ['harsiddhi', 'kaal bhairav ujjain', 'kal bhairav'],
    place: 'Ujjain',
    state: 'Madhya Pradesh',
    deity: 'Goddess Harsiddhi and Kaal Bhairav',
    about:
      'Harsiddhi Mata temple near Mahakaleshwar is counted among the Shakti Peethas and is known for its tall lamp pillars lit in the evening. Kaal Bhairav temple is known for offering liquor to the deity.',
    reach: {
      air: 'Indore airport (about 55 km).',
      rail: 'Ujjain Junction.',
      road: 'Short auto ride from Mahakaleshwar.',
    },
    bestTime: 'October to March.',
    tags: ['shakti peetha', 'bhairav', 'ujjain'],
  },
  // ───────── East and North-east ─────────
  {
    name: 'Konark Sun Temple',
    aliases: ['konark', 'sun temple', 'surya mandir konark'],
    place: 'Konark, Puri district',
    state: 'Odisha',
    deity: 'Surya (Sun god)',
    about:
      'Konark Sun Temple was built in the 13th century by King Narasimhadeva I in the shape of a giant chariot with 24 carved wheels. It is a UNESCO World Heritage Site; worship no longer takes place inside.',
    reach: {
      air: 'Bhubaneswar airport (about 65 km).',
      rail: 'Puri station (about 35 km).',
      road: 'Marine Drive road from Puri.',
    },
    bestTime: 'October to March; Konark Dance Festival in December.',
    tags: ['surya', 'unesco', 'odisha'],
  },
  {
    name: 'Lingaraj Temple, Bhubaneswar',
    aliases: ['lingaraj', 'bhubaneswar temple', 'ekamra'],
    place: 'Bhubaneswar',
    state: 'Odisha',
    deity: 'Lord Shiva as Harihara (Lingaraj)',
    about:
      'Lingaraj is the largest temple of Bhubaneswar, the "temple city", built in the Kalinga style in the 11th century. Bindu Sagar tank is next to it.',
    reach: {
      air: 'Bhubaneswar airport (about 4 km).',
      rail: 'Bhubaneswar station.',
      road: 'In the old town.',
    },
    bestTime: 'October to March; Mahashivratri.',
    tips: 'Only Hindus may enter; others can see it from a viewing platform.',
    tags: ['shiva', 'odisha'],
  },
  {
    name: 'Bodh Gaya and Vishnupad Temple, Gaya',
    aliases: ['gaya', 'vishnupad', 'pind daan', 'bodh gaya', 'mahabodhi', 'gaya ji'],
    place: 'Gaya',
    state: 'Bihar',
    deity: 'Lord Vishnu (footprint) at Vishnupad; the Buddha at Mahabodhi',
    about:
      "Vishnupad temple in Gaya, on the Phalgu river, holds a footprint of Vishnu and is the main place in India for pind daan for one's ancestors, especially during Pitru Paksha. Mahabodhi Temple in Bodh Gaya, about 15 km away, marks where the Buddha attained enlightenment and is a UNESCO site.",
    reach: {
      air: 'Gaya airport (about 12 km).',
      rail: 'Gaya Junction.',
      road: 'About 100 km from Patna.',
    },
    bestTime: 'October to March; Pitru Paksha (September–October) for pind daan.',
    tags: ['vishnu', 'pind daan', 'buddhist', 'bihar'],
  },
  // ───────── Karnataka and Andhra / Telangana ─────────
  {
    name: 'Udupi Sri Krishna Matha',
    aliases: ['udupi', 'udupi krishna', 'kanakana kindi'],
    place: 'Udupi',
    state: 'Karnataka',
    deity: 'Lord Krishna',
    about:
      'Udupi Sri Krishna Matha was founded by Madhvacharya in the 13th century. Darshan is through a small window called Kanakana Kindi, linked to the saint Kanakadasa. The temple is run in turn by the eight Ashta Mathas.',
    reach: {
      air: 'Mangaluru airport (about 60 km).',
      rail: 'Udupi station.',
      road: 'About 60 km from Mangaluru.',
    },
    bestTime: 'October to March.',
    tags: ['krishna', 'madhva', 'karnataka'],
  },
  {
    name: 'Kukke Subramanya Temple',
    aliases: ['kukke', 'subramanya', 'kukke subramanya', 'sarpa dosha'],
    place: 'Subramanya, Dakshina Kannada district',
    state: 'Karnataka',
    deity: 'Lord Subramanya (Kartikeya) as the lord of serpents',
    about:
      'Kukke Subramanya is known for rituals such as Sarpa Samskara for relief from sarpa dosha. It is set in the forested Western Ghats on the Kumaradhara river.',
    reach: {
      air: 'Mangaluru airport (about 115 km).',
      rail: 'Subrahmanya Road station (about 10 km).',
      road: 'Buses from Mangaluru and Bengaluru.',
    },
    bestTime: 'October to March.',
    tags: ['murugan', 'kartikeya', 'karnataka'],
  },
  {
    name: 'Sri Lakshmi Narasimha Temple, Yadagirigutta',
    aliases: ['yadagirigutta', 'yadadri', 'narasimha yadadri'],
    place: 'Yadagirigutta, Yadadri Bhuvanagiri district',
    state: 'Telangana',
    deity: 'Lord Lakshmi Narasimha',
    about:
      'The hill temple of Lakshmi Narasimha at Yadagirigutta was rebuilt in black granite and reopened in 2022.',
    reach: {
      air: 'Hyderabad airport (about 100 km).',
      rail: 'Raigir or Bhongir station.',
      road: 'About 65 km from Hyderabad.',
    },
    bestTime: 'October to March.',
    tags: ['narasimha', 'vishnu', 'telangana'],
  },
  // ───────── Murugan (Tamil Nadu) ─────────
  {
    name: 'Arulmigu Dhandayuthapani Swamy Temple, Palani',
    aliases: ['palani', 'palani murugan', 'dhandayuthapani', 'panchamirtham'],
    place: 'Palani, Dindigul district',
    state: 'Tamil Nadu',
    deity: 'Lord Murugan (Dhandayuthapani)',
    about:
      'Palani is one of the six abodes (Arupadai Veedu) of Lord Murugan, on a hilltop reached by steps, a winch or a ropeway. Panchamirtham is the famous prasad; Thai Poosam is the main festival.',
    reach: {
      air: 'Coimbatore (about 110 km) or Madurai (about 120 km) airport.',
      rail: 'Palani station.',
      road: 'Buses from Madurai, Coimbatore and Dindigul.',
    },
    bestTime: 'October to March; Thai Poosam (January–February) is very crowded.',
    tags: ['murugan', 'tamil nadu'],
  },
  {
    name: 'Arunachaleswarar Temple, Tiruvannamalai',
    aliases: ['tiruvannamalai', 'arunachala', 'arunachaleswarar', 'girivalam', 'karthigai deepam'],
    place: 'Tiruvannamalai',
    state: 'Tamil Nadu',
    deity: 'Lord Shiva (Arunachaleswarar) as the fire element',
    about:
      'Arunachaleswarar temple at the foot of Arunachala hill is one of the Pancha Bhoota Sthalams (fire). On every full moon pilgrims walk the 14 km Girivalam path around the hill, and the Karthigai Deepam festival lights a huge flame on the summit. Ramana Maharshi lived here.',
    reach: {
      air: 'Chennai airport (about 190 km).',
      rail: 'Tiruvannamalai station; Katpadi (Vellore) has more trains.',
      road: 'About 190 km from Chennai.',
    },
    bestTime: 'October to March; Karthigai Deepam in November–December.',
    tags: ['shiva', 'pancha bhoota', 'tamil nadu'],
  },
  {
    name: 'Nataraja Temple, Chidambaram',
    aliases: ['chidambaram', 'nataraja', 'thillai'],
    place: 'Chidambaram, Cuddalore district',
    state: 'Tamil Nadu',
    deity: 'Lord Shiva as Nataraja',
    about:
      'Chidambaram is the temple of Shiva as Nataraja, the cosmic dancer, and one of the Pancha Bhoota Sthalams (space). The Natyanjali dance festival is held around Mahashivratri.',
    reach: {
      air: 'Puducherry (about 70 km) or Chennai airport (about 230 km).',
      rail: 'Chidambaram station.',
      road: 'On the East Coast Road.',
    },
    bestTime: 'October to March.',
    tags: ['shiva', 'pancha bhoota', 'tamil nadu'],
  },
  {
    name: 'Kanchipuram Temples',
    aliases: ['kanchipuram', 'kanchi', 'kamakshi', 'ekambareswarar', 'varadharaja'],
    place: 'Kanchipuram',
    state: 'Tamil Nadu',
    deity: 'Goddess Kamakshi, Lord Ekambareswarar (Shiva) and Lord Varadharaja (Vishnu)',
    about:
      'Kanchipuram is one of the seven Moksha Puris and is called the city of a thousand temples. Kamakshi Amman, Ekambareswarar (Pancha Bhoota Sthalam, earth) and Varadharaja Perumal are the main temples, and the town is also famous for silk sarees.',
    reach: {
      air: 'Chennai airport (about 70 km).',
      rail: 'Kanchipuram station; Chengalpattu and Arakkonam are junctions nearby.',
      road: 'About 75 km from Chennai.',
    },
    bestTime: 'October to March.',
    tags: ['moksha puri', 'shakti', 'shiva', 'vishnu', 'tamil nadu'],
  },
  // ───────── Braj (a short overview; full data is in the temple catalogue) ─────────
  {
    name: 'Braj Bhoomi (Mathura, Vrindavan, Govardhan, Barsana)',
    aliases: [
      'braj',
      'brij',
      'braj bhoomi',
      'mathura vrindavan',
      'braj yatra',
      'braj chaurasi kos',
    ],
    place: 'Mathura district',
    state: 'Uttar Pradesh',
    deity: 'Lord Krishna and Radha Rani',
    about:
      "Braj is the land of Krishna's childhood: Mathura (Krishna Janmabhoomi), Vrindavan (Banke Bihari, ISKCON, Prem Mandir, Radha Raman), Govardhan (parikrama of about 21 km), Barsana (Radha Rani's birthplace), Nandgaon and Gokul. The Braj Chaurasi Kos yatra covers the whole region. The Tirth Now app has detailed pages, aarti times and bookings for these temples.",
    reach: {
      air: 'Agra airport (about 60 km) or Delhi airport (about 170 km); Noida International Airport, Jewar, is also close.',
      rail: 'Mathura Junction, on the Delhi–Agra main line.',
      road: 'Yamuna Expressway from Delhi or Agra; about 12 km from Mathura to Vrindavan.',
    },
    bestTime:
      'October to March. Holi (Lathmar Holi in Barsana), Janmashtami and Kartik are the biggest festivals.',
    tags: ['krishna', 'radha', 'braj', 'uttar pradesh'],
  },
];
