import 'package:shared_database/shared_database.dart';

enum VersionScope { notes }

/// Persistent (shared DB) revision counters.
///
/// Writers bump after a successful mutation so other processes/pollers can
/// detect changes with a cheap preference read instead of fetching all rows.
///
/// Pair with [NotesStore.localVersion] for in-RAM change tracking.
class GlobalVersionStore {
  static const _prefix = 'app.version.';

  String _key(VersionScope scope) => '$_prefix${scope.name}';

  Future<int> read(VersionScope scope) async {
    final raw = await SharedDatabase.getPreference(_key(scope));
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<int> bump(VersionScope scope) async {
    final next = (await read(scope)) + 1;
    await SharedDatabase.setPreference(_key(scope), '$next');
    return next;
  }
}
