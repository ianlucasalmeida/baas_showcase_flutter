import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;

class CustomApiScreen extends StatefulWidget {
  const CustomApiScreen({super.key});
  @override
  State<CustomApiScreen> createState() => _CustomApiScreenState();
}

class _CustomApiScreenState extends State<CustomApiScreen> {
  // ⚠️ ATENÇÃO ⚠️
  // Substitua 'SEU_IP_LOCAL' pelo IP da sua máquina na rede local (ex: 192.168.1.10)
  // Emulador Android usa '10.0.2.2' para acessar o localhost do PC
  // Não use 'localhost' ou '127.0.0.1', pois o celular/emulador não entenderá.

  final String _ipHost = 'SEU_IP_LOCAL'; // Ex: '192.168.1.10'

  String get _apiUrl {
    // Emulador Android reconhece o localhost do PC por este IP especial
    if (Platform.isAndroid) {
      // Se estiver testando em Emulador Android, descomente a linha abaixo:
      // return 'http://10.0.2.2:3000/api/hello';
    }
    // Para celular físico ou Emulador iOS, use o IP da sua máquina na rede
    return 'http://$_ipHost:3000/api/hello';
  }

  String _message = 'Clique para chamar a API';
  bool _isLoading = false;

  Future<void> _callApi() async {
    if (_ipHost == 'SEU_IP_LOCAL') {
      setState(() {
        _message =
            '⚠️ ERRO DE CONFIGURAÇÃO ⚠️\n\nAbra o arquivo "lib/features/demos/4_custom_api_screen.dart" e substitua a variável "_ipHost" pelo IP da sua máquina na rede Wi-Fi.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Chamando API em $_apiUrl...';
    });

    try {
      // Timeout de 5 segundos para não esperar para sempre
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _message = 'Sucesso! ✅\n${data['message']}';
        });
      } else {
        setState(() {
          _message = 'Erro na API: ${response.statusCode}';
        });
      }
    } catch (e) {
      // Ponto de Demonstração:
      // Isso geralmente falha se o IP estiver errado, o PC e o Celular
      // não estiverem na mesma rede Wi-Fi, ou o Node.js não estiver rodando.
      setState(() {
        _message =
            '⚠️ FALHA DE CONEXÃO ⚠️\n\nVerifique 3 coisas:\n1. O servidor Node (npm start) está rodando?\n2. O IP "$_ipHost" está correto?\n3. Seu celular e PC estão na MESMA rede Wi-Fi?';
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo API Custom (Node.js)')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                onPressed: _callApi,
                child: const Text('Chamar API Node.js'),
              ),
              const SizedBox(height: 32),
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
            ],
          ),
        ),
      ),
    );
  }
}
