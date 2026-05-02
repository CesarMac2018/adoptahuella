import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<void> agregarPerro() async {
    await FirebaseFirestore.instance.collection('perros').add({
      'nombre': 'Max',
      'edad': '1 año',
      'estado': 'Disponible',
    });
  }

  Future<void> actualizarPerro(String id) async {
    await FirebaseFirestore.instance
        .collection('perros')
        .doc(id)
        .update({'estado': 'Adoptado'});
  }

  Future<void> eliminarPerro(String id) async {
    await FirebaseFirestore.instance.collection('perros').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adopta Huella',
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Adopta Huella"),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('perros').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text("No hay perros registrados"));
            }

            final perros = snapshot.data!.docs;

            return ListView.builder(
              itemCount: perros.length,
              itemBuilder: (context, index) {
                final perro = perros[index];
                final data = perro.data() as Map<String, dynamic>;

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(data['nombre'] ?? 'Sin nombre'),
                    subtitle: Text(
                      'Edad: ${data['edad'] ?? 'Sin edad'}\nEstado: ${data['estado'] ?? 'Sin estado'}',
                    ),
                    isThreeLine: true,
                    onTap: () => actualizarPerro(perro.id),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => eliminarPerro(perro.id),
                    ),
                  ),
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: agregarPerro,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}