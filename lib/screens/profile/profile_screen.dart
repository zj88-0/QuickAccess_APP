import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:open_settings_plus/open_settings_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../app_theme.dart';
import '../../models/app_user.dart';
import '../../services/data_service.dart';
import '../../widgets/big_action_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _addressCtrl = TextEditingController();

  AppUser? _user;
  String _savedAddress = '';
  double? _savedLat;
  double? _savedLng;

  bool _loading = true;
  bool _geocoding = false;
  bool _addressSaved = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await _dataService.getLoggedInUser();
    final addr = await _dataService.getHomeAddress();
    final lat  = await _dataService.getHomeLat();
    final lng  = await _dataService.getHomeLng();
    if (mounted) {
      setState(() {
        _user         = user;
        _savedAddress = addr;
        _savedLat     = lat;
        _savedLng     = lng;
        _addressCtrl.text = addr;
        _addressSaved = addr.isNotEmpty && lat != null;
        _loading      = false;
      });
    }
  }

  Future<void> _saveAddress() async {
    final addr = _addressCtrl.text.trim();
    if (addr.isEmpty) {
      _snack('Please enter your home address.', isError: true);
      return;
    }

    setState(() => _geocoding = true);

    try {
      final List<Location> locations = await locationFromAddress(addr);

      if (locations.isEmpty) {
        setState(() => _geocoding = false);
        _snack('Could not find this address on the map. Try a more specific address.',
            isError: true);
        return;
      }

      final lat = locations.first.latitude;
      final lng = locations.first.longitude;

      await _dataService.saveHomeAddress(addr, lat, lng);

      setState(() {
        _savedAddress = addr;
        _savedLat     = lat;
        _savedLng     = lng;
        _addressSaved = true;
        _geocoding    = false;
      });

      _snack('Home address saved and located on the map!', isError: false);
    } catch (e) {
      setState(() => _geocoding = false);
      _snack('Could not locate this address. Please check the spelling and try again.',
          isError: true);
    }
  }

  Future<void> _clearAddress() async {
    await _dataService.deleteHomeAddress();
    _addressCtrl.clear();
    setState(() {
      _savedAddress = '';
      _savedLat     = null;
      _savedLng     = null;
      _addressSaved = false;
    });
    _snack('Home address removed.', isError: false);
  }

  void _snack(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 18)),
        backgroundColor: isError ? AppTheme.danger : AppTheme.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── NEW: open Android Default Home App settings directly ─────────────────
  Future<void> _openDefaultAppsSettings() async {
    try {
      if (OpenSettingsPlus.shared is OpenSettingsPlusAndroid) {
        final settings = OpenSettingsPlus.shared as OpenSettingsPlusAndroid;
        settings.home();
      } else {
        if (mounted) {
          _snack('This feature is only available on Android devices.',
              isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        _snack(
            'Could not open Settings automatically. Please open Settings manually.',
            isError: true);
      }
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text('myProfile'.tr()),
        backgroundColor: AppTheme.primary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── User info card ──────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.accent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white.withOpacity(0.25),
                          child: Text(
                            _user?.fullName.isNotEmpty == true
                                ? _user!.fullName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _user?.fullName ?? 'User',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _user?.email ?? '',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Home address section ────────────────────────────────
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'myHomeAddress'.tr(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'homeAddressDesc'.tr(),
                      style: const TextStyle(fontSize: 17, color: Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Address text field
                  TextField(
                    controller: _addressCtrl,
                    style: const TextStyle(fontSize: 20),
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: _savedAddress.isNotEmpty
                          ? _savedAddress
                          : 'addressHint'.tr(),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 46),
                        child: Icon(Icons.location_on_rounded,
                            color: AppTheme.primary, size: 30),
                      ),
                      suffixIcon: _addressCtrl.text.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 46),
                              child: IconButton(
                                icon: const Icon(Icons.clear, size: 26),
                                onPressed: () {
                                  _addressCtrl.clear();
                                  setState(() => _addressSaved = false);
                                },
                              ),
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() => _addressSaved = false),
                  ),

                  const SizedBox(height: 16),

                  // Save button
                  _geocoding
                      ? Container(
                          width: double.infinity,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 3),
                              ),
                              SizedBox(width: 16),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'findingMap'.tr(),
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        )
                      : BigActionButton(
                          label: _addressSaved
                              ? 'addressSaved'.tr()
                              : 'saveLocate'.tr(),
                          icon: _addressSaved
                              ? Icons.check_circle_rounded
                              : Icons.my_location_rounded,
                          color: _addressSaved
                              ? AppTheme.success
                              : AppTheme.primary,
                          onPressed: _saveAddress,
                        ),

                  // Saved coordinates chip
                  if (_addressSaved && _savedLat != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.success.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.gps_fixed_rounded,
                              color: AppTheme.success, size: 24),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'GPS: ${_savedLat!.toStringAsFixed(5)}, ${_savedLng!.toStringAsFixed(5)}',
                              style: const TextStyle(
                                  fontSize: 16, color: AppTheme.success),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_addressSaved) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: const BorderSide(
                              color: AppTheme.danger, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 26),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('removeAddress'.tr(),
                              style: const TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w600)),
                        ),
                        onPressed: _clearAddress,
                      ),
                    ),
                  ],

                  // ── Language Settings section ─────────────────────────
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'appLanguage'.tr(),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.language_rounded, size: 26),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'changeLanguage'.tr(),
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                        ),
                      ),
                      onPressed: _showLanguageDialog,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Default Home Screen section ─────────────────────────
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'homeScreenSettings'.tr(),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A1A2E), Color(0xFF252550)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: const Color(0xFF4A90D9).withOpacity(0.5),
                          width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title row
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xFF4A90D9).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.home_rounded,
                                color: Color(0xFF4A90D9), size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('easyHelperHome'.tr(),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                      'easyHelperHomeDesc'.tr(),
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.white60,
                                          height: 1.4)),
                                ),
                              ],
                            ),
                          ),
                        ]),

                        const SizedBox(height: 16),

                        // ── NEW: Open Settings button ─────────────────────
                        // Tapping this jumps directly to the Android
                        // Default Apps → Home App settings page.
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A90D9),
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              minimumSize: const Size(0, 62),
                            ),
                            icon: const Icon(Icons.open_in_new_rounded,
                                size: 26),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('openSettings'.tr(),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                            ),
                            onPressed: _openDefaultAppsSettings,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Secondary: show the step-by-step guide
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF9DB8D9),
                              side: const BorderSide(
                                  color: Color(0xFF4A90D9), width: 1),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              minimumSize: const Size(0, 54),
                            ),
                            icon: const Icon(Icons.help_outline_rounded,
                                size: 22),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('howToEnable'.tr(),
                                  style: const TextStyle(fontSize: 16)),
                            ),
                            onPressed: _showHomeSetupDialog,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Info box ────────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: Colors.blue.shade100, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb_rounded,
                                color: Colors.amber, size: 26),
                            const SizedBox(width: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'howItWorks'.tr(),
                                style: const TextStyle(
                                    fontSize: 19, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          '${'howItWorksDesc1'.tr()}\n'
                          '${'howItWorksDesc2'.tr()}\n'
                          '${'howItWorksDesc3'.tr()}',
                          style: const TextStyle(fontSize: 17, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  // ── Language Setup dialog ───────────────────────────────────────────────
  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('appLanguage'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English', style: TextStyle(fontSize: 20)),
              onTap: () {
                context.setLocale(const Locale('en'));
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('中文 (Chinese)', style: TextStyle(fontSize: 20)),
              onTap: () {
                context.setLocale(const Locale('zh'));
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Bahasa Melayu', style: TextStyle(fontSize: 20)),
              onTap: () {
                context.setLocale(const Locale('ms'));
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('தமிழ் (Tamil)', style: TextStyle(fontSize: 20)),
              onTap: () {
                context.setLocale(const Locale('ta'));
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Step-by-step dialog (unchanged, kept for reference) ──────────────────
  void _showHomeSetupDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.home_rounded, color: Color(0xFF4A90D9), size: 28),
          SizedBox(width: 10),
          Expanded(
            child: Text('Set as Default Home',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Follow these 3 easy steps:',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            const _StepRow(step: '1', text: 'Tap "Open Default App Settings" above'),
            const SizedBox(height: 10),
            const _StepRow(step: '2', text: 'Find "Home App" or "Launcher" and tap it'),
            const SizedBox(height: 10),
            const _StepRow(step: '3', text: 'Choose "Easy Helper" from the list'),
            const SizedBox(height: 14),
            const Text(
                'Alternative: Press the Home button → choose Easy Helper → tap "Always"',
                style:
                    TextStyle(color: Colors.white54, fontSize: 13, height: 1.5)),
          ],
        ),
        actions: [
          // Open Settings from inside the dialog too
          TextButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _openDefaultAppsSettings();
            },
            icon: const Icon(Icons.open_in_new_rounded,
                color: Color(0xFF4A90D9), size: 20),
            label: const Text('Open Settings',
                style: TextStyle(
                    color: Color(0xFF4A90D9),
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!',
                style: TextStyle(
                    color: Colors.white54,
                    fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

// ─── Step row widget ──────────────────────────────────────────────────────────
class _StepRow extends StatelessWidget {
  final String step, text;
  const _StepRow({required this.step, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
                color: Color(0xFF4A90D9), shape: BoxShape.circle),
            child: Center(
                child: Text(step,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.3)),
            ),
          ),
        ],
      );
}
