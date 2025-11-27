import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? 'Usuário';

    return Scaffold(
      appBar: AppBar(
        title: const Text('BaaS Showcase - Menu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bem-vindo(a), $userEmail!',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _DemoButton(
              title: 'Demo 1: Chat (Realtime)',
              subtitle: 'Firestore: Mensagens instantâneas.',
              onPressed: () => context.go('/home/demo-firestore-realtime'),
            ),
            _DemoButton(
              title: 'Demo 2: Supabase (SQL Básico)',
              subtitle: 'SQL: Busca simples de perfis (da demo antiga).',
              onPressed: () => context.go('/home/demo-supabase-sql'),
            ),
            _DemoButton(
              title: 'Demo 3: Supabase (Storage)',
              subtitle: 'Upload de arquivos com RLS.',
              onPressed: () => context.go('/home/demo-supabase-storage'),
            ),
            _DemoButton(
              title: 'Demo 4: API Custom (Node.js)',
              subtitle: 'O jeito "tradicional" (HTTP + Servidor).',
              onPressed: () => context.go('/home/demo-custom-api'),
            ),
            _DemoButton(
              title: 'Demo 5: Chat (Offline)',
              subtitle: 'Firestore: Persistência "Offline-first".',
              onPressed: () => context.go('/home/demo-firestore-offline'),
            ),
            // ------------------------------------
            // BOTÃO PARA A NOVA TELA (DEMO 6)
            _DemoButton(
              title: 'Demo 6: To-Do List (Supabase RLS)',
              subtitle: 'SQL: Tarefas individuais por usuário.',
              onPressed: () => context.go('/home/demo-supabase-todo-rls'),
            ),
            // ------------------------------------
          ],
        ),
      ),
    );
  }
}

// Widget auxiliar (sem alterações)
class _DemoButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  const _DemoButton({
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onPressed,
      ),
    );
  }
}
