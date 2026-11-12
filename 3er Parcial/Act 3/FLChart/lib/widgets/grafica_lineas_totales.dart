import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/alumno.dart';

class GraficaLineasTotales extends StatelessWidget {
  final List<Alumno> alumnos;
  const GraficaLineasTotales({super.key, required this.alumnos});

  @override
  Widget build(BuildContext context) {
    // Tomamos los primeros 20 alumnos para no saturar el eje
    final muestra = alumnos.take(20).toList();
    final spots = List.generate(
      muestra.length,
      (i) => FlSpot(i.toDouble(), muestra[i].total.toDouble()),
    );

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        minX: 0,
        maxX: (muestra.length - 1).toDouble(),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 4,
              getTitlesWidget: (v, meta) => Text(
                v.toInt().toString(),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
              final idx = s.x.toInt();
              return LineTooltipItem(
                '${muestra[idx].etiqueta}\n${s.y.toStringAsFixed(0)} pts',
                const TextStyle(color: Colors.white, fontSize: 11),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.indigo,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.indigo.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}