import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../app/router.dart';
import 'shared_content.dart';

/// Escucha lo que otras apps comparten hacia Banquillo (texto, enlaces,
/// imágenes y archivos) y abre la pantalla de importación. Solo Android: en
/// iOS haría falta una Share Extension en Xcode.
class SharedImportListener extends StatefulWidget {
  const SharedImportListener({super.key, required this.child});
  final Widget child;

  @override
  State<SharedImportListener> createState() => _SharedImportListenerState();
}

class _SharedImportListenerState extends State<SharedImportListener> {
  StreamSubscription<List<SharedMediaFile>>? _sub;

  // Platform.isAndroid (y no defaultTargetPlatform) para que los tests, que
  // simulan Android sobre el equipo de escritorio, no busquen el plugin.
  static bool get _supported => !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    if (!_supported) return;
    final sharing = ReceiveSharingIntent.instance;
    // Con la app cerrada, lo compartido llega como contenido inicial.
    sharing.getInitialMedia().then((media) {
      _open(media);
      sharing.reset();
    });
    _sub = sharing.getMediaStream().listen(_open);
  }

  void _open(List<SharedMediaFile> media) {
    final content = SharedContent.fromMedia(media);
    if (content != null) appRouter.push('/shared', extra: content);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
