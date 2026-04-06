import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../services/data_service.dart';
import '../../services/url_service.dart';
import '../../widgets/big_action_button.dart';
import '../profile/profile_screen.dart';

class GoogleHomeScreen extends StatefulWidget {
  const GoogleHomeScreen({super.key});

  @override
  State<GoogleHomeScreen> createState() => _GoogleHomeScreenState();
}

class _GoogleHomeScreenState extends State<GoogleHomeScreen> {
  final DataService _dataService = DataService();
  String _address = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final addr = await _dataService.getHomeAddress();
    if (mounted) setState(() { _address = addr; _loading = false; });
  }

  Future<void> _openDirections() async {
    if (_address.isEmpty) {
      _snack('Please set your home address in your Profile first.');
      return;
    }
    // Opens Google Maps app specifically — not a chooser
    final ok = await UrlService.openGoogleMapsDirections(_address);
    if (!ok && mounted) _snack('Could not open Google Maps.');
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 18))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAddress = _address.isNotEmpty;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Go Home'),
        backgroundColor: const Color(0xFF0F9D58),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F9D58).withOpacity(0.10),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: const Color(0xFF0F9D58).withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.home_rounded,
                            color: Color(0xFF0F9D58), size: 40),
                        SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Opens Google Maps with step-by-step directions from your current location to home.',
                            style: TextStyle(fontSize: 18, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  const Text('Home Address',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  const SizedBox(height: 12),

                  // Address display (read-only — managed from Profile)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: hasAddress
                            ? const Color(0xFF0F9D58).withOpacity(0.4)
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            color: hasAddress
                                ? const Color(0xFF0F9D58)
                                : Colors.grey,
                            size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            hasAddress
                                ? _address
                                : 'No address set yet.\nGo to Profile to add one.',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: hasAddress
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: hasAddress ? Colors.black87 : Colors.grey,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (!hasAddress)
                    BigActionButton(
                      label: 'Set Address in Profile',
                      icon: Icons.person_rounded,
                      color: AppTheme.primary,
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProfileScreen()),
                        );
                        _loadAddress();
                      },
                    ),

                  const Spacer(),

                  BigActionButton(
                    label: hasAddress
                        ? 'Open Directions in Maps'
                        : 'Set Address First',
                    icon: Icons.directions_rounded,
                    color: hasAddress
                        ? const Color(0xFF0F9D58)
                        : Colors.grey,
                    height: 90,
                    onPressed: hasAddress ? _openDirections : () {
                      _snack('Please set your home address in Profile first.');
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
    );
  }
}
