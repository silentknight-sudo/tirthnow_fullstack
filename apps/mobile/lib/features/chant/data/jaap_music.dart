/// Musical jaap tracks (kirtan made with ElevenLabs Music), bundled in `assets/jaap/`.
///
/// Each track loops; `cues` are the seconds into the track where one recitation is sung
/// (Ram: one full "Siya Ram Jai Ram Jai Jai Ram" line),
/// measured from a transcript of the track, so the counter moves with the singing.
/// Chants without a track keep using the phone's voice.
class JaapTrack {
  const JaapTrack(this.asset, this.cues);

  /// Path under `assets/` as audioplayers' AssetSource expects it.
  final String asset;
  final List<double> cues;
}

const jaapTracks = <String, JaapTrack>{
  'radhe-radhe': JaapTrack('jaap/radhe-radhe.mp3', [3.1, 9, 15, 21.1, 27, 33.1, 39.1, 45.1, 51]),
  'ram-ram': JaapTrack('jaap/ram-ram.mp3', [5.4, 11.5, 17.6, 23.7, 29.5, 35.5, 41.7, 47.4, 53.6, 59.3]),
};
