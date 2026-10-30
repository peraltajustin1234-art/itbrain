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
  final _me = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore
      .instance
      .collection('matches')
      .doc(widget.matchId)
      .collection('messages');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    _text.clear();
    await _col.add({
      'uid': _me,
      'name': widget.myName,
      'text': t,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: 420,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Match chat',
                  style: Theme.of(context).textTheme.titleMedium),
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
                    return const Center(child: Text('Say hi to your opponent!'));
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final d in docs)
                        Align(
                          alignment: d.data()['uid'] == _me
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: d.data()['uid'] == _me
                                  ? scheme.primaryContainer
                                  : scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${d.data()['name']}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                                Text('${d.data()['text']}'),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send), onPressed: _send),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}