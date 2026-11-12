import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/alumno.dart';

class GraficaBarrasPromedioGrupo extends StatelessWidget {
  final List<Alumno> alumnos;
  const GraficaBarrasPromedioGrupo({super.key, required this.alumnos});

  @override
  Widget build(BuildContext context) {
    // Agrupar por categoría y calcular promedio
    final grupos = <String, List<int>>{};
    for (final a in alumnos) {
      grupos.putIfAbsent(a.categoria, () => []).add(a.total);
    }
    final claves = grupos.keys.toList()..sort();
    final promedios = claves
        .map((k) => grupos[k]!.reduce((a, b) => a + b) / grupos[k]!.length)
        .toList();

    final colores = [
      Colors.indigo, Colors.teal, Colors.orange, Colors.purple,
      Colors.redAccent, Colors.blue,
    ];

    return BarChart(
      BarChartData(
        maxY: 100,
        minY: 0,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= claves.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(claves[i].replaceAll('Grupo ', 'G'),
                      style: const TextStyle(fontSize: 11)),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(claves.length, (i) {
          return BarChartGroupData(x: i, barRods: [
            BarChartRodData(
              toY: promedios[i],
              color: colores[i % colores.length],
              width: 22,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ]);
        }),
      ),
    );
  }
}