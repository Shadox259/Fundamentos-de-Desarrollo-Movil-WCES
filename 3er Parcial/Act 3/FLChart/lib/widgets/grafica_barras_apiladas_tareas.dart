import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/alumno.dart';

class GraficaBarrasApiladasTareas extends StatelessWidget {
  final List<Alumno> alumnos;
  const GraficaBarrasApiladasTareas({super.key, required this.alumnos});

  @override
  Widget build(BuildContext context) {
    // Suma total de entregadas / pendientes por grupo
    final entregadas = <String, int>{};
    final pendientes = <String, int>{};
    for (final a in alumnos) {
      entregadas[a.categoria] =
          (entregadas[a.categoria] ?? 0) + a.tareasEntregadas;
      pendientes[a.categoria] = (pendientes[a.categoria] ?? 0) +
          (a.tareasTotales - a.tareasEntregadas);
    }
    final claves = entregadas.keys.toList()..sort();
    final maxY = claves
            .map((k) => (entregadas[k] ?? 0) + (pendientes[k] ?? 0))
            .reduce((a, b) => a > b ? a : b)
            .toDouble() *
        1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= claves.length) return const SizedBox();
                return Text(claves[i].replaceAll('Grupo ', 'G'),
                    style: const TextStyle(fontSize: 11));
              },
            ),
          ),
        ),
        barGroups: List.generate(claves.length, (i) {
          final k = claves[i];
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: ((entregadas[k] ?? 0) + (pendientes[k] ?? 0)).toDouble(),
                width: 22,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
                rodStackItems: [
                  BarChartRodStackItem(
                      0, (entregadas[k] ?? 0).toDouble(), Colors.green),
                  BarChartRodStackItem(
                      (entregadas[k] ?? 0).toDouble(),
                      ((entregadas[k] ?? 0) + (pendientes[k] ?? 0)).toDouble(),
                      Colors.redAccent),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}