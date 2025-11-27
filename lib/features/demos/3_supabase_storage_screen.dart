import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sup;

class SupabaseStorageScreen extends StatefulWidget {
  const SupabaseStorageScreen({super.key});
  @override
  State<SupabaseStorageScreen> createState() => _SupabaseStorageScreenState();
}

class _SupabaseStorageScreenState extends State<SupabaseStorageScreen> {
  final supabase = sup.Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();
  String? _publicUrl;
  bool _isLoading = false;
  String _message = 'Selecione uma imagem para fazer upload.';

  Future<void> _pickAndUploadImage() async {
    setState(() {
      _isLoading = true;
      _message = '';
      _publicUrl = null;
    });
    try {
      // 1. Selecionar imagem
      final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery, imageQuality: 50);
      if (image == null) {
        setState(() {
          _isLoading = false;
          _message = 'Nenhuma imagem selecionada.';
        });
        return;
      }

      final file = File(image.path);
      final fileExt = image.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = 'public/$fileName'; // 'public' ou qualquer pasta

      // 2. Fazer Upload
      // Ponto de Demonstração (Storage RLS):
      // Esta chamada falhará até a Política "INSERT" ser criada no bucket.
      await supabase.storage.from('uploads').upload(
            filePath,
            file,
          );

      // 3. Obter URL Pública
      final url = supabase.storage.from('uploads').getPublicUrl(filePath);

      setState(() {
        _publicUrl = url;
        _message = 'Upload com sucesso!';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _message =
            '⚠️ FALHA NO UPLOAD ⚠️\n\nIsso é esperado! Verifique se você criou o "bucket" chamado "uploads" e se configurou uma Política de "INSERT" (ex: para a role "anon") no painel do Supabase.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo Supabase Storage')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading) const Center(child: CircularProgressIndicator()),
              if (_message.isNotEmpty)
                Card(
                  color: _message.startsWith('⚠️')
                      ? Colors.red.shade900
                      : Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(_message, textAlign: TextAlign.center),
                  ),
                ),
              const SizedBox(height: 20),
              if (_publicUrl != null) ...[
                Text('Imagem enviada:',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _publicUrl!,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.error, size: 50),
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                  ),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickAndUploadImage,
                child: const Text('Selecionar Imagem e Fazer Upload'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
