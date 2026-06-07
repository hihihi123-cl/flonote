import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

ScaffoldMessengerState? get rootMessenger => rootScaffoldMessengerKey.currentState;

Future<void> waitForOverlaySettle() async {
  await Future<void>.delayed(Duration.zero);
  await SchedulerBinding.instance.endOfFrame;
}
