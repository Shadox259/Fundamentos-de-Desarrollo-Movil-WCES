class Alumno {
  final String etiqueta;
  final int total;
  final String categoria;
  final int edad;
  final String genero;
  final int asistencia;
  final int faltas;
  final int tareasEntregadas;
  final int tareasTotales;
  final DateTime fechaRegistro;

  Alumno({
    required this.etiqueta,
    required this.total,
    required this.categoria,
    required this.edad,
    required this.genero,
    required this.asistencia,
    required this.faltas,
    required this.tareasEntregadas,
    required this.tareasTotales,
    required this.fechaRegistro,
  });

  factory Alumno.fromJson(Map<String, dynamic> json) => Alumno(
        etiqueta: json['etiqueta'],
        total: json['total'],
        categoria: json['categoria'],
        edad: json['edad'],
        genero: json['genero'],
        asistencia: json['asistencia'],
        faltas: json['faltas'],
        tareasEntregadas: json['tareas_entregadas'],
        tareasTotales: json['tareas_totales'],
        fechaRegistro: DateTime.parse(json['fecha_registro']),
      );
}