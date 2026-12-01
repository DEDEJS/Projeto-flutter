import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import 'dashboard_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _authController = AuthController();

  String? _erroNome;
  String? _erroEmail;
  String? _erroSenha;
  bool _carregando = false;

  Future<void> _enviarCadastro() async {
    setState(() {
      _erroNome = null;
      _erroEmail = null;
      _erroSenha = null;
      _carregando = true;
    });

    final resposta = await _authController.register();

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
          _erroNome = erros['nome']?.toString();
          _erroEmail = erros['email']?.toString();
          _erroSenha = erros['senha']?.toString();
        });
      } else {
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
        title: const Text('Cadastro'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Já tenho conta', style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 16),
              const Text('Criar conta', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: _authController.nameController,
                onChanged: (_) {
                  if (_erroNome != null) setState(() => _erroNome = null);
                },
                decoration: InputDecoration(
                  labelText: 'Nome',
                  border: const OutlineInputBorder(),
                  errorText: _erroNome,
                ),
              ),
              const SizedBox(height: 18),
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
                  onPressed: _carregando ? null : _enviarCadastro,
                  child: _carregando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Cadastrar', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
