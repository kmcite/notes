import 'package:notes/actions/notes_actions.dart';
import 'package:notes/actions/objectbox_actions.dart';
import 'package:notes/models/store.dart';
import 'package:notes/objectbox.g.dart' show openStore;
import 'package:objectbox/objectbox.dart';
import 'package:path/path.dart' show join;
import 'package:path_provider/path_provider.dart';

typedef Db = Store;
late Db db;
void objectboxMW(action) async {
  if (action is ObjectboxActions) {
    if (action is InitObjectBoxAction) {
      final path = await getApplicationDocumentsDirectory();
      db = await openStore(directory: join(path.path, 'notes'));
      apply(InitCompleted());
      apply(SubscribeToNotes());
    }
    if (action is ModificationObjectboxAction) {
      action(db);
    }
  }
}
