import 'package:flutter/widgets.dart';
import 'package:polyling_app/state/app_state.dart';

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required Widget child,
  }) : super(notifier: appState, child: child);

  static AppState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    if (scope == null || scope.notifier == null) {
      throw FlutterError('AppStateScope not found in widget tree.');
    }
    return scope.notifier!;
  }
}
