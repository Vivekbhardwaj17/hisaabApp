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

  static final List<RegExp> _coordPatterns = [
    RegExp(r'@(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'[?&]q=(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'[?&]ll=(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'geo:(-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)'),
    RegExp(r'(-?\d{1,3}\.\d+),\s*(-?\d{1,3}\.\d+)'),
  ];

  static LatLng? _extractLatLng(String input) {
    for (final pattern in _coordPatterns) {
      final match = pattern.firstMatch(input);
      if (match == null) continue;
      final lat = double.tryParse(match.group(1)!);
      final lng = double.tryParse(match.group(2)!);
      if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
        return (lat: lat, lng: lng);
      }
    }
    return null;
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
        request.headers.set(
          HttpHeaders.userAgentHeader,
          'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) '
              'Chrome/120.0.0.0 Mobile Safari/537.36',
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
        // the URL itself — scan the HTML for an embedded canonical link or
        // meta tag that carries them.
        final body = await response.transform(const Utf8Decoder(allowMalformed: true)).join();
        return _extractLatLng(body);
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
