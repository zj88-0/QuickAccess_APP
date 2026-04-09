import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../app_theme.dart';
import '../../models/contact.dart';
import '../../services/data_service.dart';
import '../../services/url_service.dart';
import '../../widgets/big_action_button.dart';

class WhatsAppScreen extends StatefulWidget {
  const WhatsAppScreen({super.key});

  @override
  State<WhatsAppScreen> createState() => _WhatsAppScreenState();
}

class _WhatsAppScreenState extends State<WhatsAppScreen> {
  final DataService _dataService = DataService();
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final contacts = await _dataService.getContacts();
    setState(() {
      _contacts = contacts;
      _loading = false;
    });
  }

  void _showAddEditDialog({Contact? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phoneNumber ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null ? 'addContact'.tr() : 'editContact'.tr(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(
                labelText: 'nameLbl'.tr(),
                prefixIcon: const Icon(Icons.person, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneCtrl,
              style: const TextStyle(fontSize: 20),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'phoneNumHint'.tr(),
                hintText: 'e.g. 6591234567',
                prefixIcon: const Icon(Icons.phone, size: 28),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.all(16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr(), style: const TextStyle(fontSize: 20)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.whatsapp,
              foregroundColor: Colors.white,
              minimumSize: const Size(120, 52),
            ),
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final phone = phoneCtrl.text.trim();
              if (name.isEmpty || phone.isEmpty) return;
              if (existing == null) {
                await _dataService.addContact(Contact(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  phoneNumber: phone,
                ));
              } else {
                await _dataService.updateContact(
                    existing.copyWith(name: name, phoneNumber: phone));
              }
              if (ctx.mounted) Navigator.pop(ctx);
              _loadContacts();
            },
            child: Text(
              existing == null ? 'saveBtn'.tr() : 'updateBtn'.tr(),
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Contact contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('deleteContact'.tr(), style: const TextStyle(fontSize: 22)),
        content: Text(
          'removeContactQ'.tr(namedArgs: {'name': contact.name}),
          style: const TextStyle(fontSize: 19),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr(), style: const TextStyle(fontSize: 20)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await _dataService.deleteContact(contact.id);
              if (ctx.mounted) Navigator.pop(ctx);
              _loadContacts();
            },
            child: Text('deleteBtn'.tr(), style: const TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 18))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text('whatsapp'.tr()),
        backgroundColor: AppTheme.whatsapp,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'myContacts'.tr(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'waInstruction'.tr(),
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),

                  if (_contacts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.person_add_alt,
                              size: 50, color: Colors.grey),
                          const SizedBox(height: 10),
                          Text(
                            'noContacts'.tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _contacts.length,
                        itemBuilder: (_, i) => _ContactCard(
                          contact: _contacts[i],
                          onMessage: () async {
                            final ok = await UrlService.openWhatsAppChat(
                                _contacts[i].phoneNumber);
                            if (!ok) _snack('errorWa'.tr());
                          },
                          onWhatsAppCall: () async {
                            final ok = await UrlService.whatsappVoiceCall(
                                _contacts[i].phoneNumber);
                            if (!ok) _snack('errorWaCall'.tr());
                          },
                          onPhoneCall: () async {
                            final ok = await UrlService.callNumber(
                                _contacts[i].phoneNumber);
                            if (!ok) _snack('errorPhone'.tr());
                          },
                          onEdit: () =>
                              _showAddEditDialog(existing: _contacts[i]),
                          onDelete: () => _confirmDelete(_contacts[i]),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),
                  BigActionButton(
                    label: 'addContact'.tr(),
                    icon: Icons.person_add_rounded,
                    color: AppTheme.whatsapp,
                    onPressed: () => _showAddEditDialog(),
                  ),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Contact Card — 3 action buttons
// ─────────────────────────────────────────────────────────────────────────────

class _ContactCard extends StatelessWidget {
  final Contact contact;
  final VoidCallback onMessage;
  final VoidCallback onWhatsAppCall;
  final VoidCallback onPhoneCall;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ContactCard({
    required this.contact,
    required this.onMessage,
    required this.onWhatsAppCall,
    required this.onPhoneCall,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar + name + edit/delete
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.whatsapp.withOpacity(0.15),
                  radius: 26,
                  child: Text(
                    contact.name.isNotEmpty
                        ? contact.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.whatsapp,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.name,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      Text(contact.phoneNumber,
                          style: TextStyle(
                              fontSize: 17, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 26, color: AppTheme.accent),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 26, color: AppTheme.danger),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Row 1 – Message + WhatsApp Call (Wi-Fi)
            Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    label: 'messageBtn'.tr(),
                    icon: Icons.chat_rounded,
                    color: AppTheme.whatsapp,
                    onPressed: onMessage,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionBtn(
                    label: 'waCallBtn'.tr(),
                    icon: Icons.wifi_calling_3_rounded,
                    color: const Color(0xFF00897B),
                    onPressed: onWhatsAppCall,
                    badge: 'Wi-Fi',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Row 2 – Phone call (full width)
            _ActionBtn(
              label: 'phoneCallBtn'.tr(),
              icon: Icons.call_rounded,
              color: AppTheme.danger,
              onPressed: onPhoneCall,
              fullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String? badge;
  final bool fullWidth;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.badge,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final btn = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: Size(fullWidth ? double.infinity : 0, 58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 26),
      label: badge != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(badge!,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            )
          : Text(label,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      onPressed: onPressed,
    );
    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}
