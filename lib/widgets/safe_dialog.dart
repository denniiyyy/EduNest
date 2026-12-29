import 'package:flutter/material.dart';

// Like showDialog, but waits until the closing animation has finished.
// showDialog returns as soon as the dialog starts to close, which is too early
// to dispose the text controllers that the dialog is still using.
Future<void> showDialogUntilClosed({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  final route = DialogRoute<void>(context: context, builder: builder);
  Navigator.of(context, rootNavigator: true).push(route);
  await route.completed;
}
