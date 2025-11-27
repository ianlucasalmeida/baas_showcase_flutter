import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sup;

class SupabaseSqlScreen extends StatefulWidget {
  const SupabaseSqlScreen({super.key});
  @override
  State<SupabaseSqlScreen> createState() => _SupabaseSqlScreenState();
}

class _SupabaseSqlScreenState extends State<SupabaseSqlScreen> {
  final supabase = sup.Supabase.instance.client;
  List<dynamic> _profiles = [];
  bool _isLoading = false;
  String _message = 'Clique nos botões para testar.';

  // 1. Simula a criação de um usuário no Supabase
  Future<void> _syncAuth() async {
    setState(() {
      _isLoading = true;
      _message = 'Sincronizando...';
    });
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null || firebaseUser.email == null) {
        throw Exception('Usuário Firebase não encontrado.');
      }

      // Desloga qualquer usuário antigo do Supabase (para a demo)
      await supabase.auth.signOut();

      // Usa uma senha fake, pois o Firebase já lidou com a autenticação real
      final authResponse = await supabase.auth.signUp(
        email: firebaseUser.email!,
        password: 'password123456', // Senha irrelevante para a demo
      );

      if (authResponse.user != null) {
        setState(() {
          _message =
              'Usuário sincado no Supabase Auth. O Trigger SQL deve ter criado o perfil na tabela "profiles".';
        });
      } else {
        throw Exception('Usuário já existe ou falha na criação.');
      }
    } catch (e) {
      setState(() {
        _message = 'Erro ao sincar: ${e.toString()}';
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  // 2. Busca dados da tabela 'profiles'
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _message = '';
      _profiles = [];
    });
    try {
      // Ponto de Demonstração (RLS):
      // Esta chamada falhará até que a Política RLS "FOR SELECT" seja criada.
      final data = await supabase.from('profiles').select('id, email');
      setState(() {
        _profiles = data;
        _message = 'Dados buscados com sucesso!';
      });
    } catch (e) {
      setState(() {
        _message =
            '⚠️ FALHA AO BUSCAR DADOS ⚠️\n\nIsso é esperado! Verifique se você criou a tabela "profiles" e ativou a Política RLS (Row Level Security) "FOR SELECT" no painel do Supabase.';
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo Supabase SQL + RLS')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _syncAuth,
              child: const Text('1. Sincronizar Auth (Ativar Trigger)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchData,
              child: const Text('2. Buscar Dados (Testar RLS)'),
            ),
            const SizedBox(height: 24),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_message.isNotEmpty)
              Card(
                color: _message.startsWith('⚠️')
                    ? Colors.red.shade900
                    : Theme.of(context).cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(_message),
                ),
              ),
            const SizedBox(height: 16),
            const Text('Resultados:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: _profiles.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_profiles[index]['email'].toString()),
                    subtitle: Text("ID: ${_profiles[index]['id']}"),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
