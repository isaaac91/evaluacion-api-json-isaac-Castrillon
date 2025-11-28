import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MiAplicacion());
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Evaluación API JSON',
      // CONFIGURACIÓN DE ESTILO: Fondo blanco y textos grandes
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white, // Fondo blanco obligatorio
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
          titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        // Aumentamos el tamaño de fuente base para toda la app
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 18.0, color: Colors.black87),
          bodyLarge: TextStyle(fontSize: 20.0, color: Colors.black87),
          titleMedium: TextStyle(fontSize: 22.0, fontWeight: FontWeight.w600),
        ),
      ),
      home: const PantallaUsuarios(),
    );
  }
}

// ---------------------------------------------------------------------------
// MODELOS DE DATOS (En español y mapeados del JSON) [cite: 29]
// ---------------------------------------------------------------------------

class Usuario {
  final int id;
  final String nombre; // name
  final String email;
  final String telefono; // phone

  Usuario({required this.id, required this.nombre, required this.email, required this.telefono});

  factory Usuario.desdeJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombre: json['name'],
      email: json['email'],
      telefono: json['phone'],
    );
  }
}

class Publicacion {
  final int id;
  final int usuarioId; // userId
  final String titulo; // title
  final String contenido; // body

  Publicacion({required this.id, required this.usuarioId, required this.titulo, required this.contenido});

  factory Publicacion.desdeJson(Map<String, dynamic> json) {
    return Publicacion(
      id: json['id'],
      usuarioId: json['userId'],
      titulo: json['title'],
      contenido: json['body'],
    );
  }
}

// ---------------------------------------------------------------------------
// SERVICIOS API (Funciones simples para obtener datos) [cite: 26]
// ---------------------------------------------------------------------------

Future<List<Usuario>> obtenerUsuarios() async {
  final respuesta = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users'));

  if (respuesta.statusCode == 200) {
    List<dynamic> datos = json.decode(respuesta.body);
    return datos.map((json) => Usuario.desdeJson(json)).toList();
  } else {
    throw Exception('Error al cargar usuarios');
  }
}

Future<List<Publicacion>> obtenerPublicacionesPorUsuario(int usuarioId) async {
  // Usamos el filtro ?userId=X para traer solo las de ese usuario
  final respuesta = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts?userId=$usuarioId'));

  if (respuesta.statusCode == 200) {
    List<dynamic> datos = json.decode(respuesta.body);
    return datos.map((json) => Publicacion.desdeJson(json)).toList();
  } else {
    throw Exception('Error al cargar publicaciones');
  }
}

// ---------------------------------------------------------------------------
// PANTALLA 1: LISTA DE USUARIOS [cite: 34]
// ---------------------------------------------------------------------------

class PantallaUsuarios extends StatefulWidget {
  const PantallaUsuarios({super.key});

  @override
  State<PantallaUsuarios> createState() => _PantallaUsuariosState();
}

class _PantallaUsuariosState extends State<PantallaUsuarios> {
  late Future<List<Usuario>> _futuroUsuarios;

  @override
  void initState() {
    super.initState();
    _futuroUsuarios = obtenerUsuarios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      body: FutureBuilder<List<Usuario>>(
        future: _futuroUsuarios,
        builder: (context, snapshot) {
          // 1. Estado de carga [cite: 36]
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          // 2. Manejo de errores [cite: 37]
          else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}', style: const TextStyle(fontSize: 18, color: Colors.red)),
            );
          } 
          // 3. Mostrar lista
          else if (snapshot.hasData) {
            final listaUsuarios = snapshot.data!;
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: listaUsuarios.length,
              separatorBuilder: (ctx, index) => const Divider(height: 30),
              itemBuilder: (context, index) {
                final usuario = listaUsuarios[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: const Icon(Icons.person, size: 40, color: Colors.blue),
                  title: Text(
                    usuario.nombre,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '📧 ${usuario.email}\n📞 ${usuario.telefono}',
                    style: const TextStyle(fontSize: 18, height: 1.5),
                  ),
                  onTap: () {
                    // Navegación a Publicaciones [cite: 38]
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PantallaPublicaciones(usuario: usuario),
                      ),
                    );
                  },
                );
              },
            );
          }
          return const Center(child: Text('No hay datos'));
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PANTALLA 2: PUBLICACIONES DEL USUARIO [cite: 39]
// ---------------------------------------------------------------------------

class PantallaPublicaciones extends StatefulWidget {
  final Usuario usuario;

  const PantallaPublicaciones({super.key, required this.usuario});

  @override
  State<PantallaPublicaciones> createState() => _PantallaPublicacionesState();
}

class _PantallaPublicacionesState extends State<PantallaPublicaciones> {
  late Future<List<Publicacion>> _futuroPublicaciones;

  @override
  void initState() {
    super.initState();
    _futuroPublicaciones = obtenerPublicacionesPorUsuario(widget.usuario.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Posts de ${widget.usuario.nombre.split(" ")[0]}'), // Solo primer nombre para que quepa
      ),
      body: FutureBuilder<List<Publicacion>>(
        future: _futuroPublicaciones,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final listaPublicaciones = snapshot.data!;
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: listaPublicaciones.length,
              separatorBuilder: (ctx, index) => const Divider(height: 30),
              itemBuilder: (context, index) {
                final publicacion = listaPublicaciones[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: const Icon(Icons.article, size: 35, color: Colors.green),
                  title: Text(
                    publicacion.titulo,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navegación a Detalles [cite: 41]
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PantallaDetalle(publicacion: publicacion),
                      ),
                    );
                  },
                );
              },
            );
          }
          return const Center(child: Text('Este usuario no tiene publicaciones'));
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PANTALLA 3: DETALLES DE LA PUBLICACIÓN [cite: 43]
// ---------------------------------------------------------------------------

class PantallaDetalle extends StatelessWidget {
  final Publicacion publicacion;

  const PantallaDetalle({super.key, required this.publicacion});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Post')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Text(
              publicacion.titulo.toUpperCase(),
              style: const TextStyle(
                fontSize: 26, 
                fontWeight: FontWeight.bold, 
                color: Colors.blueAccent
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            // Cuerpo [cite: 44]
            Text(
              publicacion.contenido,
              style: const TextStyle(fontSize: 22, height: 1.5), // Letra grande y legible
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 40),
            // Botón de regreso (aunque ya existe en el AppBar, se puede agregar explícito si se desea)
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text("Regresar", style: TextStyle(fontSize: 20)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}