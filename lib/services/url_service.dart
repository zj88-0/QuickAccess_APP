import 'package:url_launcher/url_launcher.dart';

class UrlService {
  // ── WhatsApp ──────────────────────────────────────────────────────────────

  static Future<bool> openWhatsAppChat(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final native = Uri.parse('whatsapp://send?phone=$cleaned');
    if (await canLaunchUrl(native)) {
      return launchUrl(native, mode: LaunchMode.externalApplication);
    }
    return _launch(Uri.parse('https://wa.me/$cleaned'));
  }

  static Future<bool> callNumber(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    return _launch(Uri.parse('tel:$cleaned'));
  }

  static Future<bool> whatsappVoiceCall(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final uri = Uri.parse('whatsapp://call?phone=$cleaned');
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return openWhatsAppChat(phoneNumber);
  }

  // ── Grab ──────────────────────────────────────────────────────────────────

  static Future<bool> openGrabWithCoords(
      double lat, double lng, String address) async {
    final encodedAddr = Uri.encodeComponent(address);
    final grabUri = Uri.parse(
      'grab://open?screenType=BOOKING'
      '&dropOffLatitude=$lat'
      '&dropOffLongitude=$lng'
      '&dropOffAddress=$encodedAddr',
    );
    if (await canLaunchUrl(grabUri)) {
      return launchUrl(grabUri, mode: LaunchMode.externalApplication);
    }
    final fallbackUri = Uri.parse(
        'grab://open?screenType=BOOKING&destinationAddress=$encodedAddr');
    if (await canLaunchUrl(fallbackUri)) {
      return launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
    }
    return _launch(Uri.parse(
        'https://play.google.com/store/apps/details?id=com.grabtaxi.passenger'));
  }

  // ── Google Maps ─────────────────────────────────────────────────────────────
  // Uses package-targeted Android intents so Google Maps always opens,
  // with no app-chooser dialog appearing.

  static Future<bool> openGoogleMapsDirections(String destination) async {
    final encoded = Uri.encodeComponent(destination);

    // 1. Package-targeted intent — always opens Google Maps, no chooser
    final intentUri = Uri.parse(
        'intent://maps.google.com/maps?daddr=$encoded'
        '#Intent;scheme=https;package=com.google.android.apps.maps;end');
    if (await canLaunchUrl(intentUri)) {
      return launchUrl(intentUri, mode: LaunchMode.externalApplication);
    }

    // 2. google.navigation: — opens Google Maps directly
    final navUri = Uri.parse('google.navigation:q=$encoded&mode=d');
    if (await canLaunchUrl(navUri)) {
      return launchUrl(navUri, mode: LaunchMode.externalApplication);
    }

    // 3. comgooglemaps:// scheme
    final mapsUri =
        Uri.parse('comgooglemaps://?daddr=$encoded&directionsmode=driving');
    if (await canLaunchUrl(mapsUri)) {
      return launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    }

    // 4. Web fallback
    return _launch(Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$encoded&travelmode=driving'));
  }

  static Future<bool> openGoogleMapsSearch() async {
    // Package-targeted intent so only Google Maps opens
    final intentUri = Uri.parse(
        'intent://maps.google.com'
        '#Intent;scheme=https;package=com.google.android.apps.maps;end');
    if (await canLaunchUrl(intentUri)) {
      return launchUrl(intentUri, mode: LaunchMode.externalApplication);
    }
    final mapsUri = Uri.parse('comgooglemaps://?q=&center=1.3521,103.8198');
    if (await canLaunchUrl(mapsUri)) {
      return launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    }
    final geoUri = Uri.parse('geo:1.3521,103.8198?q=');
    if (await canLaunchUrl(geoUri)) {
      return launchUrl(geoUri, mode: LaunchMode.externalApplication);
    }
    return _launch(Uri.parse('https://maps.google.com'));
  }

  // ── Google Lens ─────────────────────────────────────────────────────────────
  // FIX: Use the correct Lens activity intent inside the Google app package.

  static Future<bool> openGoogleLens() async {
    // 1. Direct Lens activity inside Google Search app (most reliable)
    final lensActivityUri = Uri.parse(
        'intent:#Intent;'
        'action=com.google.android.googlequicksearchbox.LENS_ACTIVITY;'
        'package=com.google.android.googlequicksearchbox;'
        'end');
    if (await canLaunchUrl(lensActivityUri)) {
      return launchUrl(lensActivityUri, mode: LaunchMode.externalApplication);
    }

    // 2. googlelens:// scheme — standalone Lens on some devices
    final lensUri = Uri.parse('googlelens://');
    if (await canLaunchUrl(lensUri)) {
      return launchUrl(lensUri, mode: LaunchMode.externalApplication);
    }

    // 3. Open Google app (user can tap Lens from there)
    final googleMainUri = Uri.parse(
        'intent:#Intent;'
        'action=android.intent.action.MAIN;'
        'category=android.intent.category.LAUNCHER;'
        'package=com.google.android.googlequicksearchbox;'
        'end');
    if (await canLaunchUrl(googleMainUri)) {
      return launchUrl(googleMainUri, mode: LaunchMode.externalApplication);
    }

    // 4. Web fallback
    return _launch(Uri.parse('https://lens.google.com'));
  }

  // ── Google Calendar ─────────────────────────────────────────────────────────
  // Package-targeted so Google Calendar always opens without a chooser.

  static Future<bool> openGoogleCalendar() async {
    // 1. Package-targeted intent — always Google Calendar, no chooser
    final intentUri = Uri.parse(
        'intent:#Intent;'
        'action=android.intent.action.MAIN;'
        'category=android.intent.category.LAUNCHER;'
        'package=com.google.android.calendar;'
        'end');
    if (await canLaunchUrl(intentUri)) {
      return launchUrl(intentUri, mode: LaunchMode.externalApplication);
    }

    // 2. content:// calendar URI
    final contentUri = Uri.parse('content://com.android.calendar/time/');
    if (await canLaunchUrl(contentUri)) {
      return launchUrl(contentUri, mode: LaunchMode.externalApplication);
    }

    // 3. Web fallback
    return _launch(Uri.parse('https://calendar.google.com'));
  }

  // ── YouTube ─────────────────────────────────────────────────────────────────

  /// Opens YouTube app.
  static Future<bool> openYouTube() async {
    final ytPkg = Uri.parse(
        'intent:#Intent;'
        'action=android.intent.action.MAIN;'
        'category=android.intent.category.LAUNCHER;'
        'package=com.google.android.youtube;'
        'end');
    if (await canLaunchUrl(ytPkg)) {
      return launchUrl(ytPkg, mode: LaunchMode.externalApplication);
    }
    final ytUri = Uri.parse('vnd.youtube:');
    if (await canLaunchUrl(ytUri)) {
      return launchUrl(ytUri, mode: LaunchMode.externalApplication);
    }
    return _launch(Uri.parse('https://www.youtube.com'));
  }

  /// Opens YouTube search.
  static Future<bool> searchYouTube(String query) async {
    final encoded = Uri.encodeComponent(query);
    final uri = Uri.parse('https://www.youtube.com/results?search_query=$encoded');
    return _launch(uri);
  }

  /// Opens a specific YouTube page (watch later, history, subscriptions etc.).
  static Future<bool> openYouTubePage(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  // ── Helper ────────────────────────────────────────────────────────────────

  static Future<bool> _launch(Uri uri) async {
    try {
      if (await canLaunchUrl(uri)) {
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
