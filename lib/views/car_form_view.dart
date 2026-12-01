import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../controllers/auth_controller.dart';
import 'dashboard_view.dart';

class CarFormView extends StatefulWidget {
  const CarFormView({super.key});

  @override
  State<CarFormView> createState() => _CarFormViewState();
}

class _CarFormViewState extends State<CarFormView> {
  final _yearCtrl = TextEditingController();

  final List<String> _marcas = [
    "---",
    "Audi",
    "Bmw",
    "Chevrolet",
    "Fiat",
    "Ford",
    "Honda",
    "Hyundai",
    "Jeep",
    "Kia",
    "Mercedes-Bens",
    "Renault",
    "Volkswagen"
  ];

  String? _marcaSelecionada;
  String? _erroMarca;
  String? _erroAno;
  bool _carregando = false;

  Future<void> _enviarCarro() async {
    setState(() {
      _erroMarca = null;
      _erroAno = null;
      _carregando = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AuthController.baseUrl}/validateCar.php'),
        body: {
          'user_id': (usuarioLogadoId ?? 0).toString(),
          'marca': _marcaSelecionada ?? '',
          'ano': _yearCtrl.text.trim(),
        },
      );

      if (!mounted) return;
      setState(() => _carregando = false);

      final dados = jsonDecode(response.body) as Map<String, dynamic>;

      if (dados['sucesso'] == true) {
        carControllerGlobal.addCar(
          brand: _marcaSelecionada ?? '',
          year: _yearCtrl.text.trim(),
        );
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Carro adicionado com sucesso!')),
        );
      } else {
        final erros = dados['erros'];
        if (erros is Map) {
          setState(() {
            _erroMarca = erros['marca']?.toString();
            _erroAno = erros['ano']?.toString();
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro de conexão: $e')),
      );
    }
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastrar Novo Carro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _marcaSelecionada,
              decoration: InputDecoration(
                labelText: 'Marca',
                border: const OutlineInputBorder(),
                errorText: _erroMarca,
              ),
              items: _marcas.map((marca) {
                return DropdownMenuItem<String>(
                  value: marca,
                  child: Text(marca),
                );
              }).toList(),
              onChanged: (valor) {
                setState(() {
                  _marcaSelecionada = valor;
                  _erroMarca = null;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _yearCtrl,
              onChanged: (_) {
                if (_erroAno != null) setState(() => _erroAno = null);
              },
              decoration: InputDecoration(
                labelText: 'Ano',
                border: const OutlineInputBorder(),
                errorText: _erroAno,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _carregando ? null : _enviarCarro,
                child: _carregando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Cadastrar Carro', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
