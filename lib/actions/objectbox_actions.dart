import 'package:notes/actions/app_actions.dart';
import 'package:notes/models/model.dart';
import 'package:objectbox/objectbox.dart';

class ObjectboxActions extends AppActions {
  const ObjectboxActions();
}

class InitObjectBoxAction extends ObjectboxActions {
  const InitObjectBoxAction();
}

class InitCompleted extends ObjectboxActions {}

abstract class ModificationObjectboxAction extends ObjectboxActions {
  const ModificationObjectboxAction();
  void call(Store store);
}

class Put<T extends Model> extends ModificationObjectboxAction {
  final T item;
  const Put(this.item);

  @override
  void call(Store store) => store.box<T>().put(item);
}

class Remove<T extends Model> extends ModificationObjectboxAction {
  final Model item;
  const Remove(this.item);

  @override
  void call(Store store) => store.box<T>().remove(item.id);
}

class RemoveAll<T extends Model> extends ModificationObjectboxAction {
  const RemoveAll();
  @override
  void call(Store store) => store.box<T>().removeAll();
}
