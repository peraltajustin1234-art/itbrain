import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// A simple chat for one match. Messages live in matches/{id}/messages.
class ChatSheet extends StatefulWidget {
  final String matchId;
  final String myName;
  const ChatSheet({super.key, required this.matchId, required this.myName});

  @override
  State<ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<ChatSheet> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  int _lastCount = 0;
  final _me = FirebaseAuth.instance.currentUser!.uid;

    CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore
      .instance
      .collection('matches')
      .doc(widget.matchId)
      .collection('messages');

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? messageText]) async {
    final t = (messageText ?? _text.text).trim();
    if (t.isEmpty) return;
    if (messageText == null) {
      _text.clear();
    }
    await _col.add({
      'uid': _me,
      'name': widget.myName,
      'text': t,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  String? _formatTime(dynamic createdAt) {
    if (createdAt == null || createdAt is! Timestamp) return null;
    final date = createdAt.toDate();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: 480,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Color(0x145A9FE8),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFC1C7D2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Match chat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF131C26),
                ),
              ),
            ),
            Expanded(
                            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _col.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final now = DateTime.now().millisecondsSinceEpoch;
                                    int ms(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                      (d.data()['createdAt'] as Timestamp?)
                          ?.millisecondsSinceEpoch ??
                      now;
                  final docs = snapshot.data!.docs.toList()
                    ..sort((a, b) => ms(a).compareTo(ms(b))); // oldest first
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'Say hi to your opponent!',
                        style: TextStyle(color: Color(0xFF717782)),
                      ),
                    );
                  }
                  if (docs.length != _lastCount) {
                    _lastCount = docs.length;
                    // After the new message is drawn, scroll to the bottom.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scroll.hasClients) {
                        _scroll.animateTo(
                          _scroll.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    });
                  }
                  return ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      for (final d in docs)
                        (() {
                          final isMe = d.data()['uid'] == _me;
                          final timeStr = _formatTime(d.data()['createdAt']);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    isMe ? 'You' : '${d.data()['name']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isMe
                                          ? const Color(0xFF0061A4)
                                          : const Color(0xFF131C26),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isMe
                                        ? const Color(0xFFD6E6FF)
                                        : const Color(0xFFEEF4FF),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0A5A9FE8),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '${d.data()['text']}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFF131C26),
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                if (timeStr != null) ...[
                                  const SizedBox(height: 2),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Text(
                                      timeStr,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF717782),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        })(),
                    ],
                  );
                },
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  _buildQuickReplyChip('🔥 Bring it on!'),
                  const SizedBox(width: 8),
                  _buildQuickReplyChip('🤝 Well played'),
                  const SizedBox(width: 8),
                  _buildQuickReplyChip('⏱️ Down to the wire'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF4FF),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _text,
                        onSubmitted: (_) => _send(),
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF131C26),
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                            color: Color(0xFF717782),
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: const Color(0xFF131C26),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, size: 20),
                      color: Colors.white,
                      onPressed: () => _send(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickReplyChip(String text) {
    return InkWell(
      onTap: () => _send(text),
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF4FF),
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF131C26),
          ),
        ),
      ),
    );
  }
}