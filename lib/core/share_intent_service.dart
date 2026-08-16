import 'dart:async';

import 'package:provider/provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../providers/auth_provider.dart';
import 'app_router.dart';

/// Listens for text shared into Hisab from other apps (Google Maps,
/// WhatsApp, etc.) via the Android Share sheet, and routes it into the
/// Saved Places editor so the user can save it as a named place.
class ShareIntentService {
  ShareIntentService._internal();
  static final ShareIntentService instance = ShareIntentService._internal();

  StreamSubscription<List<SharedMediaFile>>? _subscription;
  String? _pendingText;

  void init() {
    _checkInitialShare();
    _subscription ??= ReceiveSharingIntent.instance.getMediaStream().listen(
          _onShared,
          onError: (_) {},
        );
  }

  Future<void> _checkInitialShare() async {
    final media = await ReceiveSharingIntent.instance.getInitialMedia();
    _onShared(media);
  }

  void _onShared(List<SharedMediaFile> media) {
    final text = media
        .where((m) => m.type == SharedMediaType.text || m.type == SharedMediaType.url)
        .map((m) => m.path)
        .where((p) => p.isNotEmpty)
        .join('\n');
    if (text.isEmpty) return;

    _pendingText = text;
    ReceiveSharingIntent.instance.reset();
    tryConsumePending();
  }

  /// Called whenever a screen is ready to accept a pending share (e.g. once
  /// the dashboard is reached, after any password lock has been cleared).
  void tryConsumePending() {
    final text = _pendingText;
    if (text == null) return;

    final context = appRouter.routerDelegate.navigatorKey.currentContext;
    if (context == null) return;

    final auth = context.read<AuthProvider>();
    if (auth.hasPassword && !auth.isUnlocked) return;

    _pendingText = null;
    appRouter.push('/locations', extra: text);
  }
}
