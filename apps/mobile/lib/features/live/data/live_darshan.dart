/// Braj temples that stream their aarti and darshan on YouTube.
///
/// Each link is the channel's `/live` address: YouTube opens the stream that is
/// on air right now, or the channel when nothing is live. Only temples' own
/// channels belong here (see docs/CLIENT_SETUP_TODO.md to add or verify one).
class LiveChannel {
  const LiveChannel({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.placeEn,
    required this.placeHi,
    required this.url,
    required this.image,
    this.templeSlug,
  });

  final String id;
  final String nameEn;
  final String nameHi;
  final String placeEn;
  final String placeHi;
  final String url;
  final String image;

  /// The temple in our catalogue, so its page can show "Watch live".
  final String? templeSlug;

  String name(String lang) => lang == 'hi' ? nameHi : nameEn;
  String place(String lang) => lang == 'hi' ? placeHi : placeEn;
}

const liveChannels = [
  LiveChannel(
    id: 'banke-bihari',
    nameEn: 'Shri Banke Bihari Ji',
    nameHi: 'श्री बांके बिहारी जी',
    placeEn: 'Vrindavan · Official temple channel',
    placeHi: 'वृंदावन · मंदिर का आधिकारिक चैनल',
    url: 'https://www.youtube.com/@Thakurji.ShriBankeBihariji/live',
    image: 'assets/images/temples/banke-bihari.jpg',
    templeSlug: 'banke-bihari',
  ),
  LiveChannel(
    id: 'iskcon-vrindavan',
    nameEn: 'ISKCON Krishna Balaram Mandir',
    nameHi: 'इस्कॉन कृष्ण बलराम मंदिर',
    placeEn: 'Vrindavan · ISKCON Vrindavan channel',
    placeHi: 'वृंदावन · इस्कॉन वृंदावन चैनल',
    url: 'https://www.youtube.com/@iskconvrndavan/live',
    image: 'assets/images/temples/iskcon-krishna-balaram-mandir.jpg',
    templeSlug: 'iskcon-krishna-balaram-mandir',
  ),
  LiveChannel(
    id: 'chandrodaya',
    nameEn: 'Vrindavan Chandrodaya Mandir',
    nameHi: 'वृंदावन चंद्रोदय मंदिर',
    placeEn: 'Vrindavan · Sri Radha Vrindavan Chandra',
    placeHi: 'वृंदावन · श्री राधा वृंदावन चंद्र',
    url: 'https://www.youtube.com/channel/UCFi2lv2x3yo8Ha2jciDzD2w/live',
    image: 'assets/images/temples/prem-mandir.jpg',
  ),
];

LiveChannel? liveChannelForTemple(String slug) {
  for (final c in liveChannels) {
    if (c.templeSlug == slug) return c;
  }
  return null;
}
