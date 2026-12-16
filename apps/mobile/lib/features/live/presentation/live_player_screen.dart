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
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(title: Text(l.liveTitle)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                Positioned.fill(child: WebViewWidget(controller: _web)),
                if (_loading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black,
                      child: Center(child: CircularProgressIndicator(color: Colors.white)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                const LivePill(),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _channel.name(lang),
                    style: const TextStyle(
                      fontFamily: 'Cormorant',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: TnColors.navy,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.liveOpenYoutube,
                  icon: const Icon(Icons.open_in_new_rounded, color: TnColors.navy),
                  onPressed: () => openLiveChannel(_channel),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l.livePlayerHint,
              style: const TextStyle(color: TnColors.muted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l.liveMore,
              style: const TextStyle(fontWeight: FontWeight.w700, color: TnColors.navy),
            ),
          ),
          for (final c in liveChannels)
            ListTile(
              selected: c.id == _channel.id,
              selectedTileColor: TnColors.paper2,
              leading: CircleAvatar(backgroundImage: AssetImage(c.image)),
              title: Text(c.name(lang)),
              subtitle: Text(c.place(lang), maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Icon(
                c.id == _channel.id ? Icons.graphic_eq_rounded : Icons.play_circle_fill_rounded,
                color: TnColors.sos,
              ),
              onTap: () {
                if (c.id == _channel.id) return;
                setState(() => _channel = c);
                _load();
              },
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
