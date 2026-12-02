import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fire_app/model/shared_location_model.dart';

class FirebaseLocationService {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();

  // Buscar todos os pontos compartilhados
  Stream<List<SharedLocation>> getSharedLocations() {
    return _databaseRef
        .child('shared_locations')
        .onValue
        .map((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map?;
      
      if (data == null) return [];
      
      final List<SharedLocation> locations = [];
      
      data.forEach((key, value) {
        final location = SharedLocation.fromMap(key.toString(), Map<String, dynamic>.from(value));
        locations.add(location);
      });
      
      return locations;
    });
  }

  // Adicionar novo ponto (opcional - para testes)
  // O created_by sempre recebe o uid do usuário logado, porque as regras do
  // banco (database.rules.json) só aceitam pontos criados pelo próprio usuário.
  Future<void> addSharedLocation(SharedLocation location) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('É preciso estar logado para compartilhar um ponto.');
    }
    await _databaseRef.child('shared_locations').push().set({
      'lat': location.lat,
      'lng': location.lng,
      'name': location.name,
      'description': location.description,
      'created_by': uid,
      'type': location.type,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }
}