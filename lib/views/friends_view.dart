import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/auth_controller.dart';

class FriendsView extends StatefulWidget {
  const FriendsView({super.key});

  @override
  State<FriendsView> createState() => _FriendsViewState();
}

class _FriendsViewState extends State<FriendsView> {
  List<dynamic> _amigos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _enviarMeuGpsECarregarAmigos();
  }

  Future<void> _enviarMeuGpsECarregarAmigos() async {
    setState(() => _carregando = true);

    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.always || perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition();
        await http.post(
          Uri.parse('${AuthController.baseUrl}/Location.php'),
          body: {
            'user_id': (usuarioLogadoId ?? 0).toString(),
            'latitude': pos.latitude.toString(),
            'longitude': pos.longitude.toString(),
          },
        );
      }
    } catch (_) {}

    try {
      final response = await http.get(
        Uri.parse('${AuthController.baseUrl}/Friends.php?acao=listar&user_id=${usuarioLogadoId ?? 0}'),
      );
      final dados = jsonDecode(response.body);
      if (mounted && dados['sucesso'] == true) {
        setState(() => _amigos = dados['amigos'] ?? []);
      }
    } catch (_) {}

    if (mounted) setState(() => _carregando = false);
  }

  Future<void> _abrirRotaNoGoogleMaps(double lat, double lng) async {
    try {
      await launchUrl(
        Uri.parse('google.navigation:q=$lat,$lng'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      final uriMaps = Uri.https(
        '://google.com',
        '/maps/dir/',
        {'api': '1', 'destination': '$lat,$lng'},
      );
      await launchUrl(uriMaps, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _adicionarAmigoPorId(String friendIdStr) async {
    final friendId = int.tryParse(friendIdStr.trim());
    if (friendId == null) return;

    try {
      final response = await http.post(
        Uri.parse('${AuthController.baseUrl}/Friends.php'),
        body: {
          'acao': 'adicionar',
          'user_id': (usuarioLogadoId ?? 0).toString(),
          'friend_id': friendId.toString(),
        },
      );
      final dados = jsonDecode(response.body);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(dados['mensagem'] ?? 'Concluído')),
      );

      if (dados['sucesso'] == true) {
        _enviarMeuGpsECarregarAmigos();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro de conexão: $e')),
      );
    }
  }

  void _abrirDialogoIdManual() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adicionar Amigo'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'ID do amigo (ex: 2)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _adicionarAmigoPorId(ctrl.text);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meuId = (usuarioLogadoId ?? 0).toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Amigos'),
        actions: [
          IconButton(
            tooltip: 'Atualizar GPS e Lista',
            icon: const Icon(Icons.refresh),
            onPressed: _enviarMeuGpsECarregarAmigos,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Meu QR Code (${usuarioLogadoNome ?? "Usuário"} • ID #$meuId)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    QrImageView(
                      data: meuId,
                      version: QrVersions.auto,
                      size: 160,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _abrirDialogoIdManual,
                      icon: const Icon(Icons.person_add),
                      label: const Text('Adicionar Amigo por ID'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Amigos conectados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            if (_carregando)
              const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())
            else if (_amigos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Nenhum amigo adicionado ainda.', style: TextStyle(color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _amigos.length,
                itemBuilder: (context, index) {
                  final amigo = _amigos[index];
                  final temGps = amigo['Latitude'] != null && amigo['Longitude'] != null;
                  return Card(
                    child: ListTile(
                      onTap: () {
                        if (temGps) {
                          final lat = double.tryParse(amigo['Latitude'].toString()) ?? 0.0;
                          final lng = double.tryParse(amigo['Longitude'].toString()) ?? 0.0;
                          _abrirRotaNoGoogleMaps(lat, lng);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Peça para seu amigo abrir "Meus Amigos" para enviar GPS.')),
                          );
                        }
                      },
                      leading: const CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Icon(Icons.directions_car, color: Colors.white),
                      ),
                      title: Text(amigo['Name'] ?? 'Amigo', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(temGps ? 'Toque para abrir rota no Google Maps' : 'Aguardando localização...'),
                      trailing: Icon(Icons.navigation, color: temGps ? Colors.blueAccent : Colors.grey),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
