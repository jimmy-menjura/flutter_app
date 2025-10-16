import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/gif.dart';
import 'package:http/http.dart' as http;

// Punto de entrada
void main() => runApp(MyApp());

// MaterialApp con rutas
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      initialRoute: "/",
      routes: {
        "/": (context) => MainApp(),
        "/nueva": (context) => NuevaPantalla(datos:'desde la pantalla principal'),
      },
    );
  }
}

// Página principal
class MainApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MainApp> {
  late Future<List<Gif>> _lstGifs;

  Future<List<Gif>> _getGifs() async {
    final response = await http.get(Uri.parse(
        "https://api.giphy.com/v1/gifs/trending?api_key=mBnmR8YWN5NV3b1NubMZvx4yNKCZkw5e&limit=10&offset=0&rating=g&bundle=messaging_non_clips"));
    List<Gif> gifs = [];

    if (response.statusCode == 200) {
      String body = utf8.decode(response.bodyBytes);
      final jsonData = jsonDecode(body);

      for (var element in jsonData["data"]) {
        gifs.add(
          Gif(
            element["title"] ?? "Sin título",
            element["images"]["fixed_width_downsampled"]["url"] ?? "",
          ),
        );
      }
      return gifs;
    } else {
      throw Exception("Falló la solicitud a la API");
    }
  }

  @override
  void initState() {
    super.initState();
    _lstGifs = _getGifs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("GIFs en tendencia"),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            tooltip: "Ir a nueva pantalla",
            onPressed: () {
              Navigator.pushNamed(context, "/nueva");
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: _lstGifs,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Column(
              children: [ 
                Expanded(child: 
                  ListView(
                    children: _listadoGifs(snapshot.data!),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, "/nueva");
                  },
                  child: const Text("Ir a nueva pantalla"),
                  ),
                ),
              ],
            );
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

// Generar widgets para cada GIF
List<Widget> _listadoGifs(List<Gif> data) {
  List<Widget> gifs = [];

  for (var element in data) {
    gifs.add(
      Card(
        child: Column(
          children: [
            Image.network(element.url),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(element.nombre),
            ),
          ],
        ),
      ),
    );
  }

  return gifs;
}


class NuevaPantalla extends StatelessWidget {
  final String datos;

  const NuevaPantalla({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nueva Pantalla")),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              datos,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Atrás"),
            ),
            const SizedBox(height: 20),
            Text(
              datos,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

