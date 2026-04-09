import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

// ─── Common-app catalogue ─────────────────────────────────────────────────────
class _CommonDef {
  final String name;
  final List<String> packages;
  final IconData icon;
  final Color color;
  String? pkg;
  _CommonDef(this.name, this.packages, this.icon, this.color);
}

final _kCatalogue = <_CommonDef>[
  _CommonDef('YouTube',    ['com.google.android.youtube'],                                                Icons.play_circle_fill_rounded,  const Color(0xFFFF0000)),
  _CommonDef('Chrome',     ['com.android.chrome'],                                                       Icons.public_rounded,            const Color(0xFF4285F4)),
  _CommonDef('Gmail',      ['com.google.android.gm'],                                                    Icons.email_rounded,             const Color(0xFFEA4335)),
  _CommonDef('Maps',       ['com.google.android.apps.maps'],                                             Icons.map_rounded,               const Color(0xFF34A853)),
  _CommonDef('Phone',      ['com.samsung.android.dialer','com.android.dialer','com.google.android.dialer'], Icons.phone_rounded,          const Color(0xFF00C853)),
  _CommonDef('Camera',     ['com.samsung.android.camera2','com.android.camera2','com.google.android.GoogleCamera'], Icons.camera_alt_rounded, const Color(0xFF607D8B)),
  _CommonDef('Messages',   ['com.samsung.android.messaging','com.google.android.apps.messaging','com.android.mms'], Icons.message_rounded, const Color(0xFF1976D2)),
  _CommonDef('Settings',   ['com.android.settings'],                                                     Icons.settings_rounded,          const Color(0xFF757575)),
  _CommonDef('Calculator', ['com.samsung.android.calculator','com.android.calculator2','com.google.android.calculator'], Icons.calculate_rounded, const Color(0xFF37474F)),
  _CommonDef('Clock',      ['com.samsung.android.clock','com.android.deskclock','com.google.android.deskclock'], Icons.alarm_rounded,    const Color(0xFF5C6BC0)),
  _CommonDef('Photos',     ['com.google.android.apps.photos','com.sec.android.gallery3d'],               Icons.photo_rounded,             const Color(0xFF4CAF50)),
  _CommonDef('Play Store', ['com.android.vending'],                                                      Icons.shop_rounded,              const Color(0xFF01875F)),
  _CommonDef('WhatsApp',   ['com.whatsapp','com.whatsapp.w4b'],                                          Icons.chat_rounded,              const Color(0xFF25D366)),
  _CommonDef('Facebook',   ['com.facebook.katana'],                                                      Icons.facebook_rounded,          const Color(0xFF1877F2)),
  _CommonDef('Instagram',  ['com.instagram.android'],                                                    Icons.camera_enhance_rounded,    const Color(0xFFE1306C)),
  _CommonDef('TikTok',     ['com.zhiliaoapp.musically','com.ss.android.ugc.trill'],                      Icons.video_library_rounded,     Colors.black),
  _CommonDef('Netflix',    ['com.netflix.mediaclient'],                                                   Icons.movie_rounded,             const Color(0xFFE50914)),
  _CommonDef('Spotify',    ['com.spotify.music'],                                                        Icons.music_note_rounded,        const Color(0xFF1DB954)),
  _CommonDef('Telegram',   ['org.telegram.messenger'],                                                   Icons.send_rounded,              const Color(0xFF29B6F6)),
  _CommonDef('Contacts',   ['com.samsung.android.contacts','com.android.contacts','com.google.android.contacts'], Icons.contacts_rounded, const Color(0xFF26A69A)),
];

const _kPinnedKey = 'launcher_pinned_apps';
const _kMaxPins   = 12; // bumped to allow 2 full rows of 6

// ─────────────────────────────────────────────────────────────────────────────
class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});
  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen> {
  List<AppInfo>    _allApps         = [];
  List<AppInfo>    _filteredApps    = [];
  List<_CommonDef> _commonInstalled = [];
  Set<String>      _pinnedPkgs      = {};
  bool             _loading         = true;
  final            _searchCtrl      = TextEditingController();
  // Scale: controls icon size for pinned grid & all-apps grid.
  // 1.0 = default; 0.7 = small (3 cols); 1.3 = large (2 cols)
  double           _scale           = 1.0;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _searchCtrl.addListener(_onSearch);
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadApps(), _loadPinned(), _checkCommonApps()]);
  }

  Future<void> _loadApps() async {
    final apps = await InstalledApps.getInstalledApps(true, true);
    apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    if (mounted) setState(() { _allApps = apps; _filteredApps = apps; _loading = false; });
  }

  Future<void> _loadPinned() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _pinnedPkgs = Set.from(prefs.getStringList(_kPinnedKey) ?? []));
  }

  Future<void> _checkCommonApps() async {
    final found = <_CommonDef>[];
    for (final def in _kCatalogue) {
      for (final pkg in def.packages) {
        if (await InstalledApps.isAppInstalled(pkg) == true) {
          def.pkg = pkg;
          found.add(def);
          break;
        }
      }
    }
    if (mounted) setState(() => _commonInstalled = found);
  }

  Future<void> _savePinned() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kPinnedKey, _pinnedPkgs.toList());
  }

  void _onSearch() {
    final q = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _filteredApps = q.isEmpty
          ? _allApps
          : _allApps.where((a) => a.name.toLowerCase().contains(q)).toList();
    });
  }

  void _togglePin(String pkg) {
    if (_pinnedPkgs.contains(pkg)) {
      setState(() => _pinnedPkgs.remove(pkg));
    } else if (_pinnedPkgs.length < _kMaxPins) {
      setState(() => _pinnedPkgs.add(pkg));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('maxPinnedInfo'.tr(), style: const TextStyle(fontSize: 16)),
        backgroundColor: Colors.orange,
      ));
      return;
    }
    _savePinned();
  }

  Future<void> _openApp(String pkg) async {
    try {
      await InstalledApps.startApp(pkg);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('errorOpenApp'.tr(), style: const TextStyle(fontSize: 16))),
      );
    }
  }

  void _showPinEditor() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _PinEditorSheet(
        allApps: _allApps,
        pinnedPkgs: Set.from(_pinnedPkgs),
        onChanged: (s) { setState(() => _pinnedPkgs = s); _savePinned(); },
      ),
    );
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pinnedApps =
        _allApps.where((a) => _pinnedPkgs.contains(a.packageName)).toList();

    // Determine column counts from scale
    final pinnedCols  = _scale < 0.85 ? 4 : (_scale > 1.1 ? 2 : 3);
    final allAppsCols = _scale < 0.85 ? 4 : (_scale > 1.1 ? 2 : 3);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('allMyApps'.tr(),
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Column(children: [
        // ── Search bar ───────────────────────────────────────────────────────
        Container(
          color: const Color(0xFF1A1A2E),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 20),
            decoration: InputDecoration(
              hintText: 'searchAppsHint'.tr(),
              hintStyle:
                  TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 20),
              prefixIcon: const Icon(Icons.search_rounded,
                  color: Color(0xFF4A90D9), size: 28),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white54),
                      onPressed: () => _searchCtrl.clear())
                  : null,
              filled: true,
              fillColor: const Color(0xFF252540),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        // ── Scrollable body ──────────────────────────────────────────────────
        Expanded(
          child: _loading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Color(0xFF4A90D9)),
                      const SizedBox(height: 16),
                      Text('loadingApps'.tr(),
                          style: const TextStyle(color: Colors.white70, fontSize: 20)),
                    ],
                  ))
              : ListView(children: [

                  // ── Pinned grid (2–4 columns, all visible at once) ─────────
                  _PinnedGridSection(
                    pinnedApps: pinnedApps,
                    cols:       pinnedCols,
                    scale:      _scale,
                    onEdit:     _showPinEditor,
                    onOpen:     (a) => _openApp(a.packageName),
                    onUnpin:    (a) => _togglePin(a.packageName),
                  ),

                  // ── Common apps ────────────────────────────────────────────
                  if (_commonInstalled.isNotEmpty) ...[
                    _SectionLabel(
                        title: 'commonApps'.tr(),
                        sub: 'popularAppsDesc'.tr(),
                        icon: Icons.star_rounded),

                    // Size slider
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: Row(children: [
                        const Icon(Icons.text_decrease_rounded,
                            color: Color(0xFF4A90D9), size: 20),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFF4A90D9),
                              inactiveTrackColor: const Color(0xFF252540),
                              thumbColor: Colors.white,
                              overlayColor:
                                  const Color(0xFF4A90D9).withOpacity(0.2),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: _scale,
                              min: 0.7,
                              max: 1.3,
                              divisions: 6,
                              onChanged: (v) => setState(() => _scale = v),
                            ),
                          ),
                        ),
                        const Icon(Icons.text_increase_rounded,
                            color: Color(0xFF4A90D9), size: 26),
                      ]),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 36.0 * _scale + 72,
                        ),
                        itemCount: _commonInstalled.length,
                        itemBuilder: (_, i) => _CommonCard(
                          def: _commonInstalled[i],
                          scale: _scale,
                          onTap: () => _openApp(_commonInstalled[i].pkg!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── All apps grid ──────────────────────────────────────────
                  _SectionLabel(
                    title: 'allAppsTitle'.tr(),
                    sub:
                        '${_filteredApps.length} ${'appsLongPressToPin'.tr()}',
                    icon: Icons.apps_rounded,
                  ),

                  if (_filteredApps.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(children: [
                        const Icon(Icons.search_off_rounded,
                            color: Colors.white30, size: 64),
                        const SizedBox(height: 16),
                        Text(
                            'noAppsFoundFor'.tr(args: [_searchCtrl.text]),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 20)),
                      ]),
                    )
                  else
                    GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: allAppsCols,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        // Fixed cell height: icon + gap + 2-line label
                        mainAxisExtent: 80.0 * _scale + 60,
                      ),
                      itemCount: _filteredApps.length,
                      itemBuilder: (_, i) {
                        final app = _filteredApps[i];
                        return _AppGridTile(
                          app: app,
                          isPinned: _pinnedPkgs.contains(app.packageName),
                          scale: _scale,
                          onTap: () => _openApp(app.packageName),
                          onLongPress: () => _togglePin(app.packageName),
                        );
                      },
                    ),
                ]),
        ),
      ]),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String title, sub;
  final IconData icon;
  const _SectionLabel(
      {required this.title, required this.sub, required this.icon});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(children: [
          Icon(icon, color: const Color(0xFF4A90D9), size: 20),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(sub,
                  style: TextStyle(
                      fontSize: 13, color: Colors.white.withOpacity(0.4)),
                  overflow: TextOverflow.ellipsis)),
        ]),
      );
}

// ─── Pinned GRID section (replaces horizontal scroll) ────────────────────────
class _PinnedGridSection extends StatelessWidget {
  final List<AppInfo> pinnedApps;
  final int cols;
  final double scale;
  final VoidCallback onEdit;
  final void Function(AppInfo) onOpen, onUnpin;

  const _PinnedGridSection({
    required this.pinnedApps,
    required this.cols,
    required this.scale,
    required this.onEdit,
    required this.onOpen,
    required this.onUnpin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFF4A90D9).withOpacity(0.4), width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(children: [
            const Icon(Icons.push_pin_rounded,
                color: Color(0xFF4A90D9), size: 22),
            const SizedBox(width: 8),
            Text('pinnedApps'.tr(),
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const Spacer(),
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: Text('edit'.tr(), style: const TextStyle(fontSize: 16)),
              style:
                  TextButton.styleFrom(foregroundColor: const Color(0xFF4A90D9)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
              'pinnedStatus'.tr(args: [pinnedApps.length.toString(), _kMaxPins.toString()]),
              style: TextStyle(
                  fontSize: 12, color: Colors.white.withOpacity(0.4))),
        ),

        if (pinnedApps.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: Row(children: [
              Icon(Icons.add_circle_outline_rounded,
                  color: Colors.white.withOpacity(0.3), size: 28),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(
                      'tapEditToPin'.tr(),
                      style: TextStyle(
                          fontSize: 15, color: Colors.white.withOpacity(0.4)))),
            ]),
          )
        else
          // ── Grid — all pinned apps visible at once ──────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                // cell height = icon + 6 gap + 2-line text (fixed 28px) + 8 padding
                mainAxisExtent: 64.0 * scale + 54,
              ),
              itemCount: pinnedApps.length,
              itemBuilder: (_, i) => _PinnedGridTile(
                app: pinnedApps[i],
                scale: scale,
                onTap: () => onOpen(pinnedApps[i]),
                onUnpin: () => onUnpin(pinnedApps[i]),
              ),
            ),
          ),
      ]),
    );
  }
}

// ─── Pinned grid tile ─────────────────────────────────────────────────────────
class _PinnedGridTile extends StatelessWidget {
  final AppInfo app;
  final double scale;
  final VoidCallback onTap, onUnpin;
  const _PinnedGridTile(
      {required this.app,
      required this.scale,
      required this.onTap,
      required this.onUnpin});

  @override
  Widget build(BuildContext context) {
    final iconSize = 64.0 * scale;
    final radius   = 16.0 * scale;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onUnpin,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(children: [
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: const Color(0xFF252540),
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                    color: const Color(0xFF4A90D9).withOpacity(0.5), width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius - 2),
                child: app.icon != null
                    ? Image.memory(app.icon!, fit: BoxFit.cover)
                    : Icon(Icons.android_rounded,
                        color: const Color(0xFF4A90D9), size: 36 * scale),
              ),
            ),
            Positioned(
              right: 0, top: 0,
              child: Container(
                width: 18, height: 18,
                decoration: const BoxDecoration(
                    color: Color(0xFF4A90D9), shape: BoxShape.circle),
                child: const Icon(Icons.push_pin_rounded,
                    size: 11, color: Colors.white),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          // FIX: use Flexible so text never overflows the cell
          SizedBox(
            width: double.infinity,
            child: Text(
              app.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: (13 * scale).clamp(11.0, 16.0),
                color: Colors.white70,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Common app card ──────────────────────────────────────────────────────────
class _CommonCard extends StatelessWidget {
  final _CommonDef def;
  final double scale;
  final VoidCallback onTap;
  const _CommonCard({required this.def, required this.scale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final iconSize  = 36.0 * scale;
    final cardColor =
        def.color == Colors.black ? const Color(0xFF333344) : def.color;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      elevation: 6,
      shadowColor: cardColor.withOpacity(0.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        splashColor: Colors.white24,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(def.icon, color: Colors.white, size: iconSize),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    def.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 3),
                  Text('tapToOpen'.tr(),
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.80))),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─── All-apps grid tile ───────────────────────────────────────────────────────
class _AppGridTile extends StatelessWidget {
  final AppInfo app;
  final bool isPinned;
  final double scale;
  final VoidCallback onTap, onLongPress;
  const _AppGridTile({
    required this.app,
    required this.isPinned,
    required this.scale,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = 80.0 * scale;
    final radius   = 20.0 * scale;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(children: [
            Container(
              width: iconSize, height: iconSize,
              decoration: BoxDecoration(
                color: const Color(0xFF252540),
                borderRadius: BorderRadius.circular(radius),
                border: isPinned
                    ? Border.all(color: const Color(0xFF4A90D9), width: 2)
                    : null,
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFF4A90D9).withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: app.icon != null
                    ? Image.memory(app.icon!, fit: BoxFit.cover)
                    : Icon(Icons.android_rounded,
                        color: const Color(0xFF4A90D9), size: 44 * scale),
              ),
            ),
            if (isPinned)
              Positioned(
                right: 2, top: 2,
                child: Container(
                  width: 20, height: 20,
                  decoration: const BoxDecoration(
                      color: Color(0xFF4A90D9), shape: BoxShape.circle),
                  child: const Icon(Icons.push_pin_rounded,
                      size: 12, color: Colors.white),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          // FIX: constrain text width and use ellipsis — no overflow ever
          SizedBox(
            width: double.infinity,
            child: Text(
              app.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: (15 * scale).clamp(12.0, 18.0),
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pin editor bottom sheet ──────────────────────────────────────────────────
class _PinEditorSheet extends StatefulWidget {
  final List<AppInfo> allApps;
  final Set<String> pinnedPkgs;
  final void Function(Set<String>) onChanged;
  const _PinEditorSheet(
      {required this.allApps,
      required this.pinnedPkgs,
      required this.onChanged});

  @override
  State<_PinEditorSheet> createState() => _PinEditorSheetState();
}

class _PinEditorSheetState extends State<_PinEditorSheet> {
  late Set<String> _selected;
  final _search = TextEditingController();
  late List<AppInfo> _filtered;

  @override
  void initState() {
    super.initState();
    _selected = Set.from(widget.pinnedPkgs);
    _filtered  = widget.allApps;
    _search.addListener(() {
      final q = _search.text.toLowerCase().trim();
      setState(() => _filtered = q.isEmpty
          ? widget.allApps
          : widget.allApps
              .where((a) => a.name.toLowerCase().contains(q))
              .toList());
    });
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  void _tap(AppInfo app) {
    final pkg = app.packageName;
    if (_selected.contains(pkg)) {
      setState(() => _selected.remove(pkg));
    } else if (_selected.length < _kMaxPins) {
      setState(() => _selected.add(pkg));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('maxPinnedInfo'.tr(),
            style: const TextStyle(fontSize: 16)),
        backgroundColor: Colors.orange,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, ctrl) => Column(children: [
        Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            const Icon(Icons.push_pin_rounded, color: Color(0xFF4A90D9)),
            const SizedBox(width: 8),
            Expanded(
                child: Text('selectPinnedApps'.tr(),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white))),
            Text('${_selected.length}/$_kMaxPins',
                style: TextStyle(
                    color: _selected.length >= _kMaxPins
                        ? Colors.orange
                        : const Color(0xFF4A90D9),
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () {
                widget.onChanged(Set.from(_selected));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90D9),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(70, 40),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              child: Text('done'.tr(), style: const TextStyle(fontSize: 16)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: InputDecoration(
              hintText: 'searchHint'.tr(),
              hintStyle:
                  TextStyle(color: Colors.white.withOpacity(0.4)),
              prefixIcon:
                  const Icon(Icons.search_rounded, color: Color(0xFF4A90D9)),
              filled: true,
              fillColor: const Color(0xFF252540),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            controller: ctrl,
            itemCount: _filtered.length,
            itemBuilder: (_, i) {
              final app    = _filtered[i];
              final pinned = _selected.contains(app.packageName);
              return ListTile(
                onTap: () => _tap(app),
                leading: Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                      color: const Color(0xFF252540),
                      borderRadius: BorderRadius.circular(12)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: app.icon != null
                        ? Image.memory(app.icon!, fit: BoxFit.cover)
                        : const Icon(Icons.android_rounded,
                            color: Color(0xFF4A90D9)),
                  ),
                ),
                title: Text(app.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                trailing: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: pinned
                        ? const Color(0xFF4A90D9)
                        : Colors.transparent,
                    border: Border.all(
                        color: pinned
                            ? const Color(0xFF4A90D9)
                            : Colors.white30,
                        width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                      pinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      color: pinned ? Colors.white : Colors.white30,
                      size: 20),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
