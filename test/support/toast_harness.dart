import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/shared/toast/toast_host.dart';

import 'ref_probe.dart';

/// Boots the toast host over an empty app and hands back a ref to drive it.
Future<WidgetRef> pumpToastHarness(WidgetTester tester) async {
  WidgetRef? captured;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        builder: (context, child) => ToastHost(child: child ?? const SizedBox.shrink()),
        home: RefProbe(onRef: (ref) => captured = ref),
      ),
    ),
  );
  return captured!;
}
