import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthController {
   // Coloque o seu IPV4 aqui, basicamente é aonde esta o arquivo php :)
  static const String baseUrl = 'http://SEU_IP_LOCAL/api';

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Faz POST no login.php e devolve o JSON decodificado (ex: {'sucesso': true/false, 'campo': '...', 'mensagem': '...'})
  Future<Map<String, dynamic>> login() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: {
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        return {'sucesso': false, 'mensagem': 'Erro no servidor (${response.statusCode})'};
      }
    } catch (e) {
        print('ERRO DE CONEXAO: $e');
        return {'sucesso': false, 'mensagem': 'Erro: $e'};
    }
  }

  // Faz POST no cadastro.php enviando name, email e password
  Future<Map<String, dynamic>> register() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Register.php'),
        body: {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        return {'sucesso': false, 'mensagem': 'Erro no servidor (${response.statusCode})'};
      }
    } catch (e) {
      return {'sucesso': false, 'mensagem': 'Sem conexão com o servidor PHP'};
    }
  }

  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
  }
}
