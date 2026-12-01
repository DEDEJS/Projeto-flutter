import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'auth_controller.dart';

class Car {
  final String brand;
  final String year;

  Car({required this.brand, required this.year});
}

class CarController extends ChangeNotifier {
  final List<Car> _cars = [];

  List<Car> get cars => List.unmodifiable(_cars);

  bool addCar({
    required String brand,
    required String year,
  }) {
    if (brand.isNotEmpty && year.isNotEmpty) {
      _cars.add(Car(brand: brand, year: year));
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> loadUserCars(int userId) async {
    if (userId <= 0) return;
    try {
      final response = await http.get(
        Uri.parse('${AuthController.baseUrl}/Cars.php?user_id=$userId'),
      );
      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body);
        if (dados['sucesso'] == true) {
          _cars.clear();
          for (var item in (dados['cars'] ?? [])) {
            _cars.add(Car(
              brand: item['marca']?.toString() ?? '',
              year: item['YEAR']?.toString() ?? '',
            ));
          }
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  void clearCars() {
    _cars.clear();
    notifyListeners();
  }
}
