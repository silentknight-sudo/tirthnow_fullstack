import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/live_darshan.dart';
import 'live_darshan_screen.dart';

/// Plays a temple's live YouTube stream inside the app (YouTube embed in a
/// WebView), with the other channels listed below to switch between.
class LivePlayerScreen extends StatefulWidget {
  const LivePlayerScreen({super.key, required this.channelId});
  final String channelId;

  @override
  State<LivePlayerScreen> createState() => _LivePlayerScreenState();
}

class _LivePlayerScreenState extends State<LivePlayerScreen> {
  late LiveChannel _channel;
  late final WebViewController _web;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _channel = liveChannels.firstWhere(
      (c) => c.id == widget.channelId,
      orElse: () => liveChannels.first,
    );
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          // Links inside the player (channel name, "Watch on YouTube") open outside.
          onNavigationRequest: (r) {
            final u = Uri.parse(r.url);
            if (u.path.startsWith('/embed') || r.url.startsWith('about:')) {
              return NavigationDecision.navigate;
            }
            launchUrl(u, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          },
        ),
      );
    _load();
  }

  void _load() {
    setState(() => _loading = true);
    // An iframe page with an https origin: YouTube refuses embeds without a referrer.
    _web.loadHtmlString('''
<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1">
<style>html,body{margin:0;height:100%;background:#000}iframe{border:0;width:100%;height:100%}</style>
</head><body><iframe src="${_channel.embedUrl}" allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe></body></html>
''', baseUrl: 'https://tirthnow.app');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final others = liveChannels.where((c) => c.id != _channel.id).toList();
    return Scaffold(
      backgroundColor: TnColors.night,
      appBar: AppBar(
        backgroundColor: TnColors.night,
        foregroundColor: Colors.white,
        title: Text(
          l.liveTitle,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                Positioned.fill(child: WebViewWidget(controller: _web)),
                if (_loading)
                  Positioned.fill(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(_channel.image, fit: BoxFit.cover),
                        const ColoredBox(color: Color(0xB3000000)),
                        const Center(child: CircularProgressIndicator(color: Colors.white)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF14284A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const LivePill(),
                    const Spacer(),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.white70),
                      onPressed: () => openLiveChannel(_channel),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text(l.liveOpenYoutube, style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _channel.name(lang),
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 28,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.place_rounded, size: 14, color: TnColors.accentSoft),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _channel.place(lang),
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0x33FFFFFF)),
                ),
                Text(
                  l.livePlayerHint,
                  style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.35),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            child: Text(
              l.liveMore,
              style: const TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: others.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final c = others[i];
                return SizedBox(
                  width: 210,
                  child: Material(
                    color: const Color(0xFF14284A),
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        setState(() => _channel = c);
                        _load();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(c.image, fit: BoxFit.cover),
                                const Positioned(left: 8, top: 8, child: LivePill()),
                                const Center(
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Color(0xCCB3261E),
                                    child: Icon(Icons.play_arrow_rounded, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                            child: Text(
                              c.name(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
