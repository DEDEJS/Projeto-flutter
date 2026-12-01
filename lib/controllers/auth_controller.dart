import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Variáveis globais que funcionam como a $_SESSION do PHP no app
int? usuarioLogadoId;
String? usuarioLogadoNome;

class AuthController {
  //  static const String baseUrl = 'http://localhost/projects/api';
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Faz POST no login.php e guarda o usuário logado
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
        final dados = jsonDecode(response.body) as Map<String, dynamic>;
        if (dados['sucesso'] == true && dados['usuario'] != null) {
          usuarioLogadoId = int.tryParse(dados['usuario']['id'].toString());
          usuarioLogadoNome = dados['usuario']['nome']?.toString();
        }
        return dados;
      } else {
        return {'sucesso': false, 'mensagem': 'Erro no servidor (${response.statusCode})'};
      }
    } catch (e) {
      print('ERRO DE CONEXAO: $e');
      return {'sucesso': false, 'mensagem': 'Erro: $e'};
    }
  }

  // Faz POST no Register.php e guarda o usuário logado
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
        final dados = jsonDecode(response.body) as Map<String, dynamic>;
        if (dados['sucesso'] == true && dados['usuario'] != null) {
          usuarioLogadoId = int.tryParse(dados['usuario']['id'].toString());
          usuarioLogadoNome = dados['usuario']['nome']?.toString();
        }
        return dados;
      } else {
        return {'sucesso': false, 'mensagem': 'Erro no servidor (${response.statusCode})'};
      }
    } catch (e) {
       print('ERRO DE CONEXAO: $e');
      return {'sucesso': false, 'mensagem': 'Erro: $e'};    }
  }

  // Limpa os dados da sessão ao sair
  static void logout() {
    usuarioLogadoId = null;
    usuarioLogadoNome = null;
  }

  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
  }
}
