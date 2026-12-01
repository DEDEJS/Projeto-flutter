import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import 'dashboard_view.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _authController = AuthController();

  String? _erroEmail;
  String? _erroSenha;
  bool _carregando = false;

  Future<void> _enviarLogin() async {
    setState(() {
      _erroEmail = null;
      _erroSenha = null;
      _carregando = true;
    });

    final resposta = await _authController.login();

    if (!mounted) return;

    setState(() => _carregando = false);

    if (resposta['sucesso'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardView()),
      );
    } else {
      final erros = resposta['erros'];
      if (erros is Map) {
        setState(() {
          _erroEmail = erros['email']?.toString();
          _erroSenha = erros['senha']?.toString();
        });
      } else {
        // Mostra na barra inferior se vier mensagem fora do mapa 'erros' (ex: erro de rede ou JSON antigo)
        final msg = resposta['mensagem']?.toString() ?? resposta.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    }
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrar'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RegisterView()),
              );
            },
            child: const Text('Criar conta', style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.garage, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 16),
              const Text('friends car map', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: _authController.emailController,
                onChanged: (_) {
                  if (_erroEmail != null) setState(() => _erroEmail = null);
                },
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  border: const OutlineInputBorder(),
                  errorText: _erroEmail,
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _authController.passwordController,
                onChanged: (_) {
                  if (_erroSenha != null) setState(() => _erroSenha = null);
                },
                decoration: InputDecoration(
                  labelText: 'Senha',
                  border: const OutlineInputBorder(),
                  errorText: _erroSenha,
                ),
                obscureText: true,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                  onPressed: _carregando ? null : _enviarLogin,
                  child: _carregando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Entrar', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
