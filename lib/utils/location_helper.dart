import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

typedef LatLng = ({double lat, double lng});

class LocationHelper {
  LocationHelper._();

  /// Fetches the current GPS position. When [silent] is true, permission or
  /// timeout issues are swallowed instead of surfacing a SnackBar — use this
  /// for opportunistic background captures (e.g. while adding an expense).
  static Future<Position?> getCurrentPosition(BuildContext context, {bool silent = false}) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!silent && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Turn on location services to capture location.')));
      }
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      if (!silent && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permission denied.')));
      }
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      if (!silent && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission is permanently denied. Enable it from app settings.')),
        );
      }
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } on TimeoutException {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;
      if (!silent && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not get a location fix. Try again outdoors.')));
      }
      return null;
    } catch (_) {
      if (!silent && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not get current location. Try again.')));
      }
      return null;
    }
  }

  static Future<void> openInMaps(BuildContext context, double lat, double lng) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open Maps.')));
    }
  }

  /// Opens an arbitrary link (e.g. the original Maps share link kept as a
  /// fallback for places whose coordinates couldn't be parsed).
  static Future<void> openLink(BuildContext context, String url) async {
    final launched = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link.')));
    }
  }

  static final List<RegExp> _coordPatterns = [
    RegExp(r'@(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'[?&]q=(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'[?&]ll=(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'[?&]center=(-?\d{1,3}\.\d+)(?:,|%2[cC])(-?\d{1,3}\.\d+)'),
    RegExp(r'geo:(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'(-?\d{1,3}\.\d+)%2[cC](-?\d{1,3}\.\d+)'),
    RegExp(r'\[(-?\d{1,3}\.\d+),\s*(-?\d{1,3}\.\d+)\]'),
    RegExp(r'(-?\d{1,3}\.\d+),\s*(-?\d{1,3}\.\d+)'),
  ];

  // Matches lat/lng given as separate JSON-ish keys anywhere in the text,
  // e.g. {"lat":12.9716,"lng":77.5946} or {"latitude":..,"longitude":..},
  // where the two numbers aren't directly adjacent so _coordPatterns misses.
  static final RegExp _latKeyPattern = RegExp(r'"?lat(?:itude)?"?\s*[:=]\s*(-?\d{1,3}\.\d+)', caseSensitive: false);
  static final RegExp _lngKeyPattern =
      RegExp(r'"?(?:lng|lon|longitude)"?\s*[:=]\s*(-?\d{1,3}\.\d+)', caseSensitive: false);
  static final RegExp _canonicalLinkPattern = RegExp(r'''<link\s+rel=["']canonical["']\s+href=["']([^"']+)["']''');

  // Google's internal "pb" parameter encoding (used in the full desktop Maps
  // page and various embed/preview URLs) carries the place's coordinates as
  // "!2d<lng>!3d<lat>" — note longitude comes first. The "!" is frequently
  // percent-encoded to "%21" when this sits inside another URL's query string.
  static final RegExp _pbCoordPattern =
      RegExp(r'(?:!|%21)2d(-?\d{1,3}\.\d+)(?:!|%21)3d(-?\d{1,3}\.\d+)', caseSensitive: false);

  static LatLng? _extractLatLng(String input) {
    for (final pattern in _coordPatterns) {
      final match = pattern.firstMatch(input);
      if (match == null) continue;
      final lat = double.tryParse(match.group(1)!);
      final lng = double.tryParse(match.group(2)!);
      if (_isPlausible(lat, lng)) return (lat: lat!, lng: lng!);
    }

    final pbMatch = _pbCoordPattern.firstMatch(input);
    if (pbMatch != null) {
      final lng = double.tryParse(pbMatch.group(1)!);
      final lat = double.tryParse(pbMatch.group(2)!);
      if (_isPlausible(lat, lng)) return (lat: lat!, lng: lng!);
    }

    final latMatch = _latKeyPattern.firstMatch(input);
    final lngMatch = _lngKeyPattern.firstMatch(input);
    if (latMatch != null && lngMatch != null) {
      final lat = double.tryParse(latMatch.group(1)!);
      final lng = double.tryParse(lngMatch.group(1)!);
      if (_isPlausible(lat, lng)) return (lat: lat!, lng: lng!);
    }

    final canonical = _canonicalLinkPattern.firstMatch(input);
    if (canonical != null) {
      final found = _extractLatLng(canonical.group(1)!);
      if (found != null) return found;
    }

    return null;
  }

  static bool _isPlausible(double? lat, double? lng) {
    if (lat == null || lng == null) return false;
    if (lat.abs() > 90 || lng.abs() > 180) return false;
    // (0, 0) is virtually never a real shared location — almost always a
    // parsing artifact (e.g. picked up an unrelated "0.0" from the page).
    if (lat == 0 && lng == 0) return false;
    return true;
  }

  /// Parses a lat/lng out of a pasted Google Maps or WhatsApp location link
  /// (or plain "lat, lng" text). Handles full URLs with embedded coordinates
  /// directly; for shortened links (maps.app.goo.gl, goo.gl/maps) it follows
  /// HTTP redirects (and, failing that, scans the landing page's HTML) to
  /// reach coordinates. Returns null if none can be found — callers should
  /// still let the user save the place and set a location manually.
  static Future<LatLng?> parseLocationLink(String input) async {
    final text = input.trim();
    if (text.isEmpty) return null;

    final direct = _extractLatLng(text);
    if (direct != null) return direct;

    final urlMatch = RegExp(r'https?://\S+').firstMatch(text);
    if (urlMatch == null) return null;

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      var url = Uri.parse(urlMatch.group(0)!);
      for (var i = 0; i < 8; i++) {
        final request = await client.getUrl(url);
        request.followRedirects = false;
        // A desktop UA gets Google's full interactive Maps page, which
        // embeds coordinates in a "pb" parameter; a mobile UA gets a
        // JS-only shell page that never renders them server-side.
        request.headers.set(
          HttpHeaders.userAgentHeader,
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) '
              'Chrome/120.0.0.0 Safari/537.36',
        );
        final response = await request.close();

        if (response.statusCode >= 300 && response.statusCode < 400) {
          await response.drain<void>();
          final location = response.headers.value('location');
          if (location == null) break;
          url = url.resolve(location);
          final found = _extractLatLng(url.toString());
          if (found != null) return found;
          continue;
        }

        final found = _extractLatLng(url.toString());
        if (found != null) return found;

        // Landed on a 200 page (e.g. an interstitial) with no coordinates in
        // the URL itself — scan the HTML for embedded coordinates, a
        // canonical link, or a meta-refresh pointing further along.
        final body = await response.transform(const Utf8Decoder(allowMalformed: true)).join();
        final fromBody = _extractLatLng(body);
        if (fromBody != null) return fromBody;

        final refreshMatch =
            RegExp(r'''http-equiv=["']refresh["'][^>]*content=["'][^;]*;\s*url=([^"'>]+)''', caseSensitive: false)
                .firstMatch(body);
        if (refreshMatch != null) {
          final refreshUrl = url.resolve(refreshMatch.group(1)!.trim());
          final refreshRequest = await client.getUrl(refreshUrl);
          refreshRequest.followRedirects = true;
          refreshRequest.headers.set(
            HttpHeaders.userAgentHeader,
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) '
                'Chrome/120.0.0.0 Safari/537.36',
          );
          final refreshResponse = await refreshRequest.close();
          final refreshBody = await refreshResponse.transform(const Utf8Decoder(allowMalformed: true)).join();
          return _extractLatLng(refreshUrl.toString()) ?? _extractLatLng(refreshBody);
        }
        return null;
      }
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
    return null;
  }

  /// Best-effort guess at a human name for shared content, so a place can
  /// still be created even when no coordinates were found. Tries the first
  /// non-URL line of the shared text, then a Google Maps "/place/Name/" URL
  /// segment, falling back to null (caller decides on a default).
  static String? extractPlaceName(String input) {
    final lines = input.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty);
    for (final line in lines) {
      if (!line.startsWith('http')) return line;
    }

    final placeMatch = RegExp(r'/place/([^/@]+)').firstMatch(input);
    if (placeMatch != null) {
      final name = Uri.decodeComponent(placeMatch.group(1)!.replaceAll('+', ' ')).trim();
      if (name.isNotEmpty) return name;
    }

    return null;
  }
}
