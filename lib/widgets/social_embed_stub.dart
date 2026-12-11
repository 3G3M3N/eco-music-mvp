import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:url_launcher/url_launcher.dart';
import 'eco_brand.dart';

/// Native Android & iOS In-App Embedded Video Player (YouTube / TikTok / Instagram)
/// Plays directly inside the Qord card so users stay inside the app!
Widget buildPlatformIframe({
  required String viewId,
  required String embedUrl,
  required String originalUrl,
}) {
  return _NativeInAppVideoEmbed(
    key: ValueKey(viewId),
    embedUrl: embedUrl,
    originalUrl: originalUrl,
  );
}

class _NativeInAppVideoEmbed extends StatefulWidget {
  final String embedUrl;
  final String originalUrl;

  const _NativeInAppVideoEmbed({
    super.key,
    required this.embedUrl,
    required this.originalUrl,
  });

  @override
  State<_NativeInAppVideoEmbed> createState() => _NativeInAppVideoEmbedState();
}

class _NativeInAppVideoEmbedState extends State<_NativeInAppVideoEmbed> {
  WebViewController? _controller;
  bool _isLoading = true;
  bool _supportedPlatform = false;
  bool _embedFailed = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    if (kIsWeb) return;
    final bool isMobile = Platform.isAndroid || Platform.isIOS;
    if (!isMobile) return;

    try {
      final isYoutube = widget.embedUrl.contains('youtube.com');
      final baseUrl = widget.embedUrl.contains('tiktok.com')
          ? 'https://www.tiktok.com'
          : 'https://www.instagram.com';

      final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      background-color: #07040F;
      overflow: hidden;
    }
    iframe {
      position: fixed;
      top: 0;
      left: 0;
      width: 100%;
      height: 100%;
      border: 0;
      background-color: #07040F;
    }
  </style>
</head>
<body>
  <iframe
    src="${widget.embedUrl}"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share; fullscreen"
    allowfullscreen
    webkitallowfullscreen
    mozallowfullscreen
    referrerpolicy="strict-origin-when-cross-origin">
  </iframe>
</body>
</html>
''';

      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF07040F))
        ..addJavaScriptChannel(
          'Qord',
          onMessageReceived: (m) {
            if (m.message.startsWith('error') || m.message == 'bad') {
              if (mounted) setState(() => _embedFailed = true);
            }
          },
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
          ),
        );

      final platform = controller.platform;
      if (platform is AndroidWebViewController) {
        platform.setMediaPlaybackRequiresUserGesture(false);
      }

      if (isYoutube) {
        final id = Uri.parse(widget.embedUrl).pathSegments.last;
        controller.loadRequest(Uri.parse(
            'https://3g3m3n.github.io/eco-music-mvp/player.html?v=$id'));
      } else {
        controller.loadHtmlString(html, baseUrl: baseUrl);
      }
      _controller = controller;
      _supportedPlatform = true;
    } catch (_) {
      _supportedPlatform = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_supportedPlatform || _controller == null) {
      return Container(
        color: EcoColors.bg,
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.ondemand_video_rounded,
              color: EcoColors.accentBright,
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              'Video oynatıcı hazırlanıyor...',
              style: TextStyle(color: EcoColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller!),
        if (_embedFailed)
          Container(
            color: EcoColors.bg,
            alignment: Alignment.center,
            child: FilledButton.icon(
              onPressed: () => launchUrl(Uri.parse(widget.originalUrl),
                  mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('YouTube\'da oynat'),
            ),
          ),
        if (_isLoading)
          Container(
            color: EcoColors.bg,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: EcoColors.accentBright,
              ),
            ),
          ),
      ],
    );
  }
}
