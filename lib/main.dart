import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError {
    // Firebase currently configured only for Android.
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleThemeMode(bool darkMode) {
    setState(() {
      _themeMode = darkMode ? ThemeMode.dark : ThemeMode.light;
    });
  }

  ThemeData _buildLightTheme() {
    const seedColor = Color(0xFF0F9D8A);
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      scaffoldBackgroundColor: const Color(0xFFF5FAF9),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      useMaterial3: true,
    );
  }

  ThemeData _buildDarkTheme() {
    const seedColor = Color(0xFF32C1AE);
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF0E1719),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF182225),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF182225),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farmacia Central',
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: _themeMode,
      home: GestorAutenticacion(
        isDarkMode: _themeMode == ThemeMode.dark,
        onThemeChanged: _toggleThemeMode,
      ),
    );
  }
}

class UsuarioSesion {
  const UsuarioSesion({
    required this.id,
    required this.nombre,
    required this.email,
  });

  final String id;
  final String nombre;
  final String email;
}

class ProductoFarmacia {
  const ProductoFarmacia({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    required this.precio,
    required this.disponible,
    required this.icono,
    required this.ilustracionColor,
    this.requiereReceta = false,
  });

  final String id;
  final String nombre;
  final String categoria;
  final String descripcion;
  final double precio;
  final bool disponible;
  final IconData icono;
  final Color ilustracionColor;
  final bool requiereReceta;
}

class PedidoFarmacia {
  const PedidoFarmacia({
    required this.codigo,
    required this.estado,
    required this.productos,
    required this.fechaEntrega,
  });

  final String codigo;
  final String estado;
  final List<String> productos;
  final String fechaEntrega;
}

class CarritoItem {
  const CarritoItem({required this.producto, required this.cantidad});

  final ProductoFarmacia producto;
  final int cantidad;

  double get total => producto.precio * cantidad;

  CarritoItem copyWith({ProductoFarmacia? producto, int? cantidad}) {
    return CarritoItem(
      producto: producto ?? this.producto,
      cantidad: cantidad ?? this.cantidad,
    );
  }
}

String formatearPrecioMxn(double valor) {
  return 'MXN ${valor.toStringAsFixed(2)}';
}

class FarmaciaService {
  FarmaciaService._();

  static final FarmaciaService instance = FarmaciaService._();

  final List<_UsuarioRegistrado> _usuarios = [
    const _UsuarioRegistrado(
      id: '1',
      nombre: 'Ana Torres',
      email: 'ana@farmacia.com',
      password: 'farmacia123',
    ),
  ];

  final List<ProductoFarmacia> catalogo = const [
    ProductoFarmacia(
      id: '1',
      nombre: 'Paracetamol 500 mg',
      categoria: 'Analgésicos',
      descripcion: 'Alivio rápido para fiebre y dolor leve.',
      precio: 89.50,
      disponible: true,
      icono: Icons.medication,
      ilustracionColor: Color(0xFF4AA0FF),
    ),
    ProductoFarmacia(
      id: '2',
      nombre: 'Jarabe para la tos',
      categoria: 'Respiratorio',
      descripcion: 'Fórmula suave para calmar la tos seca.',
      precio: 149.00,
      disponible: true,
      icono: Icons.air,
      ilustracionColor: Color(0xFF39B8A6),
    ),
    ProductoFarmacia(
      id: '3',
      nombre: 'Vitamina C Plus',
      categoria: 'Vitaminas',
      descripcion: 'Refuerzo diario para el sistema inmune.',
      precio: 179.00,
      disponible: true,
      icono: Icons.health_and_safety,
      ilustracionColor: Color(0xFFF0A94A),
    ),
    ProductoFarmacia(
      id: '4',
      nombre: 'Ibuprofeno 400 mg',
      categoria: 'Analgésicos',
      descripcion: 'Antiinflamatorio para dolores musculares.',
      precio: 119.00,
      disponible: true,
      icono: Icons.medical_services,
      ilustracionColor: Color(0xFF9E7CF5),
    ),
    ProductoFarmacia(
      id: '5',
      nombre: 'Amoxicilina 500 mg',
      categoria: 'Antibióticos',
      descripcion: 'Dispensación disponible con receta médica.',
      precio: 239.00,
      disponible: false,
      icono: Icons.description,
      ilustracionColor: Color(0xFFEF6B73),
      requiereReceta: true,
    ),
    ProductoFarmacia(
      id: '6',
      nombre: 'Protector solar FPS 50',
      categoria: 'Cuidado personal',
      descripcion: 'Cobertura de amplio espectro para uso diario.',
      precio: 329.00,
      disponible: true,
      icono: Icons.sunny,
      ilustracionColor: Color(0xFFF4C84A),
    ),
  ];

  final List<PedidoFarmacia> pedidos = const [
    PedidoFarmacia(
      codigo: 'FC-1024',
      estado: 'En camino',
      productos: ['Paracetamol 500 mg', 'Vitamina C Plus'],
      fechaEntrega: 'Hoy, 18:30',
    ),
    PedidoFarmacia(
      codigo: 'FC-1018',
      estado: 'Listo para recoger',
      productos: ['Protector solar FPS 50'],
      fechaEntrega: 'Mañana, 09:00',
    ),
  ];

  Future<UsuarioSesion> iniciarSesion({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final usuario = _usuarios.where((u) => u.email == email).firstOrNull;
    if (usuario == null || usuario.password != password) {
      throw Exception('Correo o contraseña incorrectos.');
    }
    return UsuarioSesion(
      id: usuario.id,
      nombre: usuario.nombre,
      email: usuario.email,
    );
  }

  Future<UsuarioSesion> registrarUsuario({
    required String nombre,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_usuarios.any((u) => u.email == email)) {
      throw Exception('Ese correo ya está registrado.');
    }
    final nuevo = _UsuarioRegistrado(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombre,
      email: email,
      password: password,
    );
    _usuarios.add(nuevo);
    return UsuarioSesion(id: nuevo.id, nombre: nuevo.nombre, email: nuevo.email);
  }
}

class _UsuarioRegistrado {
  const _UsuarioRegistrado({
    required this.id,
    required this.nombre,
    required this.email,
    required this.password,
  });

  final String id;
  final String nombre;
  final String email;
  final String password;
}

class GestorAutenticacion extends StatefulWidget {
  const GestorAutenticacion({
    required this.isDarkMode,
    required this.onThemeChanged,
    super.key,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<GestorAutenticacion> createState() => _GestorAutenticacionState();
}

class _GestorAutenticacionState extends State<GestorAutenticacion> {
  bool _autenticado = false;
  UsuarioSesion? _usuario;

  Future<void> _login(String email, String pass) async {
    final usuario = await FarmaciaService.instance.iniciarSesion(
      email: email,
      password: pass,
    );
    if (!mounted) return;
    setState(() {
      _usuario = usuario;
      _autenticado = true;
    });
  }

  Future<void> _registro(String nombre, String email, String pass) async {
    final usuario = await FarmaciaService.instance.registrarUsuario(
      nombre: nombre,
      email: email,
      password: pass,
    );
    if (!mounted) return;
    setState(() {
      _usuario = usuario;
      _autenticado = true;
    });
  }

  void _logout() {
    setState(() {
      _usuario = null;
      _autenticado = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_autenticado) {
      return PantallaAutenticacion(
        alIniciarSesion: _login,
        alRegistrarse: _registro,
      );
    }
    return NavegacionPrincipal(
      usuarioActual: _usuario!,
      alCerrarSesion: _logout,
      isDarkMode: widget.isDarkMode,
      onThemeChanged: widget.onThemeChanged,
    );
  }
}

class PantallaAutenticacion extends StatefulWidget {
  const PantallaAutenticacion({
    required this.alIniciarSesion,
    required this.alRegistrarse,
    super.key,
  });

  final Future<void> Function(String, String) alIniciarSesion;
  final Future<void> Function(String, String, String) alRegistrarse;

  @override
  State<PantallaAutenticacion> createState() => _PantallaAutenticacionState();
}

class _PantallaAutenticacionState extends State<PantallaAutenticacion> {
  bool _mostrarLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _mostrarLogin
          ? PantallaLogin(
              alIniciarSesion: widget.alIniciarSesion,
              alIrRegistro: () => setState(() => _mostrarLogin = false),
            )
          : PantallaRegistro(
              alRegistrarse: widget.alRegistrarse,
              alIrLogin: () => setState(() => _mostrarLogin = true),
            ),
    );
  }
}

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({
    required this.alIniciarSesion,
    required this.alIrRegistro,
    super.key,
  });

  final Future<void> Function(String, String) alIniciarSesion;
  final VoidCallback alIrRegistro;

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.local_pharmacy, size: 84, color: Color(0xFF0F9D8A)),
            const SizedBox(height: 18),
            Text(
              'Farmacia Central',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _email,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _pass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() => _loading = true);
                      try {
                        await widget.alIniciarSesion(_email.text.trim(), _pass.text);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      } finally {
                        if (mounted) setState(() => _loading = false);
                      }
                    },
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Iniciar sesión'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: widget.alIrRegistro,
              child: const Text('Crear cuenta'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }
}

class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({
    required this.alRegistrarse,
    required this.alIrLogin,
    super.key,
  });

  final Future<void> Function(String, String, String) alRegistrarse;
  final VoidCallback alIrLogin;

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: widget.alIrLogin,
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            TextField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre')),
            const SizedBox(height: 12),
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Correo')),
            const SizedBox(height: 12),
            TextField(
              controller: _pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pass2,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirmar contraseña'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (_pass.text != _pass2.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Las contraseñas no coinciden.')),
                  );
                  return;
                }
                await widget.alRegistrarse(
                  _nombre.text.trim(),
                  _email.text.trim(),
                  _pass.text,
                );
              },
              child: const Text('Registrarme'),
            ),
            const SizedBox(height: 10),
            Center(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.blueGrey.shade700),
                  children: [
                    const TextSpan(text: '¿Ya tienes cuenta? '),
                    TextSpan(
                      text: 'Inicia sesión',
                      style: const TextStyle(
                        color: Color(0xFF0F9D8A),
                        fontWeight: FontWeight.bold,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = widget.alIrLogin,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }
}

class NavegacionPrincipal extends StatefulWidget {
  const NavegacionPrincipal({
    required this.usuarioActual,
    required this.alCerrarSesion,
    required this.isDarkMode,
    required this.onThemeChanged,
    super.key,
  });

  final UsuarioSesion usuarioActual;
  final VoidCallback alCerrarSesion;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<NavegacionPrincipal> createState() => _NavegacionPrincipalState();
}

class _NavegacionPrincipalState extends State<NavegacionPrincipal> {
  int _indice = 0;
  final List<CarritoItem> _carrito = [];
  final List<PedidoFarmacia> _pedidos = List.of(FarmaciaService.instance.pedidos);

  int get _totalItems => _carrito.fold<int>(0, (acc, e) => acc + e.cantidad);

  void _agregarAlCarrito(ProductoFarmacia p) {
    if (!p.disponible) return;
    setState(() {
      final i = _carrito.indexWhere((e) => e.producto.id == p.id);
      if (i >= 0) {
        _carrito[i] = _carrito[i].copyWith(cantidad: _carrito[i].cantidad + 1);
      } else {
        _carrito.add(CarritoItem(producto: p, cantidad: 1));
      }
    });
  }

  void _actualizarCantidad(ProductoFarmacia p, int c) {
    setState(() {
      final i = _carrito.indexWhere((e) => e.producto.id == p.id);
      if (i < 0) return;
      if (c <= 0) {
        _carrito.removeAt(i);
      } else {
        _carrito[i] = _carrito[i].copyWith(cantidad: c);
      }
    });
  }

  void _finalizarCompra() {
    if (_carrito.isEmpty) return;
    final pedido = PedidoFarmacia(
      codigo: 'FC-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      estado: 'En camino',
      productos: _carrito.map((e) => '${e.producto.nombre} x${e.cantidad}').toList(),
      fechaEntrega: 'Hoy, 2 a 4 horas',
    );
    setState(() {
      _pedidos.insert(0, pedido);
      _carrito.clear();
      _indice = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      InicioFarmacia(
        usuario: widget.usuarioActual,
        onAgregarAlCarrito: _agregarAlCarrito,
      ),
      CatalogoFarmacia(onAgregarAlCarrito: _agregarAlCarrito),
      CarritoFarmacia(
        carrito: _carrito,
        onActualizarCantidad: _actualizarCantidad,
        onFinalizarCompra: _finalizarCompra,
      ),
      PedidosFarmacia(pedidos: _pedidos),
      PerfilFarmacia(
        usuario: widget.usuarioActual,
        alCerrarSesion: widget.alCerrarSesion,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      body: pantallas[_indice],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (value) => setState(() => _indice = value),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Inicio'),
          const NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Catálogo'),
          NavigationDestination(icon: _IconoCarrito(totalItems: _totalItems), label: 'Carrito'),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Pedidos'),
          const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }
}

class InicioFarmacia extends StatelessWidget {
  const InicioFarmacia({
    required this.usuario,
    required this.onAgregarAlCarrito,
    super.key,
  });

  final UsuarioSesion usuario;
  final ValueChanged<ProductoFarmacia> onAgregarAlCarrito;

  @override
  Widget build(BuildContext context) {
    final promociones = FarmaciaService.instance.catalogo.where((p) => p.disponible).length;
    final categorias = FarmaciaService.instance.catalogo.map((e) => e.categoria).toSet().toList();
    final destacados = FarmaciaService.instance.catalogo.take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F9D8A), Color(0xFF39B8A6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, ${usuario.nombre.split(' ').first}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tu farmacia digital 24/7 con entrega rapida',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _MiniMetric(texto: '$promociones productos', icono: Icons.local_offer),
                    const SizedBox(width: 8),
                    _MiniMetric(texto: 'Envio hoy', icono: Icons.local_shipping),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Categorias', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final categoria in categorias)
                ActionChip(
                  label: Text(categoria),
                  onPressed: () {
                    final productos = FarmaciaService.instance.catalogo.where((e) => e.categoria == categoria).toList();
                    Navigator.push(
                      context,
                      PageRouteBuilder<void>(
                        transitionDuration: const Duration(milliseconds: 360),
                        pageBuilder: (_, __, ___) => CategoriaMedicamentosScreen(
                          categoria: categoria,
                          productos: productos,
                          onAgregarAlCarrito: onAgregarAlCarrito,
                        ),
                        transitionsBuilder: (_, animation, __, child) {
                          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
                          return FadeTransition(
                            opacity: curved,
                            child: SlideTransition(
                              position: Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero).animate(curved),
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Recomendados para ti', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (var i = 0; i < destacados.length; i++) ...[
            _AnimatedReveal(
              delay: Duration(milliseconds: 60 * i),
              child: _ProductoListaCard(
                producto: destacados[i],
                onAgregarAlCarrito: () => onAgregarAlCarrito(destacados[i]),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class CatalogoFarmacia extends StatefulWidget {
  const CatalogoFarmacia({required this.onAgregarAlCarrito, super.key});

  final ValueChanged<ProductoFarmacia> onAgregarAlCarrito;

  @override
  State<CatalogoFarmacia> createState() => _CatalogoFarmaciaState();
}

class CategoriaMedicamentosScreen extends StatelessWidget {
  const CategoriaMedicamentosScreen({
    required this.categoria,
    required this.productos,
    required this.onAgregarAlCarrito,
    super.key,
  });

  final String categoria;
  final List<ProductoFarmacia> productos;
  final ValueChanged<ProductoFarmacia> onAgregarAlCarrito;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(categoria)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFDFF4F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${productos.length} medicamentos en $categoria',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < productos.length; i++) ...[
            _AnimatedReveal(
              delay: Duration(milliseconds: 50 * i),
              child: _ProductoListaCard(
                producto: productos[i],
                onAgregarAlCarrito: () => onAgregarAlCarrito(productos[i]),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _CatalogoFarmaciaState extends State<CatalogoFarmacia> {
  final _busqueda = TextEditingController();
  String _categoria = 'Todas';

  @override
  Widget build(BuildContext context) {
    final categorias = ['Todas', ...FarmaciaService.instance.catalogo.map((e) => e.categoria).toSet()];
    final term = _busqueda.text.trim().toLowerCase();
    final productos = FarmaciaService.instance.catalogo.where((p) {
      final okText = term.isEmpty || p.nombre.toLowerCase().contains(term) || p.descripcion.toLowerCase().contains(term);
      final okCat = _categoria == 'Todas' || p.categoria == _categoria;
      return okText && okCat;
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _busqueda,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Buscar producto'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final c in categorias)
                ChoiceChip(
                  label: Text(c),
                  selected: _categoria == c,
                  onSelected: (_) => setState(() => _categoria = c),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${productos.length} resultado(s)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.blueGrey.shade700),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < productos.length; i++) ...[
            _AnimatedReveal(
              delay: Duration(milliseconds: 40 * i),
              child: _ProductoListaCard(
                producto: productos[i],
                onAgregarAlCarrito: () => widget.onAgregarAlCarrito(productos[i]),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }
}

class CarritoFarmacia extends StatelessWidget {
  const CarritoFarmacia({
    required this.carrito,
    required this.onActualizarCantidad,
    required this.onFinalizarCompra,
    super.key,
  });

  final List<CarritoItem> carrito;
  final void Function(ProductoFarmacia, int) onActualizarCantidad;
  final VoidCallback onFinalizarCompra;

  @override
  Widget build(BuildContext context) {
    final subtotal = carrito.fold<double>(0, (acc, e) => acc + e.total);
    final envio = carrito.isEmpty ? 0.0 : 49.0;
    final total = subtotal + envio;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Tu carrito', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Revisa tus productos antes de confirmar tu pedido', style: TextStyle(color: Colors.blueGrey.shade700)) ,
          const SizedBox(height: 14),
          if (carrito.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: const [
                    Icon(Icons.shopping_bag_outlined, size: 52, color: Color(0xFF0F9D8A)),
                    SizedBox(height: 10),
                    Text('Tu carrito esta vacio'),
                    SizedBox(height: 4),
                    Text('Agrega medicamentos para verlos aqui.'),
                  ],
                ),
              ),
            )
          else ...[
            for (final item in carrito) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.producto.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(formatearPrecioMxn(item.producto.precio)),
                              ],
                            ),
                          ),
                          Text(
                            formatearPrecioMxn(item.total),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => onActualizarCantidad(item.producto, item.cantidad - 1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${item.cantidad}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          IconButton(
                            onPressed: () => onActualizarCantidad(item.producto, item.cantidad + 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _ResumenPagoFila(titulo: 'Subtotal', valor: formatearPrecioMxn(subtotal)),
                    const SizedBox(height: 6),
                    _ResumenPagoFila(titulo: 'Envio', valor: formatearPrecioMxn(envio)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(),
                    ),
                    _ResumenPagoFila(titulo: 'Total', valor: formatearPrecioMxn(total), destacado: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onFinalizarCompra,
              icon: const Icon(Icons.credit_card),
              label: const Text('Finalizar compra'),
            ),
          ],
        ],
      ),
    );
  }
}

class PedidosFarmacia extends StatelessWidget {
  const PedidosFarmacia({required this.pedidos, super.key});

  final List<PedidoFarmacia> pedidos;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Mis pedidos', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final p in pedidos)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.codigo,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        _EstadoPedidoChip(estado: p.estado),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(p.productos.join(' • ')),
                    const SizedBox(height: 6),
                    Text('Entrega estimada: ${p.fechaEntrega}'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PerfilFarmacia extends StatelessWidget {
  const PerfilFarmacia({
    required this.usuario,
    required this.alCerrarSesion,
    required this.isDarkMode,
    required this.onThemeChanged,
    super.key,
  });

  final UsuarioSesion usuario;
  final VoidCallback alCerrarSesion;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFF4F1),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Icon(Icons.person, color: Color(0xFF0F9D8A)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(usuario.nombre, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(usuario.email),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _PerfilInfoTile(
            icono: Icons.verified_user_outlined,
            titulo: 'Cuenta verificada',
            subtitulo: 'Tus datos de acceso estan protegidos.',
          ),
          const SizedBox(height: 8),
          const _PerfilInfoTile(
            icono: Icons.notifications_active_outlined,
            titulo: 'Alertas de pedido',
            subtitulo: 'Recibe avisos de estado en tiempo real.',
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile.adaptive(
              value: isDarkMode,
              onChanged: onThemeChanged,
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Modo oscuro'),
              subtitle: const Text('Alterna entre tema claro y oscuro.'),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: alCerrarSesion,
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}

class _ProductoListaCard extends StatelessWidget {
  const _ProductoListaCard({
    required this.producto,
    required this.onAgregarAlCarrito,
  });

  final ProductoFarmacia producto;
  final VoidCallback onAgregarAlCarrito;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IlustracionProducto(producto: producto),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(producto.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                _CategoriaTag(texto: producto.categoria),
              ],
            ),
            const SizedBox(height: 4),
            Text(producto.descripcion),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                _EstadoTag(
                  texto: producto.disponible ? 'Disponible' : 'Agotado',
                  color: producto.disponible ? const Color(0xFF0F9D8A) : Colors.red.shade700,
                ),
                if (producto.requiereReceta)
                  _EstadoTag(
                    texto: 'Requiere receta',
                    color: const Color(0xFF204E77),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  formatearPrecioMxn(producto.precio),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: producto.disponible ? onAgregarAlCarrito : null,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(producto.disponible ? 'Agregar' : 'No disponible'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumenPagoFila extends StatelessWidget {
  const _ResumenPagoFila({
    required this.titulo,
    required this.valor,
    this.destacado = false,
  });

  final String titulo;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            titulo,
            style: TextStyle(fontWeight: destacado ? FontWeight.bold : FontWeight.normal),
          ),
        ),
        Text(
          valor,
          style: TextStyle(fontWeight: destacado ? FontWeight.bold : FontWeight.normal),
        ),
      ],
    );
  }
}

class _IconoCarrito extends StatelessWidget {
  const _IconoCarrito({required this.totalItems});

  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.shopping_cart_outlined),
        Positioned(
          right: -8,
          top: -6,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: totalItems > 0
                ? Container(
                    key: ValueKey<int>(totalItems),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$totalItems',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  )
                : const SizedBox.shrink(
                    key: ValueKey<String>('empty'),
                  ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedReveal extends StatefulWidget {
  const _AnimatedReveal({
    required this.child,
    required this.delay,
  });

  final Widget child;
  final Duration delay;

  @override
  State<_AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<_AnimatedReveal> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) {
        setState(() {
          _visible = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      offset: _visible ? Offset.zero : const Offset(0, 0.08),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 280),
        opacity: _visible ? 1 : 0,
        child: widget.child,
      ),
    );
  }
}

class _IlustracionProducto extends StatelessWidget {
  const _IlustracionProducto({required this.producto});

  final ProductoFarmacia producto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            producto.ilustracionColor,
            producto.ilustracionColor.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          Icon(producto.icono, color: Colors.white, size: 22),
        ],
      ),
    );
  }
}

class _EstadoPedidoChip extends StatelessWidget {
  const _EstadoPedidoChip({required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final esCamino = estado.toLowerCase().contains('camino');
    final color = esCamino ? const Color(0xFF0F9D8A) : const Color(0xFF204E77);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        estado,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EstadoTag extends StatelessWidget {
  const _EstadoTag({required this.texto, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(texto, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _CategoriaTag extends StatelessWidget {
  const _CategoriaTag({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDFECEA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(texto, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.texto, required this.icono});

  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(texto, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _PerfilInfoTile extends StatelessWidget {
  const _PerfilInfoTile({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
  });

  final IconData icono;
  final String titulo;
  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icono, color: const Color(0xFF0F9D8A)),
        title: Text(titulo),
        subtitle: Text(subtitulo),
      ),
    );
  }
}

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}