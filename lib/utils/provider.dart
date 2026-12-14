import 'package:material_ui/material_ui.dart';

/// Declare next to the type it provides:
/// ```dart
/// final notesStoreProvider = provider(
///   (f) => NotesStore(notesRepositoryProvider(f)),
/// );
/// ```
Provider<T> provider<T extends Object>(T Function(BuildContext f) create) =>
    Provider<T>._(create);

class Provider<T extends Object> {
  Provider._(this._create);

  final T Function(BuildContext f) _create;

  /// `notesStoreProvider(context)`
  T call(BuildContext context) => ProviderScope.of(context).read(this, context);

  /// Inject a ready instance (e.g. after async init in `main`).
  Override overrideWithValue(T value) => Override._(this, value);
}

class Override {
  Override._(this.provider, this.value);

  final Provider provider;
  final Object value;
}

/// `context.call(notesStoreProvider)`
extension ProviderContext on BuildContext {
  T call<T extends Object>(Provider<T> provider) => provider(this);
}

class ProviderContainer {
  ProviderContainer({this.parent, List<Override> overrides = const []}) {
    for (final o in overrides) {
      _cache[o.provider] = o.value;
    }
  }

  final ProviderContainer? parent;
  final Map<Provider, Object> _cache = {};

  T read<T extends Object>(Provider<T> provider, BuildContext context) {
    final cached = _cache[provider];
    if (cached is T) return cached;

    if (parent != null && parent!._cache.containsKey(provider)) {
      return parent!.read(provider, context);
    }

    final value = provider._create(context);
    _cache[provider] = value;
    return value;
  }
}

/// Root / nested DI scope with optional overrides.
class ProviderScope extends StatefulWidget {
  const ProviderScope({
    super.key,
    this.overrides = const [],
    required this.child,
  });

  final List<Override> overrides;
  final Widget child;

  static ProviderContainer of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_InheritedScope>();
    assert(scope != null, 'Wrap your app in ProviderScope.');
    return scope!.container;
  }

  @override
  State<ProviderScope> createState() => _ProviderScopeState();
}

class _ProviderScopeState extends State<ProviderScope> {
  ProviderContainer? _container;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parentWidget = context
        .getElementForInheritedWidgetOfExactType<_InheritedScope>()
        ?.widget;
    final parent = parentWidget is _InheritedScope
        ? parentWidget.container
        : null;

    _container ??= ProviderContainer(
      parent: parent,
      overrides: widget.overrides,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedScope(
      container: _container!,
      child: widget.child,
    );
  }
}

class _InheritedScope extends InheritedWidget {
  const _InheritedScope({
    required this.container,
    required super.child,
  });

  final ProviderContainer container;

  @override
  bool updateShouldNotify(_InheritedScope oldWidget) =>
      !identical(container, oldWidget.container);
}
