import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirestoreRealtimeScreen extends StatefulWidget {
  const FirestoreRealtimeScreen({super.key});

  @override
  State<FirestoreRealtimeScreen> createState() =>
      _FirestoreRealtimeScreenState();
}

class _FirestoreRealtimeScreenState extends State<FirestoreRealtimeScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  late final String _userEmail;

  @override
  void initState() {
    super.initState();
    _userEmail =
        FirebaseAuth.instance.currentUser?.email ?? 'usuário@anônimo.com';
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    // Limpa o campo de texto *antes* de enviar
    _textController.clear();
    // Rola para o final
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );

    await FirebaseFirestore.instance.collection('chat_demo_1').add({
      'text': text,
      'sender': _userEmail,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo Chat Realtime')),
      body: Column(
        children: [
          // --- Lista de Mensagens ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chat_demo_1')
                  .orderBy('timestamp', descending: true)
                  .limit(50) // Limita a 50 mensagens para performance
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text('Nenhuma mensagem. Seja o primeiro!'));
                }

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  controller: _scrollController,
                  reverse: true, // Começa do final (padrão de chat)
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final isMe = data['sender'] == _userEmail;

                    // Ponto da Demo 5: Verifica se está pendente
                    final isPending = docs[index].metadata.hasPendingWrites;

                    return _ChatMessageBubble(
                      text: data['text'] ?? '',
                      sender: data['sender'] ?? 'Anônimo',
                      isMe: isMe,
                      isPending: isPending,
                    );
                  },
                );
              },
            ),
          ),
          // --- Campo de Envio de Mensagem ---
          _buildMessageInput(),
        ],
      ),
    );
  }

  // Widget para o campo de texto e botão de enviar
  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: 'Digite sua mensagem...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onFieldSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: _sendMessage,
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget para a "bolha" de chat
class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({
    required this.text,
    required this.sender,
    required this.isMe,
    required this.isPending,
  });

  final String text;
  final String sender;
  final bool isMe;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Nome do remetente (se não for você)
          if (!isMe)
            Text(
              sender.split('@').first, // Mostra só o nome antes do @
              style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey),
            ),

          // Bolha da mensagem
          Card(
            elevation: 1,
            color: isMe ? theme.primaryColor : theme.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft:
                    isMe ? const Radius.circular(16) : const Radius.circular(0),
                bottomRight:
                    isMe ? const Radius.circular(0) : const Radius.circular(16),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: isMe
                          ? Colors.white
                          : theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  // Status de "Enviando..."
                  if (isPending) ...[
                    const SizedBox(height: 4),
                    Icon(
                      Icons.watch_later_outlined,
                      size: 14,
                      color: isMe ? Colors.white70 : Colors.grey,
                    ),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
