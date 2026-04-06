import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../services/data_service.dart';
import '../../services/url_service.dart';
import '../../widgets/big_action_button.dart';
import '../profile/profile_screen.dart';

class GrabScreen extends StatefulWidget {
  const GrabScreen({super.key});

  @override
  State<GrabScreen> createState() => _GrabScreenState();
}

class _GrabScreenState extends State<GrabScreen> {
  final DataService _dataService = DataService();

  String _address = '';
  double? _lat;
  double? _lng;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final addr = await _dataService.getHomeAddress();
    final lat  = await _dataService.getHomeLat();
    final lng  = await _dataService.getHomeLng();
    if (mounted) {
      setState(() {
        _address = addr;
        _lat = lat;
        _lng = lng;
        _loading = false;
      });
    }
  }

  Future<void> _openGrab() async {
    if (_address.isEmpty || _lat == null || _lng == null) {
      _snack('Please set your home address in your Profile first.');
      return;
    }
    final ok = await UrlService.openGrabWithCoords(_lat!, _lng!, _address);
    if (!ok && mounted) {
      _snack('Could not open Grab. Please make sure it is installed.');
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 18))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAddress = _address.isNotEmpty && _lat != null && _lng != null;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Grab'),
        backgroundColor: AppTheme.grab,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.grab.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppTheme.grab.withOpacity(0.3), width: 1.5),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: AppTheme.grab, size: 38),
                        SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Your home address is set in your Profile.\nTap the button below to open Grab.',
                            style: TextStyle(fontSize: 18, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Home address display
                  const Text(
                    'Destination',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: hasAddress
                            ? AppTheme.grab.withOpacity(0.4)
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.home_rounded,
                          color: hasAddress ? AppTheme.grab : Colors.grey,
                          size: 36,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: hasAddress
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _address,
                                      style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Lat: ${_lat!.toStringAsFixed(5)}, Lng: ${_lng!.toStringAsFixed(5)}',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade500),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'No home address set yet.\nGo to Profile to add one.',
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                      height: 1.5),
                                ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Go to Profile button if no address
                  if (!hasAddress)
                    BigActionButton(
                      label: 'Set Home Address in Profile',
                      icon: Icons.person_rounded,
                      color: AppTheme.primary,
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProfileScreen()),
                        );
                        _loadAddress(); // refresh after returning
                      },
                    ),

                  const Spacer(),

                  const Text(
                    'Pickup: Your Current Location\nDrop-off: Your Home Address',
                    style: TextStyle(
                        fontSize: 17,
                        color: Colors.black54,
                        height: 1.6),
                  ),

                  const SizedBox(height: 16),

                  // Open Grab button
                  BigActionButton(
                    label: hasAddress
                        ? 'Open Grab — Go Home'
                        : 'Set Address First',
                    icon: Icons.directions_car_rounded,
                    color: hasAddress ? AppTheme.grab : Colors.grey,
                    height: 90,
                    onPressed: hasAddress ? _openGrab : () {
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
