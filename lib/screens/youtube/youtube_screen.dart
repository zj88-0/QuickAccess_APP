import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../app_theme.dart';
import '../../services/url_service.dart';

// YouTube quick-links for elderly users
List<_YtPage> get _kYtPages => [
  _YtPage('ytWatchLater'.tr(),    'ytWatchLaterSub'.tr(),     Icons.watch_later_rounded,     'https://www.youtube.com/playlist?list=WL',          const Color(0xFFE53935)),
  _YtPage('ytLiked'.tr(),   'ytLikedSub'.tr(),     Icons.thumb_up_rounded,        'https://www.youtube.com/playlist?list=LL',          const Color(0xFF1E88E5)),
  _YtPage('ytSubs'.tr(),  'ytSubsSub'.tr(),  Icons.subscriptions_rounded,   'https://www.youtube.com/feed/subscriptions',        const Color(0xFF8E24AA)),
  _YtPage('ytHistory'.tr(),        'ytHistorySub'.tr(),         Icons.history_rounded,          'https://www.youtube.com/feed/history',              const Color(0xFF00897B)),
  _YtPage('ytHome'.tr(),           'ytHomeSub'.tr(),                  Icons.home_rounded,            'https://www.youtube.com',                           const Color(0xFFFF0000)),
];

class _YtPage {
  final String label, subtitle, url;
  final IconData icon;
  final Color color;
  const _YtPage(this.label, this.subtitle, this.icon, this.url, this.color);
}

class YoutubeScreen extends StatefulWidget {
  const YoutubeScreen({super.key});
  @override
  State<YoutubeScreen> createState() => _YoutubeScreenState();
}

class _YoutubeScreenState extends State<YoutubeScreen> {
  final _searchCtrl = TextEditingController();

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 18))),
    );
  }

  Future<void> _search() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) {
      // No query → just open YouTube app
      final ok = await UrlService.openYouTube();
      if (!ok) _snack('errorYt'.tr());
      return;
    }
    final ok = await UrlService.searchYouTube(q);
    if (!ok) _snack('errorYtSearch'.tr());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text('youtube'.tr()),
        backgroundColor: const Color(0xFFFF0000),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Search box ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFF0000).withOpacity(0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: const Color(0xFFFF0000).withOpacity(0.25),
                    width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.search_rounded,
                          color: Color(0xFFFF0000), size: 28),
                      const SizedBox(width: 10),
                      Text(
                        'ytSearch'.tr(),
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(fontSize: 20),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      hintText: 'ytSearchHint'.tr(),
                      hintStyle: const TextStyle(fontSize: 18),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 68,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF0000),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 3,
                      ),
                      icon: const Icon(Icons.play_circle_fill_rounded,
                          size: 32),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('ytSearchBtn'.tr(),
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      onPressed: _search,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Quick links ───────────────────────────────────────────────
            Text(
              'ytQuickPages'.tr(),
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 6),
            Text(
              'ytQuickPagesSub'.tr(),
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 14),

            ...List.generate(_kYtPages.length, (i) {
              final page = _kYtPages[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _YtPageButton(
                  page: page,
                  onTap: () async {
                    final ok = await UrlService.openYouTubePage(page.url);
                    if (!ok && mounted) {
                      _snack('errorYt'.tr());
                    }
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _YtPageButton extends StatelessWidget {
  final _YtPage page;
  final VoidCallback onTap;
  const _YtPageButton({required this.page, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: page.color,
      borderRadius: BorderRadius.circular(18),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        splashColor: Colors.white24,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(page.icon, color: Colors.white, size: 34),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(page.label,
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    const SizedBox(height: 3),
                    Text(page.subtitle,
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.88))),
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
