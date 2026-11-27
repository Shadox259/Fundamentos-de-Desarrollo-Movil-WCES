import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../../models/pizza_model.dart';
import '../../models/restaurant_model.dart';
import '../../supabase_config.dart';
import '../login_screen.dart';
import 'restaurant_detail_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';
// Importamos la variable global del tema que creaste en main.dart
import '../../main.dart'; 

class BuyerHome extends StatefulWidget {
  const BuyerHome({super.key});
  @override
  State<BuyerHome> createState() => _BuyerHomeState();
}

class _BuyerHomeState extends State<BuyerHome> {
  int _tab = 0;
  // 1. Llaves para los Coach Marks
  final GlobalKey _keyLogout = GlobalKey();
  final GlobalKey _keyNavBar = GlobalKey();
  final GlobalKey _keyExplorar = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Verificamos si es la primera vez que entra para mostrar el tutorial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkTutorial();
    });
  }

  Future<void> _checkTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeen = prefs.getBool('hasSeenBuyerTutorial') ?? false;
    
    if (!hasSeen) {
      _showTutorial();
      await prefs.setBool('hasSeenBuyerTutorial', true);
    }
  }

  void _showTutorial() {
    final targets = [
      TargetFocus(
        identify: "logout",
        keyTarget: _keyLogout,
        shape: ShapeLightFocus.Circle,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Cerrar Sesión", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 8),
                Text("Toca aquí para salir de tu cuenta de forma segura.", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "explorar",
        keyTarget: _keyExplorar,
        shape: ShapeLightFocus.RRect,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Elige tu Pizzería", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 8),
                Text("Toca una pizzería para ver su menú y ordenar.", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "navbar",
        keyTarget: _keyNavBar,
        shape: ShapeLightFocus.RRect,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) => const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Navegación", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 8),
                Text("Cambia entre Explorar, tus Pedidos y tu Perfil aquí.", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    ];

    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.85,
      textSkip: "Saltar",
    ).show(context: context);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _ExplorarTab(),
      const MyOrdersScreen(),
      const ProfileScreen(),
    ];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pizzería · Cliente'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // 2. Botón para cambiar el Dark Mode
          IconButton(
            icon: Icon(
              themeNotifier.value == ThemeMode.dark 
                  ? Icons.light_mode 
                  : Icons.dark_mode,
            ),
            onPressed: () {
              setState(() {
                themeNotifier.value = themeNotifier.value == ThemeMode.dark 
                    ? ThemeMode.light 
                    : ThemeMode.dark;
              });
            },
          ),
          IconButton(
            key: _keyLogout, // Llave para el tutorial
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        key: _keyNavBar, // Llave para el tutorial
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.store), label: 'Explorar'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Pedidos'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class _ExplorarTab extends StatefulWidget {
  const _ExplorarTab();
  @override
  State<_ExplorarTab> createState() => _ExplorarTabState();
}

class _ExplorarTabState extends State<_ExplorarTab> {
  late Future<List<RestaurantModel>> _future;
  final GlobalKey _keyFirstRestaurant = GlobalKey(); // Llave para el primer card

  @override
  void initState() {
    super.initState();
    _future = _cargar();
  }

  Future<List<RestaurantModel>> _cargar() async {
    final data = await supabase.from('restaurants').select().order('name');
    return (data as List)
        .map((e) => RestaurantModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RestaurantModel>>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final lista = snap.data!;
        if (lista.isEmpty) {
          return const Center(child: Text('Aún no hay pizzerías registradas.'));
        }
        return RefreshIndicator(
          onRefresh: () async => setState(() => _future = _cargar()),
          child: ListView.builder(
            itemCount: lista.length,
            itemBuilder: (_, i) {
              final r = lista[i];
              return Card(
                // Asignamos la llave solo al primer elemento para el tutorial
                key: i == 0 ? _keyFirstRestaurant : null, 
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepOrange.shade100,
                    child: const Icon(Icons.local_pizza, color: Colors.deepOrange),
                  ),
                  title: Text(r.name),
                  subtitle: Text(r.address),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RestaurantDetailScreen(restaurant: r),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}