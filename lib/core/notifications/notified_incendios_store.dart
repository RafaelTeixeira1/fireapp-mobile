import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Guarda no dispositivo quais incêndios já geraram notificação.
///
/// Sem isso, a lista ficava só na memória da tela e, a cada abertura do app,
/// todos os incêndios próximos eram notificados de novo.
class NotifiedIncendiosStore {
  NotifiedIncendiosStore._();

  static const String _key = 'notified_incendios';

  /// Limite de IDs guardados, para a lista não crescer para sempre.
  static const int maxIds = 500;

  static Set<String>? _cache;

  /// Carrega os IDs já notificados (com cache em memória).
  static Future<Set<String>> load() async {
    if (_cache != null) return _cache!;
    final prefs = await SharedPreferences.getInstance();
    _cache = (prefs.getStringList(_key) ?? const <String>[]).toSet();
    return _cache!;
  }

  /// Marca o incêndio como notificado.
  ///
  /// Retorna `true` se ele ainda não tinha sido notificado (ou seja, a
  /// notificação deve ser exibida agora). A verificação e a marcação são
  /// síncronas, então dois snapshots seguidos não geram notificação dupla.
  /// Exige que [load] já tenha sido chamado.
  static bool tryMark(String id) {
    final ids = _cache;
    if (ids == null) {
      throw StateError('NotifiedIncendiosStore.load() não foi chamado');
    }
    if (!ids.add(id)) return false;

    // Mantém só os mais recentes (o Set preserva a ordem de inserção).
    if (ids.length > maxIds) {
      final excedente = ids.length - maxIds;
      ids.removeAll(ids.take(excedente).toList());
    }

    unawaited(_persist(ids.toList()));
    return true;
  }

  static Future<void> _persist(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids);
  }

  /// Limpa o cache em memória (usado em testes).
  static void resetCache() => _cache = null;
}
