import 'package:flutter/material.dart';
import 'package:easy_stars/easy_stars.dart'; // <--- Importamos las estrellas
import '../../models/order_model.dart';
import '../../supabase_config.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});
  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  late Future<List<OrderModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _cargar();
  }

  Future<List<OrderModel>> _cargar() async {
    final uid = supabase.auth.currentUser!.id;
    // IMPORTANTE: Asegúrate de que tu tabla 'orders' en Supabase tenga la columna 'rating'
    final data = await supabase
        .from('orders')
        .select('*, restaurants(name), order_items(*)')
        .eq('buyer_id', uid)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => OrderModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OrderModel>>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final lista = snap.data!;
        if (lista.isEmpty) {
          return const Center(child: Text('Aún no tienes pedidos.'));
        }
        return RefreshIndicator(
          onRefresh: () async => setState(() => _future = _cargar()),
          child: ListView.builder(
            itemCount: lista.length,
            itemBuilder: (_, i) {
              final o = lista[i];
              // Verificamos si el pedido ya fue entregado
              final isDelivered = o.status == 'entregado';
              // Verificamos si ya tiene calificación (asumiendo que agregaste el campo rating al modelo)
              final hasRating = o.rating != null && o.rating! > 0;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(o.restaurantName ?? 'Pizzería'),
                      subtitle: Text(
                        '${o.statusDisplay} · \$${o.totalAmount.toStringAsFixed(2)}\n${o.deliveryAddress}',
                      ),
                      isThreeLine: true,
                      trailing: o.status == 'pendiente'
                          ? IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              tooltip: 'Cancelar pedido',
                              onPressed: () async {
                                await supabase
                                    .from('orders')
                                    .update({'status': 'cancelado'}).eq('id', o.id);
                                setState(() => _future = _cargar());
                              },
                            )
                          : null,
                    ),
                    
                    // === SECCIÓN DE CALIFICACIÓN ===
                    if (isDelivered)
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (hasRating) ...[
                              const Text('Tu calificación:', style: TextStyle(color: Colors.grey)),
                              EasyStarsDisplay(
                                initialRating: o.rating!,
                                readOnly: true,
                                filledColor: Colors.amber,
                              ),
                            ] else
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.star_border, color: Colors.amber),
                                  label: const Text('Calificar pedido'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.deepOrange,
                                    side: const BorderSide(color: Colors.deepOrange),
                                  ),
                                  onPressed: () async {
                                    // Abrimos el diálogo y esperamos el resultado
                                    final updated = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => _RatingDialog(orderId: o.id),
                                    );
                                    
                                    // Si se actualizó, recargamos la lista
                                    if (updated == true) {
                                      setState(() => _future = _cargar());
                                    }
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ==========================================
// DIÁLOGO PARA CALIFICAR (Al final del archivo)
// ==========================================
class _RatingDialog extends StatefulWidget {
  final String orderId;
  const _RatingDialog({required this.orderId});

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  double _rating = 0.0;
  bool _isLoading = false;

  Future<void> _submitRating() async {
    if (_rating == 0) return;
    setState(() => _isLoading = true);

    try {
      // Guardamos la calificación en la tabla de Supabase
      await supabase
          .from('orders')
          .update({'rating': _rating})
          .eq('id', widget.orderId);

      if (mounted) {
        Navigator.pop(context, true); // Devolvemos true para recargar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Gracias por tu calificación! ⭐'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Califica tu pedido'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('¿Qué tal estuvo tu pizza?'),
          const SizedBox(height: 16),
          EasyStarsRating(
            initialRating: _rating,
            allowHalfRating: false,
            filledColor: Colors.amber,
            onRatingChanged: (val) => setState(() => _rating = val),
          ),
          const SizedBox(height: 8),
          Text(
            _rating == 0 ? 'Toca para calificar' : '${_rating.toInt()} Estrellas',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _rating > 0 && !_isLoading ? _submitRating : null,
          child: _isLoading
              ? const SizedBox(
                  width: 20, height: 20, 
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Enviar'),
        ),
      ],
    );
  }
}