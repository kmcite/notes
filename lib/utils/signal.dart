import 'package:material_ui/material_ui.dart';

// ── Tracking scope (O(1) active pointer — no stack alloc) ───────────────────

SignalConsumerElement? _activeConsumer;

int _batchDepth = 0;
Set<SignalConsumerElement>? _batchedDirty;

/// Runs [fn] while coalescing signal writes into a single rebuild pass.
void batch(VoidCallback fn) {
  _batchDepth++;
  try {
    fn();
  } finally {
    _batchDepth--;
    if (_batchDepth == 0) {
      final dirty = _batchedDirty;
      if (dirty != null && dirty.isNotEmpty) {
        _batchedDirty = null;
        for (final element in dirty) {
          element._scheduleRebuild();
        }
      }
    }
  }
}

// ── Signal ──────────────────────────────────────────────────────────────────

abstract class _SignalBase {
  void _subscribe(SignalConsumerElement element);
  void _unsubscribe(SignalConsumerElement element);
}

/// Creates a reactive cell.
///
/// ```dart
/// final count = signal(0);
///
/// class CounterText extends SignalConsumer {
///   @override
///   Widget build(BuildContext context) => Text('${count.value}');
/// }
/// ```
Signal<T> signal<T>(
  T value, {
  bool Function(T previous, T next)? equals,
}) => Signal<T>._(value, equals);

/// Reactive cell. Reading [value] inside a [SignalConsumer] build
/// auto-subscribes that consumer.
class Signal<T> implements _SignalBase {
  Signal._(this._value, this._equals);

  T _value;
  final bool Function(T previous, T next)? _equals;
  int _version = 0;

  /// 0–1 subscribers stay on a field; more promote to a [Set].
  SignalConsumerElement? _sub0;
  Set<SignalConsumerElement>? _subs;

  int get version => _version;

  T get value {
    _activeConsumer?._track(this);
    return _value;
  }

  set value(T next) {
    if (identical(_value, next)) return;
    final equals = _equals;
    if (equals != null) {
      if (equals(_value, next)) return;
    } else if (_value == next) {
      return;
    }
    _value = next;
    _version++;
    _notify();
  }

  T call() => value;

  void set(T next) => value = next;

  void update(T Function(T current) fn) => value = fn(_value);

  T peek() => _value;

  @override
  void _subscribe(SignalConsumerElement element) {
    final subs = _subs;
    if (subs != null) {
      subs.add(element);
      return;
    }
    if (_sub0 == null) {
      _sub0 = element;
      return;
    }
    if (identical(_sub0, element)) return;
    _subs = <SignalConsumerElement>{_sub0!, element};
    _sub0 = null;
  }

  @override
  void _unsubscribe(SignalConsumerElement element) {
    final subs = _subs;
    if (subs != null) {
      subs.remove(element);
      if (subs.length == 1) {
        _sub0 = subs.first;
        _subs = null;
      } else if (subs.isEmpty) {
        _subs = null;
      }
      return;
    }
    if (identical(_sub0, element)) _sub0 = null;
  }

  void _notify() {
    final subs = _subs;
    if (subs == null) {
      final only = _sub0;
      if (only == null) return;
      if (_batchDepth > 0) {
        (_batchedDirty ??= <SignalConsumerElement>{}).add(only);
      } else {
        only._scheduleRebuild();
      }
      return;
    }
    if (subs.isEmpty) return;

    if (_batchDepth > 0) {
      (_batchedDirty ??= <SignalConsumerElement>{}).addAll(subs);
      return;
    }

    // Snapshot only when fan-out > 1 (subscriber may leave during notify).
    if (subs.length == 1) {
      subs.first._scheduleRebuild();
      return;
    }
    for (final element in subs.toList(growable: false)) {
      element._scheduleRebuild();
    }
  }
}

// ── SignalConsumer ──────────────────────────────────────────────────────────

/// Stateless-style reactive widget. Extend this instead of [StatelessWidget].
///
/// Reads of [Signal.value] during [build] are tracked; the element rebuilds
/// only when those signals change. Safe to use everywhere — zero-signal builds
/// are a near no-op.
abstract class SignalConsumer extends StatelessWidget {
  const SignalConsumer({super.key});

  @override
  Widget build(BuildContext context);

  @override
  SignalConsumerElement createElement() => SignalConsumerElement(this);
}

/// Element that owns dependency subscriptions for a [SignalConsumer].
///
/// Optimized for dense trees: reused dep sets, O(1) active consumer, and a
/// fast path when dependencies are unchanged or empty.
class SignalConsumerElement extends StatelessElement {
  SignalConsumerElement(SignalConsumer super.widget);

  /// Committed subscriptions.
  final Set<_SignalBase> _deps = <_SignalBase>{};

  /// Reused across builds — never reallocated.
  final Set<_SignalBase> _nextDeps = <_SignalBase>{};

  bool _depsGrew = false;
  bool _rebuildScheduled = false;

  void _track(_SignalBase signal) {
    if (_nextDeps.add(signal) && !_deps.contains(signal)) {
      _depsGrew = true;
    }
  }

  void _scheduleRebuild() {
    if (_rebuildScheduled || !mounted) return;
    _rebuildScheduled = true;
    markNeedsBuild();
  }

  @override
  void unmount() {
    _detachAll();
    _rebuildScheduled = false;
    super.unmount();
  }

  @override
  Widget build() {
    _rebuildScheduled = false;
    _depsGrew = false;
    _nextDeps.clear();

    final previous = _activeConsumer;
    _activeConsumer = this;
    try {
      return super.build();
    } finally {
      _activeConsumer = previous;
      _commitDeps();
    }
  }

  void _commitDeps() {
    // Fast path: never read a signal, never had deps.
    if (_nextDeps.isEmpty && _deps.isEmpty) return;

    // Fast path: same dependency set (no new signals, same count).
    if (!_depsGrew && _nextDeps.length == _deps.length) {
      _nextDeps.clear();
      return;
    }

    for (final signal in _deps) {
      if (!_nextDeps.contains(signal)) signal._unsubscribe(this);
    }
    for (final signal in _nextDeps) {
      if (!_deps.contains(signal)) signal._subscribe(this);
    }

    _deps
      ..clear()
      ..addAll(_nextDeps);
    _nextDeps.clear();
  }

  void _detachAll() {
    for (final signal in _deps) {
      signal._unsubscribe(this);
    }
    _deps.clear();
    _nextDeps.clear();
  }
}
