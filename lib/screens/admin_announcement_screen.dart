import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../theme/app_colors.dart';
import 'admin_widgets.dart';

/// Write the message that shows at the top of every player's lobby.
class AdminAnnouncementScreen extends StatefulWidget {
  const AdminAnnouncementScreen({super.key});

  @override
  State<AdminAnnouncementScreen> createState() =>
      _AdminAnnouncementScreenState();
}

class _AdminAnnouncementScreenState extends State<AdminAnnouncementScreen> {
  final TextEditingController _text = TextEditingController();
  bool _enabled = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc('announcement')
          .get();
      if (!mounted) return;
      final data = doc.data();
      if (data != null) {
        _text.text = '${data['text'] ?? ''}';
        _enabled = data['enabled'] == true;
      }
    } catch (_) {
      // Start with an empty form if it cannot be loaded.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await AdminService.saveAnnouncement(_text.text, _enabled);
      messenger.showSnackBar(
        const SnackBar(content: Text('Announcement saved')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Check your connection.')),
      );
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _clear() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await AdminService.clearAnnouncement();
      _text.clear();
      _enabled = false;
      messenger.showSnackBar(
        const SnackBar(content: Text('Announcement cleared')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not clear. Check your connection.')),
      );
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = _text.text.trim();
    final canSave = text.isNotEmpty && _text.text.length <= 140 && !_saving;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Announcement')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _text,
                  maxLength: 140,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'For example: Maintenance tonight at 8 PM',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show to players'),
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Preview',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                if (text.isEmpty)
                  const Text(
                    'Type a message to see the preview.',
                    style: TextStyle(color: AppColors.gray),
                  )
                else
                  AnnouncementBanner(text: text),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: canSave ? _save : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(_saving ? 'Saving...' : 'Save announcement'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _saving ? null : _clear,
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Clear announcement'),
                ),
              ],
            ),
    );
  }
}
