import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/alumno.dart';

class GraficaDispersionAsistencia extends StatelessWidget {
  final List<Alumno> alumnos;
  const GraficaDispersionAsistencia({super.key, required this.alumnos});

  @override
  Widget build(BuildContext context) {
    final fSpots = <FlSpot>[];
    final mSpots = <FlSpot>[];
    for (final a in alumnos) {
      final spot = FlSpot(a.asistencia.toDouble(), a.total.toDouble());
      (a.genero == 'F' ? fSpots : mSpots).add(spot);
    }

    return ScatterChart(
      ScatterChartData(
        minX: 50,
        maxX: 100,
        minY: 50,
        maxY: 100,
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: true),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 10,
              getTitlesWidget: (v, _) => Text(
                v.toInt().toString(),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
        scatterSpots: [
          ...fSpots.map((s) => ScatterSpot(s.x, s.y,
              dotPainter: FlDotCirclePainter(radius: 4, color: Colors.pinkAccent))),
          ...mSpots.map((s) => ScatterSpot(s.x, s.y,
              dotPainter: FlDotCirclePainter(radius: 4, color: Colors.blueAccent))),
        ],
      ),
    );
  }
}