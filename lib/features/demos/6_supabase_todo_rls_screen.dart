import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sup;

// Esta é a nova tela (Demo 6) que não altera a Demo 2.
class SupabaseTodoRLSScreen extends StatefulWidget {
  const SupabaseTodoRLSScreen({super.key});
  @override
  State<SupabaseTodoRLSScreen> createState() => _SupabaseTodoRLSScreenState();
}

class _SupabaseTodoRLSScreenState extends State<SupabaseTodoRLSScreen> {
  final supabase = sup.Supabase.instance.client;
  final _textController = TextEditingController();
  List<dynamic> _todos = [];
  bool _isLoading = true;
  String _message = 'Carregando tarefas...';
  String? _userId;

  @override
  void initState() {
    super.initState();
    _signInAndFetchTodos();
  }

  // 1. Logar no Supabase (necessário para o RLS funcionar)
  Future<void> _signInAndFetchTodos() async {
    setState(() {
      _isLoading = true;
      _message = 'Autenticando no Supabase...';
    });
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) throw Exception('Usuário Firebase não logado');

      final userEmail = firebaseUser.email!;

      // Tenta logar no Supabase com a senha fake
      final authResponse = await supabase.auth.signInWithPassword(
        email: userEmail,
        password: 'password123456', // A senha fake que definimos
      );
      _userId = authResponse.user?.id;
    } catch (e) {
      // Se falhar (ex: não existe), faz o sign-up
      try {
        final authResponse = await supabase.auth.signUp(
          email: FirebaseAuth.instance.currentUser!.email!,
          password: 'password123456',
        );
        _userId = authResponse.user?.id;
      } catch (e) {
        // Ignora o erro se o usuário já existir
      }
    }

    if (_userId == null) {
      setState(() {
        _message = "Falha ao autenticar com o Supabase.";
        _isLoading = false;
      });
      return;
    }

    // Agora que estamos logados no Supabase, buscamos os dados
    _fetchTodos();
  }

  // 2. LER (SELECT)
  Future<void> _fetchTodos() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // Ponto de Demonstração (RLS):
      // Esta chamada SÓ VAI retornar as tarefas onde 'user_id' == auth.uid()
      final data = await supabase
          .from('todos')
          .select('id, task, is_complete')
          .order('created_at', ascending: true); // Mais antigo primeiro

      setState(() {
        _todos = data;
        _message = 'Sucesso! (Mostrando apenas suas tarefas)';
      });
    } catch (e) {
      setState(() {
        _message =
            'Falha ao buscar tarefas (Verifique o SQL e as Políticas RLS): ${e.toString()}';
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  // 3. CRIAR (INSERT)
  Future<void> _addTodo() async {
    final taskText = _textController.text.trim();
    if (taskText.isEmpty) return;
    if (_userId == null) return; // Não pode adicionar sem estar logado

    try {
      // Ponto de Demonstração (RLS):
      // A Política "INSERT" valida se o 'user_id' que estamos enviando
      // é o mesmo do usuário logado (auth.uid()).
      await supabase.from('todos').insert({
        'task': taskText,
        'user_id': _userId,
        'is_complete': false,
      });
      _textController.clear();
      _fetchTodos(); // Recarrega a lista
    } catch (e) {
      setState(() {
        _message = 'Falha ao adicionar: ${e.toString()}';
      });
    }
  }

  // 4. ATUALIZAR (UPDATE)
  Future<void> _toggleComplete(int id, bool currentState) async {
    try {
      // Ponto de Demonstração (RLS):
      // A Política "UPDATE" só permite a mudança se auth.uid() == user_id
      await supabase.from('todos').update({'is_complete': !currentState}).eq(
          'id', id); // O RLS garante que só possamos editar nossos 'id's

      _fetchTodos(); // Recarrega a lista
    } catch (e) {
      setState(() {
        _message = 'Falha ao atualizar: ${e.toString()}';
      });
    }
  }

  // 5. DELETAR (DELETE)
  Future<void> _deleteTodo(int id) async {
    try {
      // Ponto de Demonstração (RLS):
      // A Política "DELETE" só permite a exclusão se auth.uid() == user_id
      await supabase
          .from('todos')
          .delete()
          .eq('id', id); // O RLS garante que só possamos deletar nossos 'id's

      _fetchTodos(); // Recarrega a lista
    } catch (e) {
      setState(() {
        _message = 'Falha ao deletar: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo 6: To-Do RLS')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(_message),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          Expanded(
            child: ListView.builder(
              itemCount: _todos.length,
              itemBuilder: (context, index) {
                final todo = _todos[index];
                return ListTile(
                  title: Text(
                    todo['task'].toString(),
                    style: TextStyle(
                      decoration: todo['is_complete']
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: todo['is_complete'] ? Colors.grey : null,
                    ),
                  ),
                  // Botão de Check (UPDATE)
                  leading: Checkbox(
                    value: todo['is_complete'],
                    onChanged: (val) {
                      _toggleComplete(todo['id'], todo['is_complete']);
                    },
                  ),
                  // Botão de Deletar (DELETE)
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () {
                      _deleteTodo(todo['id']);
                    },
                  ),
                );
              },
            ),
          ),
          _buildTaskInput(), // Campo para adicionar nova tarefa
        ],
      ),
    );
  }

  // Widget para o campo de entrada
  Widget _buildTaskInput() {
    return Container(
      padding: const EdgeInsets.all(12.0),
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
                  hintText: 'Nova tarefa...',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onFieldSubmitted: (_) => _addTodo(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add_task),
              iconSize: 30,
              onPressed: _addTodo,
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
