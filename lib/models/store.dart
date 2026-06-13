import 'package:notes/middlewares/logging_mw.dart';
import 'package:notes/middlewares/navigation_mw.dart';
import 'package:notes/middlewares/notes_mw.dart';
import 'package:notes/middlewares/trashed_mw.dart';
import 'package:notes/middlewares/objectbox_mw.dart';
import 'package:notes/middlewares/note_mw.dart';
import 'package:redux/redux.dart' show Store;

import 'package:notes/business/business.dart';

final store = Store(
  business,
  initialState: Business(),
  middleware: [
    (_, action, next) {
      next(action);
      // MIDDLEWARES
      loggingMW(action);
      navigationMW(action);
      noteMW(action);
      notesMW(action);
      objectboxMW(action);
      trashedMW(action);
    },
  ],
);

Business get state => store.state;

void apply(dynamic action) {
  store.dispatch(action);
}
