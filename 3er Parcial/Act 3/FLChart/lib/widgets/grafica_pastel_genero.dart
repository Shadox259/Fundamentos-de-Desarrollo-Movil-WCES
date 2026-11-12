import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/alumno.dart';

class GraficaPastelGenero extends StatelessWidget {
  final List<Alumno> alumnos;
  const GraficaPastelGenero({super.key, required this.alumnos});

  @override
  Widget build(BuildContext context) {
    final f = alumnos.where((a) => a.genero == 'F').length;
    final m = alumnos.where((a) => a.genero == 'M').length;
    final total = f + m;

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: [
                PieChartSectionData(
                  value: f.toDouble(),
                  title: '${(f / total * 100).toStringAsFixed(1)}%',
                  color: Colors.pinkAccent,
                  radius: 60,
                  titleStyle: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                PieChartSectionData(
                  value: m.toDouble(),
                  title: '${(m / total * 100).toStringAsFixed(1)}%',
                  color: Colors.blueAccent,
                  radius: 60,
                  titleStyle: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _leyenda(Colors.pinkAccent, 'Femenino ($f)'),
            const SizedBox(height: 10),
            _leyenda(Colors.blueAccent, 'Masculino ($m)'),
          ],
        ),
      ],
    );
  }

  Widget _leyenda(Color c, String t) => Row(
        children: [
          Container(width: 14, height: 14, color: c),
          const SizedBox(width: 6),
          Text(t),
        ],
      );
}