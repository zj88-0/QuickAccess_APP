import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../app_theme.dart';
import '../models/app_user.dart';
import '../services/data_service.dart';
import 'auth/login_screen.dart';
import 'whatsapp/whatsapp_screen.dart';
import 'grab/grab_screen.dart';
import 'google/google_screen.dart';
import 'profile/profile_screen.dart';
import 'launcher/launcher_screen.dart';
import 'youtube/youtube_screen.dart'; // NEW

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DataService _dataService = DataService();
  AppUser? _user;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _dataService.getLoggedInUser();
    if (mounted) setState(() => _user = user);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('signOut'.tr(),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        content: Text('signOutConfirm'.tr(),
            style: const TextStyle(fontSize: 20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr(), style: const TextStyle(fontSize: 20)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('signOut'.tr(), style: const TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _dataService.logoutUser();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(_selectedTab == 0 ? 'easyHelper'.tr() : 'myProfile'.tr()),
        backgroundColor: AppTheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, size: 28),
            tooltip: 'signOut'.tr(),
            onPressed: _logout,
          ),
        ],
      ),
      body: _selectedTab == 0 ? _buildHome() : const ProfileScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (i) => setState(() => _selectedTab = i),
        selectedFontSize: 18,
        unselectedFontSize: 16,
        iconSize: 32,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: 'home'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_rounded),
            label: 'profile'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    final greeting = _getGreeting();
    final name = _user?.fullName.split(' ').first ?? 'friend'.tr();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── All My Apps launcher banner ──────────────────────────────
            _LauncherBanner(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LauncherScreen()),
              ),
            ),
            const SizedBox(height: 20),

            // ── Greeting card ────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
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
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.waving_hand, color: Colors.amber, size: 44),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$greeting, $name!',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'whatToDo'.tr(),
                      style: const TextStyle(fontSize: 18, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── WhatsApp ─────────────────────────────────────────────────
            _HomeButton(
              label: 'whatsapp'.tr(),
              subtitle: 'whatsappDesc'.tr(),
              icon: Icons.chat_bubble_rounded,
              color: AppTheme.whatsapp,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const WhatsAppScreen())),
            ),
            const SizedBox(height: 18),

            // ── Grab ─────────────────────────────────────────────────────
            _HomeButton(
              label: 'grab'.tr(),
              subtitle: 'grabDesc'.tr(),
              icon: Icons.directions_car_rounded,
              color: AppTheme.grab,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const GrabScreen())),
            ),
            const SizedBox(height: 18),

            // ── Google ───────────────────────────────────────────────────
            _HomeButton(
              label: 'google'.tr(),
              subtitle: 'googleDesc'.tr(),
              icon: Icons.search_rounded,
              color: AppTheme.google,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const GoogleScreen())),
            ),
            const SizedBox(height: 18),

            // ── YouTube (NEW) ─────────────────────────────────────────────
            _HomeButton(
              label: 'youtube'.tr(),
              subtitle: 'youtubeDesc'.tr(),
              icon: Icons.play_circle_fill_rounded,
              color: const Color(0xFFFF0000),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const YoutubeScreen())),
            ),

            const SizedBox(height: 24),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'easyAccess'.tr(),
                style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'goodMorning'.tr();
    if (hour < 17) return 'goodAfternoon'.tr();
    return 'goodEvening'.tr();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Launcher Banner
// ─────────────────────────────────────────────────────────────────────────────

class _LauncherBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _LauncherBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF4A90D9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4A90D9).withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A90D9).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.apps_rounded,
                    color: Color(0xFF4A90D9), size: 34),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text('allMyApps'.tr(),
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text('allMyAppsDesc'.tr(),
                          style:
                              const TextStyle(fontSize: 15, color: Color(0xFF9DB8D9))),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF4A90D9), size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _HomeButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HomeButton({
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
      borderRadius: BorderRadius.circular(20),
      elevation: 5,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        splashColor: Colors.white24,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 24),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 38),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(label,
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(subtitle,
                          style: TextStyle(
                              fontSize: 17,
                              color: Colors.white.withOpacity(0.85))),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white.withOpacity(0.7), size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
