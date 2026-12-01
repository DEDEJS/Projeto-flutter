import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/car_controller.dart';
import '../widgets/car_card.dart';
import 'car_form_view.dart';
import 'friends_view.dart';

final carControllerGlobal = CarController();

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    carControllerGlobal.addListener(_updateScreen);
    carControllerGlobal.loadUserCars(usuarioLogadoId ?? 0);
  }

  @override
  void dispose() {
    carControllerGlobal.removeListener(_updateScreen);
    super.dispose();
  }

  void _updateScreen() => setState(() {});
  @override
  Widget build(BuildContext context) {
    final cars = carControllerGlobal.cars;

    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, ${usuarioLogadoNome ?? "Piloto"}'),
        actions: [
          IconButton(
            tooltip: 'Meus Amigos e GPS',
            icon: const Icon(Icons.group),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FriendsView()),
              );
            },
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () {
              carControllerGlobal.clearCars();
              AuthController.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FriendsView()),
                  );
                },
                icon: const Icon(Icons.navigation),
                label: const Text(
                  'Amigos e Rota no Google Maps',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          Expanded(
            child: cars.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum carro cadastrado.\nToque no botão "+" para adicionar!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cars.length,
                    itemBuilder: (context, index) {
                      return CarCard(car: cars[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CarFormView()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
