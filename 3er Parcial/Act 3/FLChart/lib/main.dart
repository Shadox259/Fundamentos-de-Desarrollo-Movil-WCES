import 'package:flutter/material.dart';
import 'data/data_loader.dart';
import 'models/alumno.dart';
import 'widgets/grafica_barras_promedio_grupo.dart';
import 'widgets/grafica_lineas_totales.dart';
import 'widgets/grafica_pastel_genero.dart';
import 'widgets/grafica_dispersion_asistencia.dart';
import 'widgets/grafica_barras_apiladas_tareas.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calificaciones FLChart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Alumno>> _future;

  @override
  void initState() {
    super.initState();
    _future = DataLoader.cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calificaciones · 5 Gráficas')),
      body: FutureBuilder<List<Alumno>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final alumnos = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _card('1. Promedio de calificación por grupo',
                  GraficaBarrasPromedioGrupo(alumnos: alumnos)),
              _card('2. Evolución de calificaciones (primeros 20 alumnos)',
                  GraficaLineasTotales(alumnos: alumnos)),
              _card('3. Distribución por género',
                  GraficaPastelGenero(alumnos: alumnos)),
              _card('4. Asistencia vs Calificación (dispersión)',
                  GraficaDispersionAsistencia(alumnos: alumnos)),
              _card('5. Tareas entregadas vs pendientes por grupo',
                  GraficaBarrasApiladasTareas(alumnos: alumnos)),
            ],
          );
        },
      ),
    );
  }

  Widget _card(String titulo, Widget hijo) => Card(
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              SizedBox(height: 280, child: hijo),
            ],
          ),
        ),
      );
}