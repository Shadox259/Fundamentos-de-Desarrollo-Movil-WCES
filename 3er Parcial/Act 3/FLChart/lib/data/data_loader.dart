import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/alumno.dart';

class DataLoader {
  static Future<List<Alumno>> cargar() async {
    final raw = await rootBundle.loadString('assets/data.json');
    final data = json.decode(raw) as Map<String, dynamic>;
    final lista = data['puntos'] as List<dynamic>;
    return lista.map((e) => Alumno.fromJson(e)).toList();
  }
}