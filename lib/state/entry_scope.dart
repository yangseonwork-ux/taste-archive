import 'package:flutter/widgets.dart';

import 'entry_controller.dart';

class EntryScope extends InheritedNotifier<EntryController> {
  const EntryScope({
    super.key,
    required EntryController controller,
    required super.child,
  }) : super(notifier: controller);

  static EntryController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EntryScope>();
    assert(scope != null, 'EntryScope is missing above this context.');
    return scope!.notifier!;
  }

  static EntryController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<EntryScope>()?.notifier;
  }
}
