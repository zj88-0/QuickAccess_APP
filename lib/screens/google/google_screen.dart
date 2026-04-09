import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../app_theme.dart';
import '../../services/url_service.dart';
import 'google_home_screen.dart';

class GoogleScreen extends StatelessWidget {
  const GoogleScreen({super.key});

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 18))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text('google'.tr()),
        backgroundColor: AppTheme.google,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'whatToG'.tr(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'tapAnyBtnG'.tr(),
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Go Home — Google Maps
            _GoogleFeatureButton(
              label: 'mapsGoHome'.tr(),
              subtitle: 'mapsGoHomeSub'.tr(),
              icon: Icons.home_rounded,
              color: const Color(0xFF0F9D58),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GoogleHomeScreen()),
              ),
            ),
            const SizedBox(height: 16),

            // Find a Place — forced Google Maps, no chooser
            _GoogleFeatureButton(
              label: 'mapsFindPlace'.tr(),
              subtitle: 'mapsFindPlaceSub'.tr(),
              icon: Icons.place_rounded,
              color: const Color(0xFFDB4437),
              onTap: () async {
                final ok = await UrlService.openGoogleMapsSearch();
                if (!ok && context.mounted) {
                  _snack(context, 'errorOpenMaps'.tr());
                }
              },
            ),
            const SizedBox(height: 16),

            // Google Lens — fixed
            _GoogleFeatureButton(
              label: 'googleLens'.tr(),
              subtitle: 'googleLensSub'.tr(),
              icon: Icons.camera_alt_rounded,
              color: const Color(0xFF4285F4),
              onTap: () async {
                final ok = await UrlService.openGoogleLens();
                if (!ok && context.mounted) {
                  _snack(context, 'errorOpenLens'.tr());
                }
              },
            ),
            const SizedBox(height: 16),

            // Google Calendar — forced, no chooser
            _GoogleFeatureButton(
              label: 'googleCalendar'.tr(),
              subtitle: 'googleCalendarSub'.tr(),
              icon: Icons.calendar_month_rounded,
              color: const Color(0xFF0F9D58),
              onTap: () async {
                final ok = await UrlService.openGoogleCalendar();
                if (!ok && context.mounted) {
                  _snack(context, 'errorOpenCalendar'.tr());
                }
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _GoogleFeatureButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GoogleFeatureButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        splashColor: Colors.white24,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.85)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white.withOpacity(0.7), size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
