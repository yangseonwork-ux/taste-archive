import 'package:flutter/widgets.dart';

import 'home_greeting_controller.dart';

class HomeGreetingScope extends InheritedNotifier<HomeGreetingController> {
  const HomeGreetingScope({
    super.key,
    required HomeGreetingController controller,
    required super.child,
  }) : super(notifier: controller);

  static HomeGreetingController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<HomeGreetingScope>()
        ?.notifier;
  }
}
