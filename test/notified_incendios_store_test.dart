import 'package:fire_app/core/notifications/notified_incendios_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    NotifiedIncendiosStore.resetCache();
  });

  test('notifica cada incêndio só uma vez', () async {
    SharedPreferences.setMockInitialValues({});
    await NotifiedIncendiosStore.load();

    expect(NotifiedIncendiosStore.tryMark('a'), isTrue);
    expect(NotifiedIncendiosStore.tryMark('a'), isFalse);
    expect(NotifiedIncendiosStore.tryMark('b'), isTrue);
  });

  test('lembra dos incêndios notificados depois de reabrir o app', () async {
    SharedPreferences.setMockInitialValues({});
    await NotifiedIncendiosStore.load();
    NotifiedIncendiosStore.tryMark('a');
    await Future<void>.delayed(Duration.zero);

    // Simula uma nova abertura do app: cache em memória vazio
    NotifiedIncendiosStore.resetCache();
    await NotifiedIncendiosStore.load();

    expect(NotifiedIncendiosStore.tryMark('a'), isFalse);
  });

  test('descarta os IDs mais antigos ao passar do limite', () async {
    SharedPreferences.setMockInitialValues({});
    final ids = await NotifiedIncendiosStore.load();

    for (var i = 0; i <= NotifiedIncendiosStore.maxIds; i++) {
      NotifiedIncendiosStore.tryMark('id$i');
    }

    expect(ids.length, NotifiedIncendiosStore.maxIds);
    expect(ids.contains('id0'), isFalse);
    expect(ids.contains('id${NotifiedIncendiosStore.maxIds}'), isTrue);
  });
}
